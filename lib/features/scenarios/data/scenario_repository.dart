import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../domain/scenario_models.dart';
import 'preset_scenarios.dart';

/// 场景与 Prompt 修订版本的数据访问层。
class ScenarioRepository {
  ScenarioRepository(this._db);

  final AppDatabase _db;
  static const Uuid _uuid = Uuid();

  static int _now() => DateTime.now().millisecondsSinceEpoch;

  /// 首次启动写入 5 个预置场景；之后仅同步官方默认模板，绝不覆盖用户编辑。
  Future<void> ensureSeeded() async {
    for (var i = 0; i < kPresetScenarios.length; i++) {
      final preset = kPresetScenarios[i];
      final existing = await _db.getScenarioByCode(preset.code);
      if (existing == null) {
        final now = _now();
        final id = _uuid.v4();
        await _db.transaction(() async {
          await _db.insertScenario(
            ScenariosCompanion.insert(
              id: id,
              code: preset.code,
              name: preset.name,
              promptTemplate: preset.promptTemplate,
              createdAt: now,
              updatedAt: now,
              description: Value(preset.description),
              iconKey: Value(preset.iconKey),
              accentColor: Value(preset.accentColor),
              rubricJson: Value(RubricCodec.encode(preset.rubric)),
              defaultPromptTemplate: Value(preset.promptTemplate),
              realtimeSystemPrompt: Value(preset.realtimeSystemPrompt),
              promptVersion: const Value(1),
              samplePromptsJson: Value(encodeStringList(preset.samplePrompts)),
              isPreset: const Value(1),
              isArchived: const Value(0),
              sortOrder: Value(i),
            ),
          );
          await _db.insertRevision(
            ScenarioPromptRevisionsCompanion.insert(
              id: _uuid.v4(),
              scenarioId: id,
              version: 1,
              promptTemplate: preset.promptTemplate,
              createdAt: now,
              rubricJson: RubricCodec.encode(preset.rubric),
              changeNote: const Value('官方初始版本'),
            ),
          );
        });
      } else if (existing.isPreset == 1) {
        // 官方模板升级：仅更新 default_prompt_template / realtime_system_prompt，
        // 不动用户当前生效的 prompt_template 与 rubric。
        final patch = <String, Object?>{};
        if (existing.defaultPromptTemplate != preset.promptTemplate) {
          patch['defaultPromptTemplate'] = preset.promptTemplate;
        }
        if (existing.realtimeSystemPrompt.trim().isEmpty && preset.realtimeSystemPrompt.isNotEmpty) {
          patch['realtimeSystemPrompt'] = preset.realtimeSystemPrompt;
        }
        if (patch.isNotEmpty) {
          await _db.updateScenario(
            existing.id,
            ScenariosCompanion(
              defaultPromptTemplate: patch.containsKey('defaultPromptTemplate')
                  ? Value(preset.promptTemplate)
                  : const Value.absent(),
              realtimeSystemPrompt: patch.containsKey('realtimeSystemPrompt')
                  ? Value(preset.realtimeSystemPrompt)
                  : const Value.absent(),
            ),
          );
        }
      }
    }
  }

  ScenarioDraft draftFromRow(ScenarioRow row) {
    return ScenarioDraft(
      name: row.name,
      description: row.description,
      iconKey: row.iconKey,
      accentColor: row.accentColor,
      rubric: RubricCodec.decode(row.rubricJson),
      promptTemplate: row.promptTemplate,
      samplePrompts: decodeStringList(row.samplePromptsJson),
      realtimeSystemPrompt: row.realtimeSystemPrompt,
    );
  }

  PresetScenario? presetFor(ScenarioRow row) {
    if (row.isPreset != 1) return null;
    for (final preset in kPresetScenarios) {
      if (preset.code == row.code) return preset;
    }
    return null;
  }

  Future<int> _nextSortOrder() async {
    final all = await _db.getAllScenarios();
    var max = -1;
    for (final row in all) {
      if (row.sortOrder > max) max = row.sortOrder;
    }
    return max + 1;
  }

  static String _customCode() {
    final now = DateTime.now();
    final stamp = '${now.millisecondsSinceEpoch.toRadixString(36)}${now.microsecondsSinceEpoch.toRadixString(36).padLeft(4, '0').substring(0, 4)}';
    return 'custom_$stamp';
  }

  /// 新建自定义场景（版本 v1，写入初版修订记录）。
  ///
  /// [code] 仅在导入场景包时传入：若该 code 尚未被占用则沿用，便于后续重复导入时更新。
  Future<String> createCustomScenario(ScenarioDraft draft, {String? code}) async {
    final now = _now();
    final id = _uuid.v4();
    String resolvedCode = _customCode();
    final wanted = code?.trim() ?? '';
    if (wanted.isNotEmpty && await _db.getScenarioByCode(wanted) == null) {
      resolvedCode = wanted;
    }
    final rubricJson = RubricCodec.encode(draft.rubric);
    final sortOrder = await _nextSortOrder();
    await _db.transaction(() async {
      await _db.insertScenario(
        ScenariosCompanion.insert(
          id: id,
          code: resolvedCode,
          name: draft.name.trim(),
          promptTemplate: draft.promptTemplate.trim(),
          createdAt: now,
          updatedAt: now,
          description: Value(draft.description.trim()),
          iconKey: Value(draft.iconKey),
          accentColor: Value(draft.accentColor),
          rubricJson: Value(rubricJson),
          defaultPromptTemplate: const Value(''),
          realtimeSystemPrompt: Value(draft.realtimeSystemPrompt.trim()),
          promptVersion: const Value(1),
          samplePromptsJson: Value(encodeStringList(draft.samplePrompts)),
          isPreset: const Value(0),
          isArchived: const Value(0),
          sortOrder: Value(sortOrder),
        ),
      );
      await _db.insertRevision(
        ScenarioPromptRevisionsCompanion.insert(
          id: _uuid.v4(),
          scenarioId: id,
          version: 1,
          promptTemplate: draft.promptTemplate.trim(),
          createdAt: now,
          rubricJson: rubricJson,
          changeNote: const Value('创建场景'),
        ),
      );
    });
    return id;
  }

  /// 复制为新场景（始终生成一个自定义场景，原场景保持不变）。
  Future<String> duplicateScenario(ScenarioRow source) async {
    final now = _now();
    final id = _uuid.v4();
    final code = _customCode();
    final sortOrder = await _nextSortOrder();
    var name = '${source.name} 副本';
    if (name.length > 24) name = '${source.name.substring(0, 20)}… 副本';
    final draft = draftFromRow(source);
    final rubricJson = RubricCodec.encode(draft.rubric);
    await _db.transaction(() async {
      await _db.insertScenario(
        ScenariosCompanion.insert(
          id: id,
          code: code,
          name: name,
          promptTemplate: draft.promptTemplate,
          createdAt: now,
          updatedAt: now,
          description: Value(draft.description),
          iconKey: Value(draft.iconKey),
          accentColor: Value(draft.accentColor),
          rubricJson: Value(rubricJson),
          defaultPromptTemplate: const Value(''),
          realtimeSystemPrompt: Value(draft.realtimeSystemPrompt),
          promptVersion: const Value(1),
          samplePromptsJson: Value(encodeStringList(draft.samplePrompts)),
          isPreset: const Value(0),
          isArchived: const Value(0),
          sortOrder: Value(sortOrder),
        ),
      );
      await _db.insertRevision(
        ScenarioPromptRevisionsCompanion.insert(
          id: _uuid.v4(),
          scenarioId: id,
          version: 1,
          promptTemplate: draft.promptTemplate,
          createdAt: now,
          rubricJson: rubricJson,
          changeNote: Value('复制自「${source.name}」'),
        ),
      );
    });
    return id;
  }

  /// 保存场景编辑。仅当 Prompt 或考核维度变化时自增版本号并写入修订记录。
  Future<bool> saveScenario({
    required ScenarioRow original,
    required ScenarioDraft draft,
    String changeNote = '',
  }) async {
    final now = _now();
    final newPrompt = draft.promptTemplate.trim();
    final newRubric = RubricCodec.encode(draft.rubric);
    final promptChanged = newPrompt != original.promptTemplate || newRubric != original.rubricJson;
    final newVersion = promptChanged ? original.promptVersion + 1 : original.promptVersion;
    await _db.transaction(() async {
      await _db.updateScenario(
        original.id,
        ScenariosCompanion(
          name: Value(draft.name.trim()),
          description: Value(draft.description.trim()),
          iconKey: Value(draft.iconKey),
          accentColor: Value(draft.accentColor),
          rubricJson: Value(newRubric),
          promptTemplate: Value(newPrompt),
          samplePromptsJson: Value(encodeStringList(draft.samplePrompts)),
          realtimeSystemPrompt: Value(draft.realtimeSystemPrompt.trim()),
          promptVersion: Value(newVersion),
          updatedAt: Value(now),
        ),
      );
      if (promptChanged) {
        await _db.insertRevision(
          ScenarioPromptRevisionsCompanion.insert(
            id: _uuid.v4(),
            scenarioId: original.id,
            version: newVersion,
            promptTemplate: newPrompt,
            createdAt: now,
            rubricJson: newRubric,
            changeNote: Value(changeNote.trim().isEmpty ? '编辑 Prompt / 考核维度' : changeNote.trim()),
          ),
        );
        await _db.pruneRevisions(original.id, keep: 20);
      }
    });
    return promptChanged;
  }

  /// 软归档：不删除场景，保护其关联的历史练习记录。
  Future<void> archiveScenario(String id) async {
    await _db.updateScenario(
      id,
      ScenariosCompanion(isArchived: const Value(1), updatedAt: Value(_now())),
    );
  }

  Future<void> restoreScenario(String id) async {
    await _db.updateScenario(
      id,
      ScenariosCompanion(isArchived: const Value(0), updatedAt: Value(_now())),
    );
  }

  /// 恢复官方默认 Prompt / 考核维度。仅预置场景可用；返回是否执行成功。
  Future<bool> restoreOfficialDefault(ScenarioRow row) async {
    final preset = presetFor(row);
    final defaultPrompt = row.defaultPromptTemplate.trim().isNotEmpty
        ? row.defaultPromptTemplate
        : preset?.promptTemplate ?? '';
    if (defaultPrompt.trim().isEmpty) return false;
    final draft = draftFromRow(row).copyWith(
      promptTemplate: defaultPrompt,
      rubric: preset?.rubric ?? draftFromRow(row).rubric,
    );
    await saveScenario(original: row, draft: draft, changeNote: '恢复官方默认 Prompt');
    return true;
  }

  /// 回滚到某个历史修订版本（作为新版本写入，不删除后续版本）。
  ///
  /// 返回是否真正生成了新版本；当目标版本的内容与当前完全一致时不会写入新版本，返回 false。
  Future<bool> rollbackToRevision(ScenarioRow row, PromptRevisionRow revision) async {
    final draft = draftFromRow(row).copyWith(
      promptTemplate: revision.promptTemplate,
      rubric: RubricCodec.decode(revision.rubricJson),
    );
    return saveScenario(
      original: row,
      draft: draft,
      changeNote: '回滚至 v${revision.version}',
    );
  }

  Future<ScenarioRow?> getScenario(String id) => _db.getScenario(id);
}
