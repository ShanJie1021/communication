import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../analysis/data/remote_analyzers.dart';
import '../../analysis/domain/analysis_models.dart';
import '../../settings/data/settings_repository.dart';
import '../../settings/domain/ai_config.dart';
import '../domain/follow_up_models.dart';
import '../domain/session_purpose.dart';

String _trimTrailingSlash(String value) =>
    value.trim().replaceFirst(RegExp(r'/+$'), '');

String _chatCompletionsUrl(String baseUrl) {
  final base = _trimTrailingSlash(baseUrl);
  if (base.endsWith('/chat/completions')) return base;
  return '$base/chat/completions';
}

String _geminiGenerateUrl(AiConfig config) {
  final base = _trimTrailingSlash(config.baseUrl);
  if (base.contains(':generateContent')) return base;
  return '$base/models/${config.model.trim()}:generateContent';
}

String _providerOf(AiConfig config) {
  if (config.isMock) return 'mock';
  if (config.channel == AnalysisChannel.direct &&
      config.provider == AiProvider.gemini) {
    return 'gemini';
  }
  final base = config.baseUrl.toLowerCase();
  return base.contains('api.openai.com') ? 'openai' : 'custom';
}

/// 报告后追问的聊天客户端：复用当前 AI 配置，把报告上下文 + 多轮历史发给模型并取回纯文本回复。
class FollowUpChatClient {
  FollowUpChatClient(this._config, {Dio? dio, this.cancelToken})
    : _dio = dio ?? buildAiDio();

  final AiConfig _config;
  final Dio _dio;

  /// 用户取消等待时触发；传入后本次回复请求随之中止。
  final CancelToken? cancelToken;

  String get provider => _providerOf(_config);

  /// 追问使用的模型：两段式用文本模型（未填则复用主模型），其余用主模型。
  String get modelName => _config.channel == AnalysisChannel.twoStage
      ? _config.effectiveTextModel
      : _config.model.trim();

  Future<FollowUpReply> reply({
    required String systemPrompt,
    required List<FollowUpMessageRow> history,
  }) async {
    final turns = recentFollowUpTurns(history);
    if (turns.isEmpty || turns.last['role'] != FollowUpRole.user) {
      throw const AiAnalysisException('没有可发送的追问内容。');
    }
    if (_config.isMock) {
      return FollowUpReply(
        text: _mockReply(turns.last['content'] ?? ''),
        modelName: 'mock-communication-coach',
        provider: 'mock',
      );
    }
    if (_config.channel == AnalysisChannel.direct &&
        _config.provider == AiProvider.gemini) {
      return _replyGemini(systemPrompt: systemPrompt, turns: turns);
    }
    return _replyOpenAi(systemPrompt: systemPrompt, turns: turns);
  }

  Future<FollowUpReply> _replyOpenAi({
    required String systemPrompt,
    required List<Map<String, String>> turns,
  }) async {
    final model = modelName;
    final body = <String, dynamic>{
      'model': model,
      'temperature': _config.temperature,
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        ...turns,
      ],
    };
    try {
      final response = await _dio.post<dynamic>(
        _chatCompletionsUrl(_config.baseUrl),
        data: jsonEncode(body),
        cancelToken: cancelToken,
        options: Options(
          headers: {
            'Authorization': 'Bearer ${_config.apiKey.trim()}',
            'Content-Type': 'application/json',
          },
          contentType: Headers.jsonContentType,
        ),
      );
      final data = response.data is String
          ? jsonDecode(response.data as String)
          : response.data;
      final text = extractOpenAiText(data).trim();
      if (text.isEmpty) {
        throw const AiAnalysisException('模型没有返回内容，请稍后重试。');
      }
      return FollowUpReply(text: text, modelName: model, provider: provider);
    } catch (e) {
      throw friendlyAiError(e, action: 'AI 回复');
    }
  }

  Future<FollowUpReply> _replyGemini({
    required String systemPrompt,
    required List<Map<String, String>> turns,
  }) async {
    final model = _config.model.trim();
    final contents = geminiFollowUpContents(turns);
    if (contents.isEmpty) {
      throw const AiAnalysisException('没有可发送的追问内容。');
    }
    final body = <String, dynamic>{
      'systemInstruction': {
        'parts': [
          {'text': systemPrompt},
        ],
      },
      'contents': contents,
      'generationConfig': {'temperature': _config.temperature},
    };
    try {
      final response = await _dio.post<dynamic>(
        _geminiGenerateUrl(_config),
        data: jsonEncode(body),
        cancelToken: cancelToken,
        options: Options(
          headers: {
            'x-goog-api-key': _config.apiKey.trim(),
            'Content-Type': 'application/json',
          },
          contentType: Headers.jsonContentType,
        ),
      );
      final data = response.data is String
          ? jsonDecode(response.data as String)
          : response.data;
      final text = extractGeminiText(data).trim();
      if (text.isEmpty) {
        throw const AiAnalysisException('模型没有返回内容，请稍后重试。');
      }
      return FollowUpReply(text: text, modelName: model, provider: provider);
    } catch (e) {
      throw friendlyAiError(e, action: 'AI 回复');
    }
  }

  String _mockReply(String question) {
    final brief = clipPromptText(question, 60);
    return '（Mock 演示回复）你问的是：“$brief”。当前处于 Mock 演示通道，没有调用真实大模型；'
        '切换到“多模态直连”或“两段式 ASR + LLM”并填好配置后，我会结合本次复盘报告与转写稿继续回答。';
  }
}

/// 追问对话编排：保存用户消息 → 组装报告上下文与历史 → 请求模型 → 保存回复。
class FollowUpService {
  FollowUpService(this._db, this._settingsRepo, {this.dio});

  final AppDatabase _db;
  final SettingsRepository _settingsRepo;

  /// 仅测试注入；生产使用 [buildAiDio]。
  final Dio? dio;

  static const Uuid _uuid = Uuid();

  static int _now() => DateTime.now().millisecondsSinceEpoch;

  /// 某个分析结果版本下的追问消息（按时间正序）。
  Stream<List<FollowUpMessageRow>> watchMessages(String resultId) =>
      _db.watchFollowUps(resultId);

  /// 发送一条追问并等待模型回复。用户消息先落库，模型失败时保留消息并抛出异常（可重试）。
  ///
  /// 传入 [cancelToken] 时用户可取消等待：请求立即中止，已保存的用户追问保留，
  /// 不写入 AI 回复，之后可用 [retry] 重新生成。
  Future<void> send({
    required PracticeSessionRow session,
    required String scenarioName,
    required AnalysisResultRow result,
    required String text,
    CancelToken? cancelToken,
  }) async {
    final content = text.trim();
    if (content.isEmpty) {
      throw const AiAnalysisException('请输入想追问的内容。');
    }
    if (content.length > kFollowUpQuestionMaxChars) {
      throw const AiAnalysisException(
        '单条追问最多 $kFollowUpQuestionMaxChars 字，请精简后再发送。',
      );
    }
    await _db.insertFollowUp(
      FollowUpMessagesCompanion.insert(
        id: _uuid.v4(),
        sessionId: session.id,
        resultId: result.id,
        role: FollowUpRole.user,
        content: content,
        createdAt: _now(),
      ),
    );
    await _generateReply(
      session: session,
      scenarioName: scenarioName,
      result: result,
      cancelToken: cancelToken,
    );
  }

  /// 上一条追问没有拿到回复时重试；不会重复插入用户消息。
  Future<void> retry({
    required PracticeSessionRow session,
    required String scenarioName,
    required AnalysisResultRow result,
    CancelToken? cancelToken,
  }) {
    return _generateReply(
      session: session,
      scenarioName: scenarioName,
      result: result,
      cancelToken: cancelToken,
    );
  }

  Future<void> _generateReply({
    required PracticeSessionRow session,
    required String scenarioName,
    required AnalysisResultRow result,
    CancelToken? cancelToken,
  }) async {
    final history = await _db.getFollowUps(result.id);
    if (history.isEmpty || history.last.role != FollowUpRole.user) {
      throw const AiAnalysisException('没有待回复的追问。');
    }
    final config = await _settingsRepo.loadAiConfig();
    final report = AnalysisResult.fromRow(result);
    final systemPrompt = buildFollowUpSystemPrompt(
      scenarioName: scenarioName,
      purposeLabel: SessionPurpose.parse(session.purpose).label,
      questionText: session.title == '自由表达' ? '' : session.title,
      customNote: session.customNote,
      report: report,
    );
    final client = FollowUpChatClient(
      config,
      dio: dio,
      cancelToken: cancelToken,
    );
    final FollowUpReply reply;
    try {
      reply = await client.reply(systemPrompt: systemPrompt, history: history);
    } catch (_) {
      if (cancelToken?.isCancelled ?? false) {
        throw const AiAnalysisException('已取消等待，你的追问已保存，可点「重试上一条」重新生成。');
      }
      rethrow;
    }
    await _db.insertFollowUp(
      FollowUpMessagesCompanion.insert(
        id: _uuid.v4(),
        sessionId: session.id,
        resultId: result.id,
        role: FollowUpRole.assistant,
        content: reply.text,
        modelName: Value(reply.modelName),
        createdAt: _now(),
      ),
    );
  }
}
