import 'dart:convert';
import 'dart:typed_data';

import 'package:communication/core/database/app_database.dart';
import 'package:communication/features/analysis/domain/analysis_models.dart';
import 'package:communication/features/practice/data/follow_up_service.dart';
import 'package:communication/features/practice/domain/follow_up_models.dart';
import 'package:communication/features/settings/domain/ai_config.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

FollowUpMessageRow _row(
  String role,
  String content, {
  String id = 'm1',
  int at = 1000,
  String model = '',
}) {
  return FollowUpMessageRow(
    id: id,
    sessionId: 's1',
    resultId: 'r1',
    role: role,
    content: content,
    modelName: model,
    createdAt: at,
  );
}

AnalysisResult _report({
  int score = 82,
  String summary = '开场清楚，但中段打断了对方。',
  String transcript = '小张：这个方案我觉得可以。\n我：不对，你听我说完。',
  List<DimensionScore> dims = const [
    DimensionScore(name: '倾听', score: 70, comment: '有打断'),
  ],
  List<IssueItem> issues = const [
    IssueItem(
      category: '倾听',
      severity: IssueSeverity.high,
      quote: '不对，你听我说完',
      problem: '打断对方',
      suggestion: '先复述对方观点再回应',
    ),
  ],
  List<String> strengths = const ['开场简洁'],
  String rewritten = '我理解你的顾虑，我先复述一下……',
  List<String> actions = const ['每次回应前先停顿一秒'],
}) {
  return AnalysisResult(
    overallScore: score,
    summary: summary,
    dimensionScores: dims,
    transcript: transcript,
    strengths: strengths,
    issues: issues,
    rewrittenSample: rewritten,
    actionItems: actions,
  );
}

class _CapturedRequest {
  _CapturedRequest({required this.options, required this.body});

  final RequestOptions options;
  final Map<String, dynamic> body;
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.statusCode, this.responseBody);

  final int statusCode;
  final Object? responseBody;
  final List<_CapturedRequest> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final raw = options.data;
    requests.add(
      _CapturedRequest(
        options: options,
        body: raw is String
            ? jsonDecode(raw) as Map<String, dynamic>
            : <String, dynamic>{},
      ),
    );
    return ResponseBody.fromString(
      jsonEncode(responseBody),
      statusCode,
      headers: {
        Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_FakeAdapter adapter) {
  final dio = Dio();
  dio.httpClientAdapter = adapter;
  return dio;
}

void main() {
  group('追问上下文工具', () {
    test('clipPromptText 保留短文本，超长时截断并标注', () {
      expect(clipPromptText('  你好  ', 10), '你好');
      expect(clipPromptText('abc', 0), 'abc');
      final long = 'a' * 30;
      final clipped = clipPromptText(long, 10);
      expect(clipped, startsWith('a' * 10));
      expect(clipped, contains('已截断'));
      expect(clipped.length, lessThan(30));
    });

    test('recentFollowUpTurns 过滤空内容与非法角色，并只保留最近若干条', () {
      final history = [
        _row(FollowUpRole.user, '  ', id: 'e1'),
        _row('system', '忽略', id: 'x1'),
        _row(FollowUpRole.user, '问题一', id: 'u1', at: 1),
        _row(FollowUpRole.assistant, '', id: 'a0', at: 2),
        _row(FollowUpRole.assistant, '回答一', id: 'a1', at: 3),
        _row(FollowUpRole.user, '问题二', id: 'u2', at: 4),
      ];
      final all = recentFollowUpTurns(history);
      expect(all.map((t) => t['content']).toList(), ['问题一', '回答一', '问题二']);
      expect(all.map((t) => t['role']).toList(), ['user', 'assistant', 'user']);

      final limited = recentFollowUpTurns(history, limit: 2);
      expect(limited.map((t) => t['content']).toList(), ['回答一', '问题二']);

      final truncated = recentFollowUpTurns([
        _row(FollowUpRole.user, 'b' * (kFollowUpMessageMaxChars + 50)),
      ]);
      expect(truncated.single['content'], contains('已截断'));
      expect(
        truncated.single['content']!.length,
        lessThan(kFollowUpMessageMaxChars + 10),
      );
    });

    test('geminiFollowUpContents 首条必须为 user，assistant 转 model，连续同角色合并', () {
      final contents = geminiFollowUpContents([
        {'role': 'assistant', 'content': '开头的 assistant 应被丢弃'},
        {'role': 'user', 'content': '问题一'},
        {'role': 'user', 'content': '补充一句'},
        {'role': 'assistant', 'content': '回答一'},
        {'role': 'assistant', 'content': '补充回答'},
        {'role': 'user', 'content': '   '},
        {'role': 'user', 'content': '问题二'},
      ]);
      expect(contents.map((c) => c['role']).toList(), ['user', 'model', 'user']);
      String textAt(int i) =>
          ((contents[i]['parts'] as List).first as Map)['text'] as String;
      expect(textAt(0), '问题一\n\n补充一句');
      expect(textAt(1), '回答一\n\n补充回答');
      expect(textAt(2), '问题二');

      expect(geminiFollowUpContents([
        {'role': 'assistant', 'content': '只有 assistant'},
      ]), isEmpty);
      expect(geminiFollowUpContents([]), isEmpty);
    });

    test('buildFollowUpSystemPrompt 把报告要点与回答要求交给模型', () {
      final prompt = buildFollowUpSystemPrompt(
        scenarioName: '向上汇报',
        purposeLabel: '复盘',
        questionText: '季度项目进展汇报',
        customNote: '对方是技术负责人',
        report: _report(),
      );
      expect(prompt, contains('向上汇报（复盘）'));
      expect(prompt, contains('季度项目进展汇报'));
      expect(prompt, contains('对方是技术负责人'));
      expect(prompt, contains('82 分'));
      expect(prompt, contains('开场清楚，但中段打断了对方。'));
      expect(prompt, contains('倾听：70 分'));
      expect(prompt, contains('有打断'));
      expect(prompt, contains('不对，你听我说完'));
      expect(prompt, contains('先复述对方观点再回应'));
      expect(prompt, contains('每次回应前先停顿一秒'));
      expect(prompt, contains('我理解你的顾虑，我先复述一下……'));
      expect(prompt, contains('【转写稿】'));
      expect(prompt, contains('小张：这个方案我觉得可以。'));
      expect(prompt, contains('回答要求'));
      expect(prompt, contains('不要输出 JSON'));
      expect(prompt, contains('[高/倾听]'));
    });

    test('buildFollowUpSystemPrompt 处理缺失信息与超长文本', () {
      final prompt = buildFollowUpSystemPrompt(
        scenarioName: '自由表达',
        purposeLabel: '预训练',
        questionText: '   ',
        customNote: '  ',
        report: _report(
          transcript: '转' * 5000,
          summary: '',
          dims: const [],
          issues: const [],
          strengths: const [],
          rewritten: '',
          actions: const [],
        ),
      );
      expect(prompt, contains('自由表达（预训练）'));
      expect(prompt, contains('【题目】自由表达'));
      expect(prompt, contains('【补充备注】无'));
      expect(prompt, contains('【一句话总结】（无）'));
      expect(prompt, contains('【转写稿】'));
      expect(prompt, contains('已截断'));
      expect(prompt, isNot(contains('转' * 4500)));
      expect(prompt, isNot(contains('【维度得分】')));
      expect(prompt, isNot(contains('【问题诊断】')));
      expect(prompt, isNot(contains('【改写示范】')));
    });

    test('followUpSuggestions 按报告内容生成建议追问', () {
      final full = followUpSuggestions(_report());
      expect(full, hasLength(3));
      expect(full.first, contains('「倾听」'));
      expect(full.any((s) => s.contains('改写示范')), isTrue);

      final generic = followUpSuggestions(
        _report(
          issues: const [
            IssueItem(
              category: '  ',
              severity: IssueSeverity.low,
              quote: '',
              problem: '结构松散',
              suggestion: '',
            ),
          ],
          rewritten: '',
        ),
      );
      expect(generic.first, '第一处问题具体该怎么改？');
      expect(generic, isNotEmpty);

      final bare = followUpSuggestions(
        _report(
          issues: const [],
          rewritten: '',
          strengths: const [],
          actions: const [],
          dims: const [],
        ),
      );
      expect(bare.length, greaterThanOrEqualTo(2));
    });
  });

  group('FollowUpChatClient', () {
    const system = '你是沟通教练。';
    final history = [_row(FollowUpRole.user, '第一处问题怎么改？')];

    test('Mock 通道不发起请求，返回带演示标记的回复', () async {
      final adapter = _FakeAdapter(200, const <String, dynamic>{});
      final client = FollowUpChatClient(const AiConfig(), dio: _dio(adapter));
      expect(client.provider, 'mock');
      final reply = await client.reply(systemPrompt: system, history: history);
      expect(reply.provider, 'mock');
      expect(reply.modelName, 'mock-communication-coach');
      expect(reply.text, contains('Mock 演示回复'));
      expect(reply.text, contains('第一处问题怎么改'));
      expect(adapter.requests, isEmpty);
    });

    test('OpenAI 兼容两段式：使用文本模型、Bearer 鉴权与 system + 多轮历史', () async {
      final adapter = _FakeAdapter(200, {
        'choices': [
          {
            'message': {'role': 'assistant', 'content': '先复述再回应，再给出你的方案。'},
          },
        ],
      });
      const config = AiConfig(
        channel: AnalysisChannel.twoStage,
        provider: AiProvider.openaiCompatible,
        baseUrl: 'https://gateway.example.test/v1/',
        apiKey: 'test-key',
        model: 'main-model',
        textModel: 'text-model',
        temperature: 0.3,
      );
      final client = FollowUpChatClient(config, dio: _dio(adapter));
      final reply = await client.reply(
        systemPrompt: system,
        history: [
          _row(FollowUpRole.user, '第一处问题怎么改？', id: 'u1', at: 1),
          _row(FollowUpRole.assistant, '先复述再回应。', id: 'a1', at: 2, model: 'text-model'),
          _row(FollowUpRole.user, '能给一句完整的话术吗？', id: 'u2', at: 3),
        ],
      );
      expect(reply.text, '先复述再回应，再给出你的方案。');
      expect(reply.modelName, 'text-model');
      expect(reply.provider, 'custom');

      expect(adapter.requests, hasLength(1));
      final req = adapter.requests.single;
      expect(
        req.options.uri.toString(),
        'https://gateway.example.test/v1/chat/completions',
      );
      expect(req.options.headers['Authorization'], 'Bearer test-key');
      expect(req.body['model'], 'text-model');
      expect(req.body['temperature'], 0.3);
      final messages = req.body['messages'] as List;
      expect(messages, hasLength(4));
      expect(messages[0], {'role': 'system', 'content': system});
      expect(messages[1], {'role': 'user', 'content': '第一处问题怎么改？'});
      expect(messages[2], {'role': 'assistant', 'content': '先复述再回应。'});
      expect(messages[3], {'role': 'user', 'content': '能给一句完整的话术吗？'});
    });

    test('baseUrl 已以 /chat/completions 结尾时不重复拼接；openai.com 标记为 openai', () async {
      final adapter = _FakeAdapter(200, {
        'choices': [
          {
            'message': {'content': '好的'},
          },
        ],
      });
      const config = AiConfig(
        channel: AnalysisChannel.direct,
        baseUrl: 'https://api.openai.com/v1/chat/completions',
        apiKey: 'k',
        model: 'gpt-4o-mini',
      );
      final client = FollowUpChatClient(config, dio: _dio(adapter));
      final reply = await client.reply(systemPrompt: system, history: history);
      expect(reply.provider, 'openai');
      expect(reply.modelName, 'gpt-4o-mini');
      expect(
        adapter.requests.single.options.uri.toString(),
        'https://api.openai.com/v1/chat/completions',
      );
      expect(adapter.requests.single.options.headers['Authorization'], 'Bearer k');
    });

    test('Gemini 直连：systemInstruction、contents 角色转换与解析', () async {
      final adapter = _FakeAdapter(200, {
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': '可以这样说：……'},
              ],
            },
          },
        ],
      });
      const config = AiConfig(
        channel: AnalysisChannel.direct,
        provider: AiProvider.gemini,
        baseUrl: 'https://generativelanguage.googleapis.com/v1beta/',
        apiKey: 'gem-key',
        model: 'gemini-2.5-flash',
        temperature: 0.4,
      );
      final client = FollowUpChatClient(config, dio: _dio(adapter));
      expect(client.provider, 'gemini');
      final reply = await client.reply(
        systemPrompt: system,
        history: [
          _row(FollowUpRole.user, '问题一', id: 'u1', at: 1),
          _row(FollowUpRole.assistant, '回答一', id: 'a1', at: 2),
          _row(FollowUpRole.user, '问题二', id: 'u2', at: 3),
        ],
      );
      expect(reply.text, '可以这样说：……');
      expect(reply.modelName, 'gemini-2.5-flash');
      expect(reply.provider, 'gemini');

      final req = adapter.requests.single;
      expect(
        req.options.uri.toString(),
        'https://generativelanguage.googleapis.com/v1beta/models/'
        'gemini-2.5-flash:generateContent',
      );
      expect(req.options.headers['x-goog-api-key'], 'gem-key');
      final sys = req.body['systemInstruction'] as Map;
      expect(((sys['parts'] as List).first as Map)['text'], system);
      final contents = req.body['contents'] as List;
      expect(contents.map((c) => (c as Map)['role']).toList(), [
        'user',
        'model',
        'user',
      ]);
      expect(
        (((contents[1] as Map)['parts'] as List).first as Map)['text'],
        '回答一',
      );
      expect((req.body['generationConfig'] as Map)['temperature'], 0.4);
      expect(req.body.containsKey('messages'), isFalse);
    });

    test('HTTP 400 映射为可展示的「AI 回复失败」提示', () async {
      final adapter = _FakeAdapter(400, {
        'error': {'message': 'model not found'},
      });
      const config = AiConfig(
        channel: AnalysisChannel.twoStage,
        baseUrl: 'https://gateway.example.test/v1',
        apiKey: 'k',
        model: 'm',
      );
      final client = FollowUpChatClient(config, dio: _dio(adapter));
      await expectLater(
        client.reply(systemPrompt: system, history: history),
        throwsA(
          isA<AiAnalysisException>().having(
            (e) => e.message,
            'message',
            allOf(contains('AI 回复失败（HTTP 400）'), contains('model not found')),
          ),
        ),
      );
    });

    test('模型返回空内容时抛错而不是写入空回复', () async {
      final adapter = _FakeAdapter(200, {
        'choices': [
          {
            'message': {'content': '   '},
          },
        ],
      });
      const config = AiConfig(
        channel: AnalysisChannel.twoStage,
        baseUrl: 'https://gateway.example.test/v1',
        apiKey: 'k',
        model: 'm',
      );
      final client = FollowUpChatClient(config, dio: _dio(adapter));
      await expectLater(
        client.reply(systemPrompt: system, history: history),
        throwsA(
          isA<AiAnalysisException>().having(
            (e) => e.message,
            'message',
            contains('没有返回内容'),
          ),
        ),
      );
    });

    test('最后一条不是用户追问时直接抛错，不发起请求', () async {
      final adapter = _FakeAdapter(200, const <String, dynamic>{});
      const config = AiConfig(
        channel: AnalysisChannel.twoStage,
        baseUrl: 'https://gateway.example.test/v1',
        apiKey: 'k',
        model: 'm',
      );
      final client = FollowUpChatClient(config, dio: _dio(adapter));
      await expectLater(
        client.reply(
          systemPrompt: system,
          history: [
            _row(FollowUpRole.user, '问', id: 'u'),
            _row(FollowUpRole.assistant, '答', id: 'a', at: 2),
          ],
        ),
        throwsA(
          isA<AiAnalysisException>().having(
            (e) => e.message,
            'message',
            contains('没有可发送的追问内容'),
          ),
        ),
      );
      expect(adapter.requests, isEmpty);
      expect(
        () => client.reply(systemPrompt: system, history: const []),
        throwsA(isA<AiAnalysisException>()),
      );
    });
  });
}
