import 'dart:convert';
import 'dart:typed_data';

import '../../../core/database/app_database.dart';
import '../../scenarios/domain/scenario_models.dart';

enum IssueSeverity {
  high,
  medium,
  low;

  String get label => switch (this) {
        IssueSeverity.high => '高',
        IssueSeverity.medium => '中',
        IssueSeverity.low => '低',
      };

  String get wire => name;

  static IssueSeverity parse(Object? raw) {
    final value = (raw ?? '').toString().trim().toLowerCase();
    if (value.contains('high') || value.contains('高') || value == '3' || value == '严重') {
      return IssueSeverity.high;
    }
    if (value.contains('low') || value.contains('低') || value == '1' || value == '轻微') {
      return IssueSeverity.low;
    }
    return IssueSeverity.medium;
  }
}

class DimensionScore {
  const DimensionScore({required this.name, required this.score, this.comment = ''});

  final String name;
  final int score;
  final String comment;

  Map<String, dynamic> toJson() => {'name': name, 'score': score, 'comment': comment};

  factory DimensionScore.fromJson(Map<String, dynamic> json) {
    return DimensionScore(
      name: (json['name'] ?? '').toString(),
      score: ((json['score'] as num?) ?? 0).round().clamp(0, 100),
      comment: (json['comment'] ?? '').toString(),
    );
  }
}

class IssueItem {
  const IssueItem({
    required this.category,
    required this.severity,
    required this.quote,
    required this.problem,
    required this.suggestion,
  });

  final String category;
  final IssueSeverity severity;
  final String quote;
  final String problem;
  final String suggestion;

  Map<String, dynamic> toJson() => {
        'category': category,
        'severity': severity.wire,
        'quote': quote,
        'problem': problem,
        'suggestion': suggestion,
      };

  factory IssueItem.fromJson(Map<String, dynamic> json) {
    return IssueItem(
      category: (json['category'] ?? '综合').toString(),
      severity: IssueSeverity.parse(json['severity']),
      quote: (json['quote'] ?? '').toString(),
      problem: (json['problem'] ?? '').toString(),
      suggestion: (json['suggestion'] ?? '').toString(),
    );
  }
}

/// 一次分析的完整结构化结果（系统锁定层约定的字段契约）。
class AnalysisResult {
  const AnalysisResult({
    required this.overallScore,
    required this.summary,
    required this.dimensionScores,
    required this.transcript,
    required this.strengths,
    required this.issues,
    required this.rewrittenSample,
    required this.actionItems,
  });

  final int overallScore;
  final String summary;
  final List<DimensionScore> dimensionScores;
  final String transcript;
  final List<String> strengths;
  final List<IssueItem> issues;
  final String rewrittenSample;
  final List<String> actionItems;

  Map<String, dynamic> toJson() => {
        'overallScore': overallScore,
        'summary': summary,
        'dimensionScores': dimensionScores.map((e) => e.toJson()).toList(),
        'transcript': transcript,
        'strengths': strengths,
        'issues': issues.map((e) => e.toJson()).toList(),
        'rewrittenSample': rewrittenSample,
        'actionItems': actionItems,
      };

  /// 从数据库行还原结构化结果。
  factory AnalysisResult.fromRow(AnalysisResultRow row) {
    return AnalysisResult(
      overallScore: row.overallScore.clamp(0, 100),
      summary: row.summary,
      dimensionScores: decodeDimensionScores(row.dimensionScoresJson),
      transcript: row.transcript,
      strengths: decodeStringList(row.strengthsJson),
      issues: decodeIssues(row.issuesJson),
      rewrittenSample: row.rewrittenSample,
      actionItems: decodeStringList(row.actionItemsJson),
    );
  }
}

List<DimensionScore> decodeDimensionScores(String? json) {
  if (json == null || json.trim().isEmpty) return const [];
  try {
    final decoded = jsonDecode(json);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((e) => DimensionScore.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  } catch (_) {
    return const [];
  }
}

List<IssueItem> decodeIssues(String? json) {
  if (json == null || json.trim().isEmpty) return const [];
  try {
    final decoded = jsonDecode(json);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((e) => IssueItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  } catch (_) {
    return const [];
  }
}

String encodeAnalysisList(Object? list) {
  if (list == null) return '[]';
  if (list is List) {
    // 纯字符串直接按字符串落库；仅当上游给出对象条目时保留对象（解码时再取 text 字段）。
    return jsonEncode(list.map((e) => e is Map ? e : e.toString()).toList());
  }
  return '[]';
}

String encodeDimensionScoreList(List<DimensionScore> items) =>
    jsonEncode(items.map((e) => e.toJson()).toList());

String encodeIssueList(List<IssueItem> items) =>
    jsonEncode(items.map((e) => e.toJson()).toList());

/// 分析请求：包含拼装 Prompt 所需的全部上下文与音频字节。
class AnalyzeRequest {
  const AnalyzeRequest({
    required this.scenarioCode,
    required this.scenarioName,
    required this.rubric,
    required this.questionText,
    required this.durationSec,
    required this.customNote,
    required this.promptTemplate,
    required this.renderedPrompt,
    required this.finalPrompt,
    required this.audioBytes,
    required this.audioMime,
    required this.audioExt,
  });

  final String scenarioCode;
  final String scenarioName;
  final List<RubricDimension> rubric;
  final String questionText;
  final int durationSec;
  final String customNote;

  /// 分析时使用的场景 Prompt 模板（可编辑层原文）。
  final String promptTemplate;

  /// 渲染占位符后的可编辑层（作为 prompt 快照落库）。
  final String renderedPrompt;

  /// 可编辑层 + 系统锁定层（真正发送给模型的内容）。
  final String finalPrompt;

  final Uint8List audioBytes;
  final String audioMime;
  final String audioExt;
}

/// AI 分析器统一输出。
class AiAnalysisOutput {
  const AiAnalysisOutput({
    required this.result,
    required this.rawResponse,
    required this.provider,
    required this.modelName,
    required this.latencyMs,
  });

  final AnalysisResult result;
  final String rawResponse;
  final String provider;
  final String modelName;
  final int latencyMs;
}

/// 真实通道调用失败时抛出，message 可直接展示给用户。
class AiAnalysisException implements Exception {
  const AiAnalysisException(this.message, {this.detail});

  final String message;
  final String? detail;

  @override
  String toString() => message;
}
