import 'dart:convert';

import '../domain/analysis_models.dart';

class AnalysisParseException implements Exception {
  const AnalysisParseException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 容错 JSON 解析：支持 Markdown 代码块、前后说明文字、snake_case / camelCase 字段名。
class AnalysisParser {
  AnalysisParser._();

  static AnalysisResult parse(String raw) {
    final jsonText = extractJsonObject(raw);
    if (jsonText == null) {
      throw const AnalysisParseException('未找到合法的 JSON 对象');
    }
    Object? decoded;
    try {
      decoded = jsonDecode(jsonText);
    } catch (e) {
      throw AnalysisParseException('JSON 解析失败：$e');
    }
    if (decoded is! Map) {
      throw const AnalysisParseException('JSON 顶层必须是对象');
    }
    return fromMap(Map<String, dynamic>.from(decoded));
  }

  /// 从模型输出中提取第一个完整的 JSON 对象（忽略代码块围栏与说明文字）。
  static String? extractJsonObject(String raw) {
    var text = raw.trim();
    if (text.isEmpty) return null;
    // 去掉 Markdown 代码围栏
    final fence = RegExp(r'```(?:json|JSON)?\s*([\s\S]*?)\s*```');
    final fenceMatch = fence.firstMatch(text);
    if (fenceMatch != null) {
      final inner = fenceMatch.group(1)!.trim();
      if (inner.startsWith('{')) text = inner;
    }
    final start = text.indexOf('{');
    if (start < 0) return null;
    // 按括号配对扫描（跳过字符串字面量），找到第一个平衡的对象。
    var depth = 0;
    var inString = false;
    var escaped = false;
    for (var i = start; i < text.length; i++) {
      final ch = text[i];
      if (inString) {
        if (escaped) {
          escaped = false;
        } else if (ch == r'\') {
          escaped = true;
        } else if (ch == '"') {
          inString = false;
        }
        continue;
      }
      if (ch == '"') {
        inString = true;
      } else if (ch == '{') {
        depth += 1;
      } else if (ch == '}') {
        depth -= 1;
        if (depth == 0) {
          return text.substring(start, i + 1);
        }
      }
    }
    return null;
  }

  static AnalysisResult fromMap(Map<String, dynamic> map) {
    var source = map;
    // 有些模型会把结果包一层，如 {"analysis": {...}} 或 {"data": {...}}。
    for (final wrapper in ['data', 'result', 'analysis', 'report']) {
      final inner = source[wrapper];
      if (inner is Map && _first(source, const ['overallScore', 'overall_score', 'score', 'totalScore']) == null) {
        source = Map<String, dynamic>.from(inner);
      }
    }

    final overallRaw = _first(source, const ['overallScore', 'overall_score', 'score', 'totalScore', 'total_score']);
    if (overallRaw == null) {
      throw const AnalysisParseException('JSON 缺少 overallScore 字段');
    }

    final dimensions = _parseDimensionScores(
      _first(source, const ['dimensionScores', 'dimension_scores', 'dimensions', 'scores']),
    );

    final issues = _parseIssues(
      _first(source, const ['issues', 'problems', 'weaknesses', 'problemList', 'problem_list']),
    );

    return AnalysisResult(
      overallScore: _toInt(overallRaw).clamp(0, 100),
      summary: _toStringValue(_first(source, const ['summary', 'overallSummary', 'overall_summary', 'comment', 'conclusion'])),
      dimensionScores: dimensions,
      transcript: _toStringValue(_first(source, const ['transcript', 'transcription', 'text', 'fullText', 'full_text'])),
      strengths: _toStringList(_first(source, const ['strengths', 'highlights', 'advantages', 'merits'])),
      issues: issues,
      rewrittenSample: _toStringValue(_first(source, const ['rewrittenSample', 'rewritten_sample', 'rewrite', 'improvedSample', 'improved_sample', 'polishedSample', 'polished_sample'])),
      actionItems: _toStringList(_first(source, const ['actionItems', 'action_items', 'actions', 'nextSteps', 'next_steps', 'suggestions'])),
    );
  }

  static Object? _first(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = map[key];
      if (value != null) return value;
    }
    // 忽略大小写 / 下划线再兜底一次。
    final normalized = <String, Object?>{};
    for (final entry in map.entries) {
      normalized[entry.key.toLowerCase().replaceAll('_', '')] = entry.value;
    }
    for (final key in keys) {
      final value = normalized[key.toLowerCase().replaceAll('_', '')];
      if (value != null) return value;
    }
    return null;
  }

  static int _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) {
      final match = RegExp(r'-?\d+(?:\.\d+)?').firstMatch(value);
      if (match != null) {
        return double.tryParse(match.group(0)!)?.round() ?? 0;
      }
    }
    return 0;
  }

  static String _toStringValue(Object? value) {
    if (value == null) return '';
    if (value is String) return value.trim();
    if (value is List) return value.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).join('\n');
    if (value is Map) {
      for (final key in const ['text', 'content', 'value', 'point', 'title', 'description', 'problem', 'suggestion']) {
        final inner = value[key];
        if (inner is String && inner.trim().isNotEmpty) return inner.trim();
      }
      return value.values.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).join(' ');
    }
    return value.toString().trim();
  }

  static List<String> _toStringList(Object? value) {
    if (value == null) return const [];
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? const [] : [trimmed];
    }
    if (value is List) {
      return value
          .map(_toStringValue)
          .where((e) => e.isNotEmpty)
          .toList();
    }
    if (value is Map) {
      return value.values.map(_toStringValue).where((e) => e.isNotEmpty).toList();
    }
    return const [];
  }

  static List<DimensionScore> _parseDimensionScores(Object? value) {
    if (value == null) return const [];
    if (value is Map) {
      // 兼容 {"逻辑结构": 82, "语言表达": {"score": 78, "comment": "..."}}
      final result = <DimensionScore>[];
      value.forEach((key, v) {
        if (v is Map) {
          final map = Map<String, dynamic>.from(v);
          result.add(DimensionScore(
            name: key.toString(),
            score: _toInt(_first(map, const ['score', 'value', 'points'])).clamp(0, 100),
            comment: _toStringValue(_first(map, const ['comment', 'feedback', 'reason', 'summary'])),
          ));
        } else {
          result.add(DimensionScore(
            name: key.toString(),
            score: _toInt(v).clamp(0, 100),
            comment: '',
          ));
        }
      });
      return result;
    }
    if (value is List) {
      final result = <DimensionScore>[];
      for (final item in value) {
        if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          final name = _toStringValue(_first(map, const ['name', 'dimension', 'title', 'item']));
          if (name.isEmpty) continue;
          result.add(DimensionScore(
            name: name,
            score: _toInt(_first(map, const ['score', 'value', 'points'])).clamp(0, 100),
            comment: _toStringValue(_first(map, const ['comment', 'feedback', 'reason', 'summary', 'description'])),
          ));
        }
      }
      return result;
    }
    return const [];
  }

  static List<IssueItem> _parseIssues(Object? value) {
    if (value is! List) return const [];
    final result = <IssueItem>[];
    for (final item in value) {
      if (item is Map) {
        final map = Map<String, dynamic>.from(item);
        final problem = _toStringValue(_first(map, const ['problem', 'description', 'reason', 'analysis', 'issue']));
        final suggestion = _toStringValue(_first(map, const ['suggestion', 'advice', 'fix', 'improvement', 'recommendation']));
        final quote = _toStringValue(_first(map, const ['quote', 'original', 'excerpt', 'evidence', 'sentence', 'text']));
        final category = _toStringValue(_first(map, const ['category', 'type', 'dimension', 'area', 'tag']));
        if (problem.isEmpty && suggestion.isEmpty && quote.isEmpty) continue;
        result.add(IssueItem(
          category: category.isEmpty ? '综合' : category,
          severity: IssueSeverity.parse(_first(map, const ['severity', 'level', 'priority'])),
          quote: quote,
          problem: problem,
          suggestion: suggestion,
        ));
      } else if (item is String && item.trim().isNotEmpty) {
        result.add(IssueItem(
          category: '综合',
          severity: IssueSeverity.medium,
          quote: '',
          problem: item.trim(),
          suggestion: '',
        ));
      }
    }
    return result;
  }
}
