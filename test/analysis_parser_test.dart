import 'dart:convert';

import 'package:communication/features/analysis/data/analysis_parser.dart';
import 'package:communication/features/analysis/domain/analysis_models.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _sample() => {
      'overallScore': 78,
      'summary': '结构清晰，含 {花括号} 的说明',
      'dimensionScores': [
        {'name': '逻辑结构', 'score': 80, 'comment': '主线清楚'},
        {'name': '语言表达', 'score': 75},
      ],
      'transcript': '转写稿内容',
      'strengths': ['表达流畅', ''],
      'issues': [
        {'category': '逻辑结构', 'severity': 'high', 'quote': '引用原句', 'problem': '问题', 'suggestion': '建议'},
      ],
      'rewrittenSample': '改写示范',
      'actionItems': ['行动一', '行动二'],
    };

void main() {
  group('AnalysisParser', () {
    test('解析带 Markdown 围栏与前后说明的输出', () {
      final raw = '以下是分析结果：\n\n\x60\x60\x60json\n${jsonEncode(_sample())}\n\x60\x60\x60\n希望对你有帮助。';
      final r = AnalysisParser.parse(raw);
      expect(r.overallScore, 78);
      expect(r.summary, contains('花括号'));
      expect(r.dimensionScores.length, 2);
      expect(r.dimensionScores.first.name, '逻辑结构');
      expect(r.dimensionScores.first.score, 80);
      expect(r.dimensionScores.first.comment, '主线清楚');
      expect(r.dimensionScores.last.comment, isEmpty);
      expect(r.transcript, '转写稿内容');
      expect(r.strengths, ['表达流畅']);
      expect(r.issues.length, 1);
      expect(r.issues.first.severity, IssueSeverity.high);
      expect(r.issues.first.quote, '引用原句');
      expect(r.rewrittenSample, '改写示范');
      expect(r.actionItems, ['行动一', '行动二']);
    });

    test('支持 snake_case、字符串分数、Map 形态维度与 data 包裹层', () {
      const raw = '{"data": {"overall_score": "85.6", "summary": "不错", "dimension_scores": {"逻辑": 80, "表达": {"score": 70, "comment": "一般"}}, "issues": [{"category": "表达", "severity": "低", "quote": "q", "problem": "p", "suggestion": "s"}], "strengths": "单条亮点", "action_items": ["a"]}}';
      final r = AnalysisParser.parse(raw);
      expect(r.overallScore, 86);
      expect(r.summary, '不错');
      expect(r.dimensionScores.map((e) => e.name).toList(), ['逻辑', '表达']);
      expect(r.dimensionScores[0].score, 80);
      expect(r.dimensionScores[1].score, 70);
      expect(r.dimensionScores[1].comment, '一般');
      expect(r.strengths, ['单条亮点']);
      expect(r.actionItems, ['a']);
      expect(r.issues.single.severity, IssueSeverity.low);
    });

    test('分数会夹取到 0–100，字符串问题条目也会被保留', () {
      const raw = '{"score": 180, "dimensions": [{"name": "逻辑", "score": -5}], "issues": ["表达有点啰嗦", {"problem": "", "suggestion": "", "quote": ""}]}';
      final r = AnalysisParser.parse(raw);
      expect(r.overallScore, 100);
      expect(r.dimensionScores.single.score, 0);
      expect(r.issues.length, 1);
      expect(r.issues.single.problem, '表达有点啰嗦');
      expect(r.issues.single.severity, IssueSeverity.medium);
    });

    test('缺少 overallScore / 无 JSON 对象 / JSON 损坏时抛出 AnalysisParseException', () {
      expect(() => AnalysisParser.parse('{"summary": "没有分数"}'), throwsA(isA<AnalysisParseException>()));
      expect(() => AnalysisParser.parse('这里没有任何结构化内容'), throwsA(isA<AnalysisParseException>()));
      expect(() => AnalysisParser.parse('{"overallScore": 80,'), throwsA(isA<AnalysisParseException>()));
      expect(AnalysisParser.extractJsonObject('   '), isNull);
      expect(AnalysisParser.extractJsonObject('前缀 {"a": "含 } 的字符串", "b": {"c": 1}} 后缀'), '{"a": "含 } 的字符串", "b": {"c": 1}}');
    });
  });
}
