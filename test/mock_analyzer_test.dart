import 'dart:convert';
import 'dart:typed_data';

import 'package:communication/features/analysis/data/analysis_parser.dart';
import 'package:communication/features/analysis/data/mock_analyzer.dart';
import 'package:communication/features/analysis/domain/analysis_models.dart';
import 'package:communication/features/scenarios/domain/scenario_models.dart';
import 'package:flutter_test/flutter_test.dart';

AnalyzeRequest _request({
  String code = 'kaoyan',
  String name = '考研复试',
  String question = '请做一段自我介绍',
  List<RubricDimension> rubric = const [
    RubricDimension(name: '逻辑结构', weight: 40, hint: '主线清晰'),
    RubricDimension(name: '语言表达', weight: 30, hint: '简洁流畅'),
    RubricDimension(name: '科研与潜力表达', weight: 30, hint: '有事实支撑'),
  ],
}) {
  return AnalyzeRequest(
    scenarioCode: code,
    scenarioName: name,
    rubric: rubric,
    questionText: question,
    durationSec: 90,
    customNote: '',
    promptTemplate: 'tpl',
    renderedPrompt: 'rendered',
    finalPrompt: 'final',
    audioBytes: Uint8List(0),
    audioMime: 'audio/wav',
    audioExt: 'wav',
  );
}

void main() {
  group('MockAiAnalyzer', () {
    test('按场景考核维度生成结构完整且自洽的结果', () {
      final request = _request();
      final r = MockAiAnalyzer.buildResult(request);
      expect(r.dimensionScores.map((e) => e.name).toList(), request.rubric.map((e) => e.name).toList());
      expect(r.dimensionScores.every((d) => d.score >= 0 && d.score <= 100), isTrue);
      expect(r.dimensionScores.every((d) => d.comment.trim().isNotEmpty), isTrue);

      final percents = RubricCodec.normalizedPercents(request.rubric);
      var weighted = 0.0;
      for (var i = 0; i < r.dimensionScores.length; i++) {
        weighted += r.dimensionScores[i].score * percents[i];
      }
      expect(r.overallScore, (weighted / 100).round().clamp(60, 95));
      expect(r.overallScore, inInclusiveRange(60, 95));
      expect(r.summary.trim(), isNotEmpty);
      expect(r.transcript.trim(), isNotEmpty);
      expect(r.strengths, isNotEmpty);
      expect(r.issues, isNotEmpty);
      expect(r.rewrittenSample.trim(), isNotEmpty);
      expect(r.actionItems, isNotEmpty);
      expect(r.issues.every((i) => i.suggestion.trim().isNotEmpty && i.problem.trim().isNotEmpty), isTrue);
    });

    test('相同输入结果稳定，不同场景脚本不同', () {
      final a1 = MockAiAnalyzer.buildResult(_request());
      final a2 = MockAiAnalyzer.buildResult(_request());
      final b = MockAiAnalyzer.buildResult(_request(code: 'sales', name: '销售拜访'));
      expect(a1.overallScore, a2.overallScore);
      expect(a1.transcript, a2.transcript);
      expect(a1.transcript, isNot(b.transcript));
      expect(a1.summary, isNot(b.summary));
      expect(a1.overallScore, isNot(b.overallScore));
    });

    test('未知场景与空考核维度时回落到默认脚本与 4 个默认维度', () {
      final r = MockAiAnalyzer.buildResult(_request(code: 'unknown-code', name: '自定义场景', rubric: const []));
      expect(r.dimensionScores.map((e) => e.name).toList(), ['内容深度', '逻辑结构', '语言表达', '沟通感染力']);
      expect(r.transcript, contains('沟通'));
      expect(r.overallScore, inInclusiveRange(60, 95));
    });

    test('analyze 输出可被解析器还原，provider 与模型名固定为 mock', () async {
      const analyzer = MockAiAnalyzer(simulatedDelay: Duration.zero);
      final output = await analyzer.analyze(_request());
      expect(output.provider, 'mock');
      expect(output.modelName, 'mock-communication-coach');
      expect(output.latencyMs, greaterThanOrEqualTo(0));
      expect(jsonDecode(output.rawResponse), isA<Map>());
      final parsed = AnalysisParser.parse(output.rawResponse);
      expect(parsed.overallScore, output.result.overallScore);
      expect(parsed.dimensionScores.length, output.result.dimensionScores.length);
      expect(parsed.issues.length, output.result.issues.length);
      expect(parsed.actionItems, output.result.actionItems);
    });

    test('encodeAnalysisList 纯字符串直接落库并可被 decodeStringList 还原', () {
      final encoded = encodeAnalysisList(['第一处做得好', '第二处做得好']);
      expect(encoded, jsonEncode(['第一处做得好', '第二处做得好']));
      expect(decodeStringList(encoded), ['第一处做得好', '第二处做得好']);
      // 兼容旧版本写入的 {"text": ...} 对象形态。
      expect(decodeStringList('[{"text":"第一处做得好"},{"text":"第二处做得好"}]'), ['第一处做得好', '第二处做得好']);
      expect(decodeStringList(encodeAnalysisList([{'text': '对象条目'}, '纯字符串'])), ['对象条目', '纯字符串']);
    });
  });
}
