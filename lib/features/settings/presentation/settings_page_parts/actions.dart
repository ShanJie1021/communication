part of '../settings_page.dart';

// 场景包导入导出与本地数据清理动作。

extension _SettingsMaintenanceActions on _SettingsPageState {
  Future<void> _exportPack() async {
    if (_busy != null) return;
    _setState(() => _busy = 'export');
    try {
      final rows = await ref.read(databaseProvider).getAllScenarios();
      final json = ref.read(scenarioPackageServiceProvider).exportPack(rows);
      final fileName =
          'communication-scenarios-${DateFormat('yyyyMMdd-HHmm').format(DateTime.now())}.json';
      final uri = await FilePicker.saveFile(
        dialogTitle: '导出场景包',
        fileName: fileName,
        bytes: Uint8List.fromList(utf8.encode(json)),
        mimeType: ScenarioPackageService.mimeType,
      );
      if (!mounted) return;
      if (uri != null) {
        showAppToast(context, '已导出 ${rows.length} 个场景');
      }
    } catch (e) {
      if (mounted) showAppToast(context, '导出失败：$e', error: true);
    } finally {
      if (mounted) _setState(() => _busy = null);
    }
  }

  Future<void> _importPack() async {
    if (_busy != null) return;
    _setState(() => _busy = 'import');
    try {
      final file = await FilePicker.pickFile(
        dialogTitle: '选择场景包（JSON）',
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.length > _SettingsPageState._maxPackBytes) {
        if (mounted) {
          await showMessageDialog(
            context,
            title: '导入失败',
            message: '场景包文件过大（超过 5 MB），请确认选择了正确的 JSON 文件。',
          );
        }
        return;
      }
      String text;
      try {
        text = utf8.decode(bytes);
      } on FormatException {
        if (mounted) {
          await showMessageDialog(
            context,
            title: '导入失败',
            message: '文件不是有效的 UTF-8 文本，无法作为场景包导入。',
          );
        }
        return;
      }
      final result = await ref
          .read(scenarioPackageServiceProvider)
          .importPack(text);
      if (!mounted) return;
      final lines = <String>[result.summary];
      if (result.warnings.isNotEmpty) {
        lines.add('');
        lines.add('提示：');
        lines.addAll(result.warnings.map((w) => '· $w'));
      }
      await showMessageDialog(
        context,
        title: '导入完成',
        message: lines.join('\n'),
      );
    } on ScenarioPackException catch (e) {
      if (mounted) {
        await showMessageDialog(context, title: '导入失败', message: e.message);
      }
    } catch (e) {
      if (mounted) showAppToast(context, '导入失败：$e', error: true);
    } finally {
      if (mounted) _setState(() => _busy = null);
    }
  }

  Future<void> _clearAudio() async {
    if (_busy != null) return;
    final ok = await showConfirmDialog(
      context,
      title: '仅清理音频？',
      message: '将删除全部记录的原始录音与上传文件，文字报告、转写稿与历史记录会保留，且无法恢复音频。',
      confirmLabel: '清理音频',
      destructive: true,
    );
    if (!ok || !mounted) return;
    _setState(() => _busy = 'audio');
    try {
      final count = await ref.read(maintenanceServiceProvider).clearAudioOnly();
      ref.invalidate(sessionAudioProvider);
      if (mounted) {
        showAppToast(
          context,
          count == 0 ? '没有可清理的音频' : '已清理 $count 段音频，文字报告仍保留',
        );
      }
    } catch (e) {
      if (mounted) showAppToast(context, '清理音频失败：$e', error: true);
    } finally {
      if (mounted) _setState(() => _busy = null);
    }
  }

  Future<void> _clearAll() async {
    if (_busy != null) return;
    final ok = await showConfirmDialog(
      context,
      title: '清空全部本地数据？',
      message: '将删除所有场景、复盘与预训练记录、分析报告、音频与 AI 配置，并恢复为 5 个官方预置场景。此操作无法撤销。',
      confirmLabel: '清空全部数据',
      destructive: true,
    );
    if (!ok || !mounted) return;
    _setState(() => _busy = 'all');
    try {
      await ref.read(maintenanceServiceProvider).clearAllData();
      ref.invalidate(sessionAudioProvider);
      final config = await ref.read(settingsRepositoryProvider).loadAiConfig();
      if (!mounted) return;
      _setState(() {
        _loadedConfig = config;
        _applyConfig(config);
        _dirty = false;
      });
      showAppToast(context, '已清空全部数据，并恢复预置场景与默认配置');
    } catch (e) {
      if (mounted) showAppToast(context, '清空数据失败：$e', error: true);
    } finally {
      if (mounted) _setState(() => _busy = null);
    }
  }
}
