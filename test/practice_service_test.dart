import 'dart:convert';
import 'dart:typed_data';

import 'package:communication/core/database/app_database.dart';
import 'package:communication/core/platform/audio_storage.dart';
import 'package:communication/features/analysis/domain/analysis_models.dart';
import 'package:communication/features/practice/data/audio_store.dart';
import 'package:communication/features/practice/data/follow_up_service.dart';
import 'package:communication/features/practice/data/practice_service.dart';
import 'package:communication/features/practice/domain/audio_asset.dart';
import 'package:communication/features/practice/domain/follow_up_models.dart';
import 'package:communication/features/practice/domain/session_purpose.dart';
import 'package:communication/features/scenarios/data/scenario_repository.dart';
import 'package:communication/features/settings/data/settings_repository.dart';
import 'package:communication/features/settings/domain/ai_config.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/in_memory_secret_store.dart';

/// 内存版音频存储：只记录 ref → bytes，便于断言保存与清理。
class _MemoryAudioStorage implements AudioStorage {
  final Map<String, Uint8List> files = {};

  @override
  String buildRef({required String id, required String ext}) =>
      'audio/$id.$ext';

  @override
  Future<String> save({
    required String ref,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    files[ref] = bytes;
    return ref;
  }

  @override
  Future<Uint8List?> read(String ref) async => files[ref];

  @override
  Future<bool> exists(String ref) async => files.containsKey(ref);

  @override
  Future<void> delete(String ref) async {
    files.remove(ref);
  }

  @override
  Future<void> clearAll() async {
    files.clear();
  }
}

/// 请求发出后一直挂起，直到调用方取消 CancelToken 才抛 cancel。
class _HangingAdapter implements HttpClientAdapter {
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    if (cancelFuture != null) {
      await cancelFuture;
    }
    throw DioException(requestOptions: options, type: DioExceptionType.cancel);
  }

  @override
  void close({bool force = false}) {}
}

const _testReplyText = '建议先停顿一秒，再复述对方的观点。';

const _testConfig = AiConfig(
  channel: AnalysisChannel.direct,
  provider: AiProvider.openaiCompatible,
  baseUrl: 'https://example.com/v1',
  apiKey: 'test-key',
  model: 'gpt-4o-mini',
);

Map<String, dynamic> _analysisJson() => {
  'overallScore': 82,
  'summary': '开场清楚，中段略快。',
  'dimensionScores': [
    {'name': '表达清晰度', 'score': 84, 'comment': '用词准确。'},
    {'name': '逻辑结构', 'score': 80, 'comment': '层次基本清楚。'},
  ],
  'transcript': '大家好，我今天想讲三件事。',
  'strengths': ['开场直接'],
  'issues': [
    {
      'category': '表达清晰度',
      'severity': 'medium',
      'quote': '我今天想讲三件事',
      'problem': '信息量偏大',
      'suggestion': '先给结论再展开',
    },
  ],
  'rewrittenSample': '我先把结论说清楚：……',
  'actionItems': ['每段先给结论'],
};

/// 假 HTTP 适配器：分析请求返回合法 JSON 报告，追问请求返回纯文本回复。
class _FakeAiAdapter implements HttpClientAdapter {
  int calls = 0;
  final List<Map<String, dynamic>> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    final body = jsonDecode(options.data as String) as Map<String, dynamic>;
    requests.add(body);
    final messages = body['messages'] as List? ?? const [];
    // 多模态直连的 user 消息 content 是分块数组（含 input_audio），追问是纯字符串。
    final isAnalysis = messages.any((m) => m is Map && m['content'] is List);
    final content = isAnalysis ? jsonEncode(_analysisJson()) : _testReplyText;
    return ResponseBody.fromString(
      jsonEncode({
        'choices': [
          {
            'message': {'role': 'assistant', 'content': content},
          },
        ],
      }),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

AudioAsset _asset() {
  return AudioAsset(
    bytes: Uint8List.fromList([1, 2, 3, 4]),
    mimeType: 'audio/wav',
    ext: 'wav',
    durationMs: 60000,
    sourceType: AudioSourceType.recorded,
  );
}

void main() {
  late AppDatabase db;
  late _MemoryAudioStorage storage;
  late SettingsRepository settings;
  late ScenarioRepository scenarioRepo;
  late PracticeService service;
  late ScenarioRow scenario;
  late _FakeAiAdapter ai;
  late Dio aiDio;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    scenarioRepo = ScenarioRepository(db);
    await scenarioRepo.ensureSeeded();
    storage = _MemoryAudioStorage();
    settings = SettingsRepository(db, secretStore: InMemorySecretStore());
    await settings.saveAiConfig(_testConfig);
    ai = _FakeAiAdapter();
    aiDio = Dio()..httpClientAdapter = ai;
    service = PracticeService(db, AudioStore(storage), settings, dio: aiDio);
    scenario = (await db.getScenarioByCode('interview'))!;
  });

  tearDown(() async {
    await db.close();
  });

  Future<String> createSession({
    SessionPurpose purpose = SessionPurpose.review,
  }) {
    return service.createSession(
      scenario: scenario,
      asset: _asset(),
      questionText: '请做一分钟自我介绍',
      customNote: '校招终面',
      purpose: purpose,
    );
  }

  group('PracticeService 编排', () {
    test('建会话会落库并保存音频文件', () async {
      final sessionId = await createSession(purpose: SessionPurpose.pretrain);
      final session = (await db.getSession(sessionId))!;

      expect(session.status, SessionStatus.pending);
      expect(session.purpose, SessionPurpose.pretrain.wire);
      expect(session.title, '请做一分钟自我介绍');
      expect(session.customNote, '校招终面');
      expect(storage.files.keys, contains(session.audioRef));
      expect(await db.getResults(sessionId), isEmpty);
    });

    test('真实通道分析生成报告；重析追加新版本并切换 latest', () async {
      final sessionId = await createSession();

      final first = await service.analyzeSession(sessionId);
      expect(first.result.overallScore, 82);
      expect(first.result.dimensionScores, hasLength(2));
      expect(first.result.transcript, contains('大家好'));

      final firstRows = await db.getResults(sessionId);
      expect(firstRows.length, 1);
      final firstId = firstRows.first.id;
      final firstCreatedAt = firstRows.first.createdAt;
      expect(firstRows.first.isLatest, 1);
      expect(firstRows.first.promptSnapshot, contains(scenario.name));
      expect(firstRows.first.provider, 'custom');
      expect(firstRows.first.modelName, 'gpt-4o-mini');
      expect(ai.calls, 1);

      final done = (await db.getSession(sessionId))!;
      expect(done.status, SessionStatus.completed);
      expect(done.promptUsed, contains(scenario.name));
      expect(done.errorMessage, isEmpty);

      const overridePrompt = '你是面试官。场景：{{scenario_name}}。题目：{{question_text}}。';
      await service.analyzeSession(
        sessionId,
        override: const AnalyzeOverride(promptTemplate: overridePrompt),
      );

      final rows = await db.getResults(sessionId);
      expect(rows.length, 2);
      expect(rows.where((r) => r.isLatest == 1).length, 1);
      expect((await db.getResult(firstId))!.isLatest, 0);

      final latest = (await db.getLatestResult(sessionId))!;
      expect(latest.id, isNot(firstId));
      // 即使两次分析落在同一毫秒，新版本的时间戳也严格更大，排序稳定。
      expect(latest.createdAt, greaterThan(firstCreatedAt));
      expect(latest.promptSnapshot, contains('你是面试官'));
      expect(latest.promptSnapshot, contains('请做一分钟自我介绍'));
      expect(latest.promptSnapshot, isNot(contains('{{')));
      expect(ai.calls, 2);
    });

    test('AI 接口未配置完整时分析被拦截并写入可读错误，不发起请求', () async {
      await settings.resetAiConfig();
      final sessionId = await createSession();

      await expectLater(
        () => service.analyzeSession(sessionId),
        throwsA(
          isA<AiAnalysisException>().having(
            (e) => e.message,
            'message',
            contains('AI 通道尚未配置完整'),
          ),
        ),
      );

      final failed = (await db.getSession(sessionId))!;
      expect(failed.status, SessionStatus.failed);
      expect(failed.errorMessage, contains('Base URL'));
      expect(ai.calls, 0);
      expect(await db.getResults(sessionId), isEmpty);
    });

    test('音频缺失时分析失败并写入 errorMessage，不产生结果', () async {
      final sessionId = await createSession();
      storage.files.clear();

      await expectLater(
        () => service.analyzeSession(sessionId),
        throwsA(
          isA<AiAnalysisException>().having(
            (e) => e.message,
            'message',
            contains('找不到该记录的音频数据'),
          ),
        ),
      );

      final failed = (await db.getSession(sessionId))!;
      expect(failed.status, SessionStatus.failed);
      expect(failed.errorMessage, contains('找不到该记录的音频数据'));
      expect(await db.getResults(sessionId), isEmpty);
    });

    test('重析失败时保留旧版本与 completed 状态，只记录错误', () async {
      final sessionId = await createSession();
      await service.analyzeSession(sessionId);
      storage.files.clear();

      await expectLater(
        () => service.analyzeSession(sessionId),
        throwsA(isA<AiAnalysisException>()),
      );

      final session = (await db.getSession(sessionId))!;
      expect(session.status, SessionStatus.completed);
      expect(session.errorMessage, contains('找不到该记录的音频数据'));
      expect((await db.getResults(sessionId)).length, 1);
    });

    test('取消分析会中止请求、保留音频并记为失败', () async {
      final config = const AiConfig(
        channel: AnalysisChannel.direct,
        provider: AiProvider.openaiCompatible,
        baseUrl: 'https://example.com/v1',
        apiKey: 'test-key',
        model: 'gpt-4o-mini',
      );
      await settings.saveAiConfig(config);

      final adapter = _HangingAdapter();
      final dio = Dio()..httpClientAdapter = adapter;
      final cancelService = PracticeService(
        db,
        AudioStore(storage),
        settings,
        dio: dio,
      );
      final sessionId = await createSession();

      final token = CancelToken();
      final pending = cancelService.analyzeSession(
        sessionId,
        cancelToken: token,
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      token.cancel('用户取消分析');

      await expectLater(
        pending,
        throwsA(
          isA<AiAnalysisException>().having(
            (e) => e.message,
            'message',
            contains('已取消分析'),
          ),
        ),
      );
      final session = (await db.getSession(sessionId))!;
      expect(session.status, SessionStatus.failed);
      expect(session.errorMessage, contains('已取消分析'));
      expect(storage.files.keys, contains(session.audioRef));
      expect(await db.getResults(sessionId), isEmpty);
      expect(adapter.calls, lessThanOrEqualTo(1));
    });

    test('删除会话级联清理结果、追问与音频文件', () async {
      final sessionId = await createSession();
      await service.analyzeSession(sessionId);
      final session = (await db.getSession(sessionId))!;
      final result = (await db.getLatestResult(sessionId))!;

      final followUps = FollowUpService(db, settings, dio: aiDio);
      await followUps.send(
        session: session,
        scenarioName: scenario.name,
        result: result,
        text: '我该怎么改开场？',
      );
      expect((await db.getFollowUps(result.id)).length, 2);

      final audioRef = session.audioRef;
      await service.deleteSession(sessionId);

      expect(await db.getSession(sessionId), isNull);
      expect(await db.getResults(sessionId), isEmpty);
      expect(await db.getFollowUps(result.id), isEmpty);
      expect(storage.files.containsKey(audioRef), isFalse);
    });

    test('启动时把残留的 analyzing 记录统一标记为失败', () async {
      final sessionId = await createSession();
      await db.updateSession(
        sessionId,
        const PracticeSessionsCompanion(status: Value(SessionStatus.analyzing)),
      );

      final affected = await db.failStaleAnalyzingSessions(
        errorMessage: '上次分析没有完成（App 被关闭或系统中断），请重试。',
        updatedAt: 123,
      );

      expect(affected, 1);
      final session = (await db.getSession(sessionId))!;
      expect(session.status, SessionStatus.failed);
      expect(session.errorMessage, contains('上次分析没有完成'));
      expect(storage.files.keys, contains(session.audioRef));
    });
  });

  group('FollowUpService 编排（真实通道 + 假 HTTP）', () {
    test('用户追问先落库，真实回复记录模型名；无待回复时 retry 拦截', () async {
      final sessionId = await createSession();
      await service.analyzeSession(sessionId);
      final session = (await db.getSession(sessionId))!;
      final result = (await db.getLatestResult(sessionId))!;
      final followUps = FollowUpService(db, settings, dio: aiDio);

      await followUps.send(
        session: session,
        scenarioName: scenario.name,
        result: result,
        text: '  我该怎么改开场？  ',
      );

      final rows = await db.getFollowUps(result.id);
      expect(rows.length, 2);
      expect(rows.first.role, FollowUpRole.user);
      expect(rows.first.content, '我该怎么改开场？');
      expect(rows.last.role, FollowUpRole.assistant);
      expect(rows.last.content, _testReplyText);
      expect(rows.last.modelName, 'gpt-4o-mini');

      // 追问请求复用当前配置：带报告上下文的 system + 用户问题。
      final request = ai.requests.last;
      expect(request['model'], 'gpt-4o-mini');
      final messages = request['messages'] as List;
      expect(messages, hasLength(2));
      expect(messages.first['role'], 'system');
      expect(messages.first['content'], contains(scenario.name));
      expect(messages.first['content'], contains('开场清楚，中段略快。'));
      expect(messages.last, {'role': 'user', 'content': '我该怎么改开场？'});

      // 最后一条已经是 AI 回复，重试不会重复插入用户消息。
      await expectLater(
        () => followUps.retry(
          session: session,
          scenarioName: scenario.name,
          result: result,
        ),
        throwsA(isA<AiAnalysisException>()),
      );
      expect((await db.getFollowUps(result.id)).length, 2);

      // 空内容与超长追问在落库前被拦截。
      await expectLater(
        () => followUps.send(
          session: session,
          scenarioName: scenario.name,
          result: result,
          text: '   ',
        ),
        throwsA(isA<AiAnalysisException>()),
      );
      await expectLater(
        () => followUps.send(
          session: session,
          scenarioName: scenario.name,
          result: result,
          text: '字' * (kFollowUpQuestionMaxChars + 1),
        ),
        throwsA(isA<AiAnalysisException>()),
      );
      // 被拦截的两条追问都没有写入数据库。
      expect((await db.getFollowUps(result.id)).length, 2);
    });

    test('取消等待只保留用户追问，之后可重试补上回复', () async {
      final sessionId = await createSession();
      await service.analyzeSession(sessionId);
      final session = (await db.getSession(sessionId))!;
      final result = (await db.getLatestResult(sessionId))!;

      final adapter = _HangingAdapter();
      final dio = Dio()..httpClientAdapter = adapter;
      final followUps = FollowUpService(db, settings, dio: dio);

      final token = CancelToken();
      final pending = followUps.send(
        session: session,
        scenarioName: scenario.name,
        result: result,
        text: '开场怎么改？',
        cancelToken: token,
      );
      await Future<void>.delayed(const Duration(milliseconds: 100));
      token.cancel('用户取消等待');

      await expectLater(
        pending,
        throwsA(
          isA<AiAnalysisException>().having(
            (e) => e.message,
            'message',
            contains('已取消等待'),
          ),
        ),
      );
      final afterCancel = await db.getFollowUps(result.id);
      expect(afterCancel.length, 1);
      expect(afterCancel.single.role, FollowUpRole.user);
      expect(afterCancel.single.content, '开场怎么改？');

      // 换用正常响应的适配器重试「重试上一条」，应补上 AI 回复且不重复插入用户消息。
      final retryFollowUps = FollowUpService(db, settings, dio: aiDio);
      await retryFollowUps.retry(
        session: session,
        scenarioName: scenario.name,
        result: result,
      );
      final afterRetry = await db.getFollowUps(result.id);
      expect(afterRetry.length, 2);
      expect(afterRetry.last.role, FollowUpRole.assistant);
      expect(afterRetry.last.content, _testReplyText);
    });

    test('连续追问的消息时间戳严格递增，顺序不会因同毫秒而错乱', () async {
      final sessionId = await createSession();
      await service.analyzeSession(sessionId);
      final session = (await db.getSession(sessionId))!;
      final result = (await db.getLatestResult(sessionId))!;
      final followUps = FollowUpService(db, settings, dio: aiDio);

      await followUps.send(
        session: session,
        scenarioName: scenario.name,
        result: result,
        text: '第一问',
      );
      await followUps.send(
        session: session,
        scenarioName: scenario.name,
        result: result,
        text: '第二问',
      );

      final rows = await db.getFollowUps(result.id);
      expect(rows.length, 4);
      expect(rows.map((r) => r.role).toList(), [
        FollowUpRole.user,
        FollowUpRole.assistant,
        FollowUpRole.user,
        FollowUpRole.assistant,
      ]);
      expect(rows[0].content, '第一问');
      expect(rows[2].content, '第二问');
      for (var i = 1; i < rows.length; i++) {
        expect(rows[i].createdAt, greaterThan(rows[i - 1].createdAt));
      }
    });
  });
}
