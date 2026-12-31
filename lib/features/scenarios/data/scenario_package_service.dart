import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/prompt/prompt_composer.dart';
import '../domain/scenario_models.dart';
import 'scenario_repository.dart';
import '../application/scenario_providers.dart';

/// 场景包导入 / 导出（JSON），用于备份与分享自定义场景。
class ScenarioPackException implements Exception {
  const ScenarioPackException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ScenarioPackImportResult {
  const ScenarioPackImportResult({
    required this.created,
    required this.updated,
    required this.warnings,
  });

  final int created;
  final int updated;
  final List<String> warnings;

  String get summary {
    final parts = <String>[];
    if (created > 0) parts.add('新增 $created 个');
    if (updated > 0) parts.add('更新 $updated 个');
    return parts.isEmpty ? '没有导入任何场景' : '导入完成：${parts.join('，')}';
  }
}

class ScenarioPackageService {
  ScenarioPackageService(this._repo, this._db);

  final ScenarioRepository _repo;
  final AppDatabase _db;

  static const String format = 'communication-scenario-pack';
  static const int formatVersion = 1;
  static const String mimeType = 'application/json';

  /// 把场景列表导出为带格式版本号的 JSON 文本。
  String exportPack(List<ScenarioRow> rows, {DateTime? now}) {
    final payload = <String, dynamic>{
      'format': format,
      'formatVersion': formatVersion,
      'exportedAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
      'scenarios': rows
          .map(
            (r) => <String, dynamic>{
              'code': r.code,
              'name': r.name,
              'description': r.description,
              'iconKey': r.iconKey,
              'accentColor': r.accentColor,
              'rubric': RubricCodec.decode(r.rubricJson).map((e) => e.toJson()).toList(),
              'promptTemplate': r.promptTemplate,
              'samplePrompts': decodeStringList(r.samplePromptsJson),
              'realtimeSystemPrompt': r.realtimeSystemPrompt,
            },
          )
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// 导入场景包：
  /// - 与已有自定义场景 code 相同 → 更新该场景（生成新修订版本）；
  /// - 与预置场景 code 相同 → 作为自定义副本导入，绝不覆盖预置内容；
  /// - 其余 → 新建自定义场景。
  Future<ScenarioPackImportResult> importPack(String jsonText) async {
    Object? decoded;
    try {
      decoded = jsonDecode(jsonText);
    } catch (_) {
      throw const ScenarioPackException('文件不是合法的 JSON，请确认选择了正确的场景包文件。');
    }
    if (decoded is! Map) {
      throw const ScenarioPackException('场景包格式不正确：根节点应为 JSON 对象。');
    }
    final map = Map<String, dynamic>.from(decoded);
    final fmt = map['format'];
    if (fmt != null && fmt != format) {
      throw const ScenarioPackException('这不是本应用导出的场景包（format 字段不匹配）。');
    }
    final version = map['formatVersion'];
    if (version is num && version > formatVersion) {
      throw ScenarioPackException('场景包版本（v$version）高于当前应用支持的版本（v$formatVersion），请升级应用后再导入。');
    }
    final rawList = map['scenarios'];
    if (rawList is! List || rawList.isEmpty) {
      throw const ScenarioPackException('场景包中没有可导入的场景。');
    }

    var created = 0;
    var updated = 0;
    final warnings = <String>[];

    for (var i = 0; i < rawList.length; i++) {
      final label = '第 ${i + 1} 个场景';
      final item = rawList[i];
      if (item is! Map) {
        warnings.add('$label 格式不正确，已跳过');
        continue;
      }
      final itemMap = Map<String, dynamic>.from(item);
      try {
        final draft = _draftFromJson(itemMap);
        final code = (itemMap['code'] ?? '').toString().trim();
        final existing = code.isEmpty ? null : await _db.getScenarioByCode(code);
        if (existing != null && existing.isPreset == 0) {
          await _repo.saveScenario(
            original: existing,
            draft: draft,
            changeNote: '从场景包导入更新',
          );
          updated++;
        } else if (existing != null && existing.isPreset == 1) {
          final copy = draft.copyWith(name: _withSuffix(draft.name, '（导入）'));
          await _repo.createCustomScenario(copy);
          created++;
          warnings.add('「${existing.name}」是预置场景，已作为自定义副本导入，未覆盖预置内容');
        } else {
          await _repo.createCustomScenario(draft, code: code.isEmpty ? null : code);
          created++;
        }
      } on ScenarioPackException catch (e) {
        warnings.add('$label 已跳过：${e.message}');
      }
    }

    if (created == 0 && updated == 0) {
      throw ScenarioPackException(
        warnings.isEmpty ? '没有可导入的场景。' : '导入失败：${warnings.join('；')}',
      );
    }
    return ScenarioPackImportResult(created: created, updated: updated, warnings: warnings);
  }

  ScenarioDraft _draftFromJson(Map<String, dynamic> json) {
    final rawRubric = json['rubric'];
    final rubric = <RubricDimension>[];
    if (rawRubric is List) {
      for (final dim in rawRubric) {
        if (dim is Map) {
          final parsed = RubricDimension.fromJson(Map<String, dynamic>.from(dim));
          if (parsed.name.isNotEmpty) rubric.add(parsed);
        }
      }
    }
    final rawSamples = json['samplePrompts'];
    final samples = <String>[];
    if (rawSamples is List) {
      for (final s in rawSamples) {
        final text = (s ?? '').toString().trim();
        if (text.isNotEmpty) samples.add(text);
      }
    }
    final name = (json['name'] ?? '').toString().trim();
    final iconKey = (json['iconKey'] ?? '').toString();
    final accent = (json['accentColor'] ?? '').toString();
    final draft = ScenarioDraft(
      name: name,
      description: (json['description'] ?? '').toString().trim(),
      iconKey: kScenarioIconKeys.contains(iconKey) ? iconKey : kScenarioIconKeys.last,
      accentColor: kScenarioAccentColors.contains(accent.toUpperCase()) ? accent.toUpperCase() : kScenarioAccentColors.first,
      rubric: rubric,
      promptTemplate: (json['promptTemplate'] ?? json['prompt'] ?? '').toString(),
      samplePrompts: samples.take(12).toList(),
      realtimeSystemPrompt: (json['realtimeSystemPrompt'] ?? '').toString().trim(),
    );
    final error = draft.validate();
    if (error != null) throw ScenarioPackException(error);
    final unknown = PromptComposer.unknownPlaceholders(draft.promptTemplate);
    if (unknown.isNotEmpty) {
      throw ScenarioPackException('Prompt 中存在未知占位符：${unknown.map((e) => '{{$e}}').join('、')}');
    }
    return draft;
  }

  String _withSuffix(String name, String suffix) {
    final max = 24 - suffix.length;
    final base = name.length > max ? name.substring(0, max) : name;
    return '$base$suffix';
  }
}

final scenarioPackageServiceProvider = Provider<ScenarioPackageService>((ref) {
  return ScenarioPackageService(
    ref.watch(scenarioRepositoryProvider),
    ref.watch(databaseProvider),
  );
});
