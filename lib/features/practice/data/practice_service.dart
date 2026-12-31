import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/prompt/prompt_composer.dart';
import '../../analysis/data/remote_analyzers.dart';
import '../../analysis/domain/analysis_models.dart';
import '../../scenarios/domain/scenario_models.dart';
import '../../settings/data/settings_repository.dart';
import '../domain/audio_asset.dart';
import '../domain/session_purpose.dart';
import 'audio_store.dart';

/// 练习会话状态常量。
class SessionStatus {
  SessionStatus._();

  static const String pending = 'pending';
  static const String analyzing = 'analyzing';
  static const String completed = 'completed';
  static const String failed = 'failed';
}

/// 分析时的场景 Prompt / 考核维度覆盖（“调整 Prompt 并重析”使用）。
class AnalyzeOverride {
  const AnalyzeOverride({this.promptTemplate, this.rubric});

  final String? promptTemplate;
  final List<RubricDimension>? rubric;
}

/// 练习核心编排：落库、拼装 Prompt、调用 AI、保存多版本结果、失败留痕与清理。
class PracticeService {
  PracticeService(this._db, this._audioStore, this._settingsRepo, {this._dio});

  final AppDatabase _db;
  final AudioStore _audioStore;
  final SettingsRepository _settingsRepo;
  final Dio? _dio;

  static const Uuid _uuid = Uuid();

  static int _now() => DateTime.now().millisecondsSinceEpoch;

  /// 新建练习：保存音频字节与 session 行（此时还没有分析结果）。
  Future<String> createSession({
    required ScenarioRow scenario,
    required AudioAsset asset,
    required String questionText,
    required String customNote,
    SessionPurpose purpose = SessionPurpose.review,
  }) async {
    final ref = await _audioStore.save(asset);
    final now = _now();
    final sessionId = _uuid.v4();
    final trimmedQuestion = questionText.trim();
    await _db.insertSession(
      PracticeSessionsCompanion.insert(
        id: sessionId,
        scenarioId: scenario.id,
        sourceType: asset.sourceType.wire,
        purpose: Value(purpose.wire),
        createdAt: now,
        updatedAt: now,
        status: const Value(SessionStatus.pending),
        // title 保存完整题目文本（未选题目时为“自由表达”），重析时用作 {{question_text}}。
        title: Value(trimmedQuestion.isEmpty ? '自由表达' : trimmedQuestion),
        promptUsed: const Value(''),
        customNote: Value(customNote.trim()),
        audioRef: Value(ref),
        audioMime: Value(asset.mimeType),
        durationMs: Value(asset.durationMs),
        fileSizeBytes: Value(asset.bytes.length),
        errorMessage: const Value(''),
      ),
    );
    return sessionId;
  }

  /// 对指定 session 执行一次分析；成功写入新版本结果并设为 latest，失败写入 errorMessage 后抛出。
  ///
  /// 传入 [cancelToken] 时用户可在分析过程中取消：请求会立即中止，已保存的音频与
  /// 会话保留，本次记为失败并给出「已取消」提示，之后可直接重试同一个会话。
  Future<AiAnalysisOutput> analyzeSession(
    String sessionId, {
    AnalyzeOverride? override,
    CancelToken? cancelToken,
  }) async {
    final session = await _db.getSession(sessionId);
    if (session == null) {
      throw const AiAnalysisException('记录不存在或已被删除。');
    }
    final scenario = await _db.getScenario(session.scenarioId);
    if (scenario == null) {
      throw const AiAnalysisException('该记录所属的场景已不存在，无法分析。');
    }

    await _db.updateSession(
      sessionId,
      const PracticeSessionsCompanion(
        status: Value(SessionStatus.analyzing),
        errorMessage: Value(''),
      ),
    );

    try {
      final bytes = await _audioStore.readBytes(session.audioRef);
      if (bytes == null || bytes.isEmpty) {
        throw const AiAnalysisException('找不到该记录的音频数据，无法分析；请重新录制或上传。');
      }
      final config = await _settingsRepo.loadAiConfig();
      final configError = config.validate();
      if (configError != null) {
        throw AiAnalysisException(
          'AI 通道尚未配置完整：$configError。请到“设置 → AI 分析通道”完成配置后再开始。',
        );
      }
      final rubric =
          override?.rubric ?? RubricCodec.decode(scenario.rubricJson);
      final template = override?.promptTemplate ?? scenario.promptTemplate;
      final questionText = session.title == '自由表达' ? '' : session.title;
      final durationSec = (session.durationMs / 1000).round();
      final context = PromptContext(
        scenarioName: scenario.name,
        rubricList: RubricCodec.renderList(rubric),
        questionText: questionText,
        durationSec: durationSec,
        customNote: session.customNote,
      );
      final renderedPrompt = PromptComposer.renderTemplate(template, context);
      final finalPrompt = PromptComposer.buildFinalPrompt(renderedPrompt);
      final ext = _extOfRef(session.audioRef, session.audioMime);
      final request = AnalyzeRequest(
        scenarioCode: scenario.code,
        scenarioName: scenario.name,
        rubric: rubric,
        questionText: questionText,
        durationSec: durationSec,
        customNote: session.customNote,
        promptTemplate: template,
        renderedPrompt: renderedPrompt,
        finalPrompt: finalPrompt,
        audioBytes: bytes,
        audioMime: session.audioMime,
        audioExt: ext,
      );

      final analyzer = buildAnalyzer(
        config,
        dio: _dio,
        cancelToken: cancelToken,
      );
      final output = await analyzer.analyze(request);
      final result = output.result;
      final resultId = _uuid.v4();
      final now = _now();
      // 同一毫秒内多次重析时让新版本时间戳严格递增，避免版本顺序被随机 UUID 影响。
      final existingResults = await _db.getResults(sessionId);
      final resultAt =
          existingResults.isEmpty || now > existingResults.first.createdAt
          ? now
          : existingResults.first.createdAt + 1;
      await _db.transaction(() async {
        await _db.insertAnalysisResult(
          AnalysisResultsCompanion.insert(
            id: resultId,
            sessionId: sessionId,
            createdAt: resultAt,
            promptVersionUsed: Value(scenario.promptVersion),
            // 记录本次使用的可编辑层 Prompt 快照（已渲染占位符）；锁定层由客户端常量提供。
            promptSnapshot: Value(renderedPrompt),
            isLatest: const Value(1),
            provider: Value(
              output.provider.isEmpty ? analyzer.provider : output.provider,
            ),
            modelName: Value(
              output.modelName.isEmpty ? analyzer.modelName : output.modelName,
            ),
            overallScore: Value(result.overallScore.clamp(0, 100)),
            summary: Value(result.summary),
            transcript: Value(result.transcript),
            dimensionScoresJson: Value(
              encodeDimensionScoreList(result.dimensionScores),
            ),
            strengthsJson: Value(encodeAnalysisList(result.strengths)),
            issuesJson: Value(encodeIssueList(result.issues)),
            rewrittenSample: Value(result.rewrittenSample),
            actionItemsJson: Value(encodeAnalysisList(result.actionItems)),
            rawResponse: Value(output.rawResponse),
            latencyMs: Value(output.latencyMs),
          ),
        );
        await _db.markResultAsLatest(sessionId, resultId);
        await _db.updateSession(
          sessionId,
          PracticeSessionsCompanion(
            status: const Value(SessionStatus.completed),
            promptUsed: Value(renderedPrompt),
            errorMessage: const Value(''),
            updatedAt: Value(now),
          ),
        );
      });
      return output;
    } catch (e) {
      final cancelled = cancelToken?.isCancelled ?? false;
      final error = cancelled
          ? const AiAnalysisException('已取消分析，音频与本次记录已保留，可稍后重试。')
          : (e is AiAnalysisException
                ? e
                : friendlyAiError(e, action: 'AI 分析'));
      final hasResult = (await _db.getResults(sessionId)).isNotEmpty;
      final raw = error.detail?.trim() ?? '';
      final buffer = StringBuffer(error.message);
      if (raw.isNotEmpty) {
        final clipped = raw.length > 6000 ? '${raw.substring(0, 6000)}…' : raw;
        buffer
          ..writeln()
          ..writeln()
          ..writeln('[原始返回 / 调试信息]')
          ..write(clipped);
      }
      await _db.updateSession(
        sessionId,
        PracticeSessionsCompanion(
          // 重析失败时保留旧结果与 completed 状态，只记录本次错误。
          status: Value(
            hasResult ? SessionStatus.completed : SessionStatus.failed,
          ),
          errorMessage: Value(buffer.toString()),
          updatedAt: Value(_now()),
        ),
      );
      throw error;
    }
  }

  /// 重试分析前同步用户可能修改过的题目与补充备注。
  Future<void> updateSessionInputs(
    String sessionId, {
    required String questionText,
    required String customNote,
  }) {
    final trimmedQuestion = questionText.trim();
    return _db.updateSession(
      sessionId,
      PracticeSessionsCompanion(
        title: Value(trimmedQuestion.isEmpty ? '自由表达' : trimmedQuestion),
        customNote: Value(customNote.trim()),
        updatedAt: Value(_now()),
      ),
    );
  }

  Future<void> updatePromptUsed(String sessionId, String promptUsed) {
    return _db.updateSession(
      sessionId,
      PracticeSessionsCompanion(
        promptUsed: Value(promptUsed),
        updatedAt: Value(_now()),
      ),
    );
  }

  /// 删除一次练习：级联删除结果与对话，并清理对应的音频文件。
  Future<void> deleteSession(String sessionId) async {
    final audioRef = await _db.deleteSessionCascade(sessionId);
    if (audioRef != null && audioRef.trim().isNotEmpty) {
      try {
        await _audioStore.delete(audioRef);
      } catch (_) {
        // 音频文件清理失败不影响记录删除。
      }
    }
  }

  /// 读取某类练习的音频字节（播放器用）。
  Future<Uint8List?> readAudio(String audioRef) =>
      _audioStore.readBytes(audioRef);

  static String _extOfRef(String ref, String mime) {
    final last = ref.split('.').last;
    if (ref.contains('.') && last.length <= 5) return last.toLowerCase();
    final slash = mime.indexOf('/');
    if (slash >= 0 && slash < mime.length - 1) {
      final sub = mime.substring(slash + 1).split(';').first.trim();
      if (sub.isNotEmpty) return sub == 'mpeg' ? 'mp3' : sub;
    }
    return 'bin';
  }
}
