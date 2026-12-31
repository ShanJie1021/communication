import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// 沟通场景（预置 + 自定义）。删除统一走软归档 [isArchived]。
@DataClassName('ScenarioRow')
class Scenarios extends Table {
  TextColumn get id => text()();
  TextColumn get code => text().unique()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get iconKey =>
      text().withDefault(const Constant('message-circle'))();
  TextColumn get accentColor => text().withDefault(const Constant('#4F7CFF'))();
  TextColumn get rubricJson => text().withDefault(const Constant('[]'))();
  TextColumn get promptTemplate => text()();
  TextColumn get defaultPromptTemplate =>
      text().withDefault(const Constant(''))();
  TextColumn get realtimeSystemPrompt =>
      text().withDefault(const Constant(''))();
  IntColumn get promptVersion => integer().withDefault(const Constant(1))();
  TextColumn get samplePromptsJson =>
      text().withDefault(const Constant('[]'))();
  IntColumn get isPreset => integer().withDefault(const Constant(0))();
  IntColumn get isArchived => integer().withDefault(const Constant(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 场景 Prompt / 考核维度的历史修订版本。
@DataClassName('PromptRevisionRow')
class ScenarioPromptRevisions extends Table {
  TextColumn get id => text()();
  TextColumn get scenarioId => text().references(Scenarios, #id)();
  IntColumn get version => integer()();
  TextColumn get promptTemplate => text()();
  TextColumn get rubricJson => text()();
  TextColumn get changeNote => text().withDefault(const Constant(''))();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 一次练习（同一段录音可产生多个分析版本）。
@DataClassName('PracticeSessionRow')
class PracticeSessions extends Table {
  TextColumn get id => text()();
  TextColumn get scenarioId => text().references(Scenarios, #id)();
  TextColumn get sessionMode =>
      text().withDefault(const Constant('monologue_record'))();

  /// 本次用途：review = 复盘已发生的沟通，pretrain = 为重要沟通做预训练。
  TextColumn get purpose => text().withDefault(const Constant('review'))();
  TextColumn get sourceType => text()();
  TextColumn get status => text().withDefault(const Constant('draft'))();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get promptUsed => text().withDefault(const Constant(''))();
  TextColumn get customNote => text().withDefault(const Constant(''))();
  TextColumn get audioRef => text().withDefault(const Constant(''))();
  TextColumn get audioMime => text().withDefault(const Constant(''))();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  IntColumn get fileSizeBytes => integer().withDefault(const Constant(0))();
  TextColumn get errorMessage => text().withDefault(const Constant(''))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 结构化的 AI 分析结果，支持同一 session 的多版本对比。
@DataClassName('AnalysisResultRow')
class AnalysisResults extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(PracticeSessions, #id)();
  IntColumn get promptVersionUsed => integer().withDefault(const Constant(1))();
  TextColumn get promptSnapshot => text().withDefault(const Constant(''))();
  IntColumn get isLatest => integer().withDefault(const Constant(1))();
  TextColumn get provider => text().withDefault(const Constant('openai'))();
  TextColumn get modelName => text().withDefault(const Constant(''))();
  IntColumn get overallScore => integer().withDefault(const Constant(0))();
  TextColumn get summary => text().withDefault(const Constant(''))();
  TextColumn get transcript => text().withDefault(const Constant(''))();
  TextColumn get dimensionScoresJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get strengthsJson => text().withDefault(const Constant('[]'))();
  TextColumn get issuesJson => text().withDefault(const Constant('[]'))();
  TextColumn get rewrittenSample => text().withDefault(const Constant(''))();
  TextColumn get actionItemsJson => text().withDefault(const Constant('[]'))();
  TextColumn get rawResponse => text().withDefault(const Constant(''))();
  IntColumn get latencyMs => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 复盘后的 AI 追问对话：绑定到某个分析结果版本，支持围绕报告继续多轮沟通。
@DataClassName('FollowUpMessageRow')
class FollowUpMessages extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(PracticeSessions, #id)();
  TextColumn get resultId => text().references(AnalysisResults, #id)();

  /// user = 用户追问，assistant = 大模型回复。
  TextColumn get role => text()();
  TextColumn get content => text()();
  TextColumn get modelName => text().withDefault(const Constant(''))();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 预留：实时语音对练的多轮对话。
@DataClassName('ConversationTurnRow')
class ConversationTurns extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(PracticeSessions, #id)();
  IntColumn get turnIndex => integer()();
  TextColumn get role => text()();
  TextColumn get transcript => text().withDefault(const Constant(''))();
  TextColumn get audioRef => text().withDefault(const Constant(''))();
  IntColumn get startMs => integer().withDefault(const Constant(0))();
  IntColumn get endMs => integer().withDefault(const Constant(0))();
  TextColumn get turnFeedbackJson => text().withDefault(const Constant(''))();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 早期音频兜底存储表（保留以兼容已有数据库；当前音频统一存应用私有目录文件）。
@DataClassName('AudioBlobRow')
class AudioBlobs extends Table {
  TextColumn get key => text()();
  TextColumn get mimeType => text().withDefault(const Constant(''))();
  BlobColumn get bytes => blob()();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {key};
}

/// 键值型应用设置（AI 配置等）。
@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get valueJson => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Scenarios,
    ScenarioPromptRevisions,
    PracticeSessions,
    AnalysisResults,
    FollowUpMessages,
    ConversationTurns,
    AudioBlobs,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'communication');
  }

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_scenarios_archived_sort '
        'ON scenarios (is_archived, sort_order)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_revisions_scenario_version '
        'ON scenario_prompt_revisions (scenario_id, version DESC)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_sessions_scenario_created '
        'ON practice_sessions (scenario_id, created_at DESC)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_sessions_status '
        'ON practice_sessions (status)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_results_session_created '
        'ON analysis_results (session_id, created_at DESC)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_turns_session_index '
        'ON conversation_turns (session_id, turn_index)',
      );
      await _createFollowUpIndex();
    },
    onUpgrade: (m, from, to) async {
      // v2：练习会话新增“用途”（复盘 / 预训练）。历史记录默认视为复盘。
      if (from < 2) {
        await m.addColumn(practiceSessions, practiceSessions.purpose);
      }
      // v3：复盘后的 AI 追问对话（按分析结果版本归档）。
      if (from < 3) {
        await m.createTable(followUpMessages);
        await _createFollowUpIndex();
      }
    },
  );

  /// 追问对话按结果版本查询的索引（新建与 v3 升级共用）。
  Future<void> _createFollowUpIndex() {
    return customStatement(
      'CREATE INDEX IF NOT EXISTS idx_followups_result_created '
      'ON follow_up_messages (result_id, created_at)',
    );
  }

  // ---------------------------------------------------------------------------
  // 场景
  // ---------------------------------------------------------------------------

  Stream<List<ScenarioRow>> watchScenarios({bool archived = false}) {
    final query = select(scenarios)
      ..where((t) => t.isArchived.equals(archived ? 1 : 0))
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.createdAt),
      ]);
    return query.watch();
  }

  Stream<List<ScenarioRow>> watchAllScenarios() {
    final query = select(scenarios)
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.createdAt),
      ]);
    return query.watch();
  }

  Future<List<ScenarioRow>> getAllScenarios() {
    final query = select(scenarios)
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.createdAt),
      ]);
    return query.get();
  }

  Future<ScenarioRow?> getScenario(String id) {
    return (select(scenarios)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<ScenarioRow?> getScenarioByCode(String code) {
    return (select(
      scenarios,
    )..where((t) => t.code.equals(code))).getSingleOrNull();
  }

  Stream<ScenarioRow?> watchScenario(String id) {
    return (select(
      scenarios,
    )..where((t) => t.id.equals(id))).watchSingleOrNull();
  }

  Future<void> insertScenario(ScenariosCompanion companion) {
    return into(scenarios).insert(companion);
  }

  Future<int> updateScenario(String id, ScenariosCompanion companion) {
    return (update(scenarios)..where((t) => t.id.equals(id))).write(companion);
  }

  // ---------------------------------------------------------------------------
  // Prompt 修订版本
  // ---------------------------------------------------------------------------

  Future<void> insertRevision(ScenarioPromptRevisionsCompanion companion) {
    return into(scenarioPromptRevisions).insert(companion);
  }

  Stream<List<PromptRevisionRow>> watchRevisions(String scenarioId) {
    final query = select(scenarioPromptRevisions)
      ..where((t) => t.scenarioId.equals(scenarioId))
      ..orderBy([(t) => OrderingTerm.desc(t.version)]);
    return query.watch();
  }

  Future<List<PromptRevisionRow>> getRevisions(String scenarioId) {
    final query = select(scenarioPromptRevisions)
      ..where((t) => t.scenarioId.equals(scenarioId))
      ..orderBy([(t) => OrderingTerm.desc(t.version)]);
    return query.get();
  }

  Future<PromptRevisionRow?> getRevision(String id) {
    return (select(
      scenarioPromptRevisions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// 仅保留每个场景最近 [keep] 条修订版本，防止本地库无限膨胀。
  Future<void> pruneRevisions(String scenarioId, {int keep = 20}) async {
    final all = await getRevisions(scenarioId);
    if (all.length <= keep) return;
    final staleIds = all.skip(keep).map((r) => r.id).toList();
    await (delete(
      scenarioPromptRevisions,
    )..where((t) => t.id.isIn(staleIds))).go();
  }

  // ---------------------------------------------------------------------------
  // 练习会话
  // ---------------------------------------------------------------------------

  Stream<List<PracticeSessionRow>> watchSessions() {
    final query = select(practiceSessions)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch();
  }

  Stream<List<PracticeSessionRow>> watchSessionsByScenario(String scenarioId) {
    final query = select(practiceSessions)
      ..where((t) => t.scenarioId.equals(scenarioId))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch();
  }

  Stream<PracticeSessionRow?> watchSession(String id) {
    return (select(
      practiceSessions,
    )..where((t) => t.id.equals(id))).watchSingleOrNull();
  }

  Future<PracticeSessionRow?> getSession(String id) {
    return (select(
      practiceSessions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> insertSession(PracticeSessionsCompanion companion) {
    return into(practiceSessions).insert(companion);
  }

  Future<int> updateSession(String id, PracticeSessionsCompanion companion) {
    return (update(
      practiceSessions,
    )..where((t) => t.id.equals(id))).write(companion);
  }

  /// 把残留的「分析中」记录统一标记为失败；App 启动时调用（分析只在当前进程内执行，
  /// 上次进程被关闭或系统回收后残留的 analyzing 不可能再完成）。返回受影响的行数。
  Future<int> failStaleAnalyzingSessions({
    required String errorMessage,
    required int updatedAt,
  }) {
    return (update(
      practiceSessions,
    )..where((t) => t.status.equals('analyzing'))).write(
      PracticeSessionsCompanion(
        status: const Value('failed'),
        errorMessage: Value(errorMessage),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<List<PracticeSessionRow>> getSessionsForScenario(String scenarioId) {
    final query = select(practiceSessions)
      ..where((t) => t.scenarioId.equals(scenarioId));
    return query.get();
  }

  /// 删除会话及其分析结果、追问对话、对话轮次；返回 audio_ref 供上层清理音频文件。
  Future<String?> deleteSessionCascade(String sessionId) {
    return transaction(() async {
      final session = await getSession(sessionId);
      await (delete(
        followUpMessages,
      )..where((t) => t.sessionId.equals(sessionId))).go();
      await (delete(
        analysisResults,
      )..where((t) => t.sessionId.equals(sessionId))).go();
      await (delete(
        conversationTurns,
      )..where((t) => t.sessionId.equals(sessionId))).go();
      await (delete(
        practiceSessions,
      )..where((t) => t.id.equals(sessionId))).go();
      return session?.audioRef;
    });
  }

  // ---------------------------------------------------------------------------
  // 分析结果
  // ---------------------------------------------------------------------------

  Future<void> insertAnalysisResult(AnalysisResultsCompanion companion) {
    return into(analysisResults).insert(companion);
  }

  Stream<List<AnalysisResultRow>> watchResults(String sessionId) {
    final query = select(analysisResults)
      ..where((t) => t.sessionId.equals(sessionId))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch();
  }

  Future<List<AnalysisResultRow>> getResults(String sessionId) {
    final query = select(analysisResults)
      ..where((t) => t.sessionId.equals(sessionId))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.get();
  }

  Future<AnalysisResultRow?> getResult(String id) {
    return (select(
      analysisResults,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<AnalysisResultRow?> getLatestResult(String sessionId) {
    final query = select(analysisResults)
      ..where((t) => t.sessionId.equals(sessionId) & t.isLatest.equals(1))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
      ..limit(1);
    return query.getSingleOrNull();
  }

  /// 将 [resultId] 设为该会话的最新版本，其余置为历史对比版本。
  Future<void> markResultAsLatest(String sessionId, String resultId) {
    return transaction(() async {
      await (update(analysisResults)
            ..where((t) => t.sessionId.equals(sessionId)))
          .write(const AnalysisResultsCompanion(isLatest: Value(0)));
      await (update(analysisResults)..where((t) => t.id.equals(resultId)))
          .write(const AnalysisResultsCompanion(isLatest: Value(1)));
    });
  }

  // ---------------------------------------------------------------------------
  // 追问对话（报告页 AI 聊天）
  // ---------------------------------------------------------------------------

  Future<void> insertFollowUp(FollowUpMessagesCompanion companion) {
    return into(followUpMessages).insert(companion);
  }

  Stream<List<FollowUpMessageRow>> watchFollowUps(String resultId) {
    final query = select(followUpMessages)
      ..where((t) => t.resultId.equals(resultId))
      ..orderBy([
        (t) => OrderingTerm.asc(t.createdAt),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return query.watch();
  }

  Future<List<FollowUpMessageRow>> getFollowUps(String resultId) {
    final query = select(followUpMessages)
      ..where((t) => t.resultId.equals(resultId))
      ..orderBy([
        (t) => OrderingTerm.asc(t.createdAt),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return query.get();
  }

  // ---------------------------------------------------------------------------
  // 对话轮次（实时语音预留）
  // ---------------------------------------------------------------------------

  Future<void> insertConversationTurn(ConversationTurnsCompanion companion) {
    return into(conversationTurns).insert(companion);
  }

  Stream<List<ConversationTurnRow>> watchTurns(String sessionId) {
    final query = select(conversationTurns)
      ..where((t) => t.sessionId.equals(sessionId))
      ..orderBy([(t) => OrderingTerm.asc(t.turnIndex)]);
    return query.watch();
  }

  // ---------------------------------------------------------------------------
  // 设置
  // ---------------------------------------------------------------------------

  Future<String?> getSetting(String key) async {
    final row = await (select(
      appSettings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.valueJson;
  }

  Stream<String?> watchSetting(String key) {
    return (select(appSettings)..where((t) => t.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.valueJson);
  }

  Future<void> setSetting(String key, String valueJson) {
    return into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion(
        key: Value(key),
        valueJson: Value(valueJson),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> deleteSetting(String key) {
    return (delete(appSettings)..where((t) => t.key.equals(key))).go();
  }

  // ---------------------------------------------------------------------------
  // 音频兜底 Blob 存储
  // ---------------------------------------------------------------------------

  Future<void> putAudioBlob({
    required String key,
    required Uint8List bytes,
    required String mimeType,
  }) {
    return into(audioBlobs).insertOnConflictUpdate(
      AudioBlobsCompanion(
        key: Value(key),
        mimeType: Value(mimeType),
        bytes: Value(bytes),
        sizeBytes: Value(bytes.length),
        createdAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<AudioBlobRow?> getAudioBlob(String key) {
    return (select(
      audioBlobs,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
  }

  Future<void> deleteAudioBlob(String key) {
    return (delete(audioBlobs)..where((t) => t.key.equals(key))).go();
  }

  Future<void> clearAudioBlobs() {
    return delete(audioBlobs).go();
  }

  // ---------------------------------------------------------------------------
  // 数据清理
  // ---------------------------------------------------------------------------

  /// 仅清理音频，保留文字报告。
  Future<void> clearAllAudio() async {
    await clearAudioBlobs();
    await update(practiceSessions)
        .write(const PracticeSessionsCompanion(audioRef: Value('')));
  }

  /// 清空全部本地数据（场景、练习、报告、追问对话、设置与音频兜底）。
  Future<void> clearAllData() {
    return transaction(() async {
      await delete(followUpMessages).go();
      await delete(analysisResults).go();
      await delete(conversationTurns).go();
      await delete(practiceSessions).go();
      await delete(scenarioPromptRevisions).go();
      await delete(scenarios).go();
      await delete(audioBlobs).go();
      await delete(appSettings).go();
    });
  }
}
