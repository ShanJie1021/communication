part of '../scenario_editor_page.dart';

// 场景编辑页的数据加载、草稿读写、保存、恢复默认与修订回滚。

extension _ScenarioEditorLogic on _ScenarioEditorPageState {
  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      _setState(() {
        _loading = true;
        _loadFailed = false;
      });
    }
    try {
      ScenarioRow? row;
      if (_isEditing) {
        row = await ref
            .read(scenarioRepositoryProvider)
            .getScenario(widget.scenarioId!);
        if (row == null) {
          if (mounted) _setState(() => _loadFailed = true);
          return;
        }
      }
      if (!mounted) return;
      _setState(() {
        _original = row;
        _applyDraft(
          row == null
              ? _newDraft()
              : ref.read(scenarioRepositoryProvider).draftFromRow(row),
        );
        _loading = false;
        _loadFailed = false;
      });
    } catch (_) {
      if (mounted) {
        _setState(() {
          _loading = false;
          _loadFailed = true;
        });
      }
    }
  }

  ScenarioDraft _newDraft() {
    return const ScenarioDraft(
      name: '',
      description: '',
      iconKey: 'message-circle',
      accentColor: '#4F6BFF',
      rubric: [
        RubricDimension(name: '表达清晰度', weight: 35, hint: '用词准确、句式简洁，听众一次就能听懂'),
        RubricDimension(name: '逻辑结构', weight: 35, hint: '观点明确，层次分明，前后衔接自然'),
        RubricDimension(name: '感染力与共情', weight: 30, hint: '语气真诚，能照顾听众感受并引发共鸣'),
      ],
      promptTemplate: _kNewScenarioTemplate,
      samplePrompts: ['请做一段 1 分钟的自我介绍', '请说明你最近负责的一件事及结果'],
      realtimeSystemPrompt: '',
    );
  }

  void _applyDraft(ScenarioDraft draft) {
    _name.text = draft.name;
    _desc.text = draft.description;
    _iconKey = draft.iconKey.isEmpty ? 'message-circle' : draft.iconKey;
    _accentColor = draft.accentColor.isEmpty ? '#4F6BFF' : draft.accentColor;
    _prompt.text = draft.promptTemplate;
    _realtime.text = draft.realtimeSystemPrompt;
    for (final r in _rubric) {
      r.dispose();
    }
    _rubric
      ..clear()
      ..addAll(
        draft.rubric.map(
          (d) =>
              _RubricDraft(name: d.name, weight: '${d.weight}', hint: d.hint),
        ),
      );
    _clearSamples();
    for (final s in draft.samplePrompts) {
      _samples.add(TextEditingController(text: s));
    }
  }

  void _clearSamples() {
    for (final s in _samples) {
      s.dispose();
    }
    _samples.clear();
  }

  List<RubricDimension> _currentRubric({bool clampWeight = true}) {
    return [
      for (final r in _rubric)
        RubricDimension(
          name: r.name.text.trim(),
          weight: clampWeight
              ? ((int.tryParse(r.weight.text.trim()) ?? 20).clamp(1, 100))
              : (int.tryParse(r.weight.text.trim()) ?? 0),
          hint: r.hint.text.trim(),
        ),
    ];
  }

  ScenarioDraft _buildDraft() {
    return ScenarioDraft(
      name: _name.text.trim(),
      description: _desc.text.trim(),
      iconKey: _iconKey,
      accentColor: _accentColor,
      rubric: _currentRubric(clampWeight: false),
      promptTemplate: _prompt.text.trim(),
      samplePrompts: [for (final c in _samples) c.text.trim()]
          .where((e) => e.isNotEmpty)
          .toList(),
      realtimeSystemPrompt: _realtime.text.trim(),
    );
  }

  void _insertVariable(PromptVariable variable) {
    final text = _prompt.text;
    final selection = _prompt.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    final next = text.replaceRange(start, end, variable.token);
    _prompt.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start + variable.token.length),
    );
    _setState(() {});
  }

  String _previewText() {
    final rubric = _currentRubric().where((d) => d.name.isNotEmpty).toList();
    final firstSample = _samples
        .map((c) => c.text.trim())
        .firstWhere((t) => t.isNotEmpty, orElse: () => '');
    final context = PromptContext(
      scenarioName: _name.text,
      rubricList: RubricCodec.renderList(rubric),
      questionText: firstSample,
      durationSec: 60,
      customNote: '（示例备注）',
    );
    return PromptComposer.preview(_prompt.text, context);
  }

  Future<bool> _askPracticeNow() async {
    final result = await GlassDialog.show<bool>(
      context: context,
      title: '场景已创建',
      message: '要现在就用这个场景开始第一次复盘或预训练吗？',
      barrierDismissible: true,
      actions: [
        GlassDialogAction(
          label: '稍后再说',
          isCancel: true,
          onPressed: () =>
              Navigator.of(context, rootNavigator: true).pop(false),
        ),
        GlassDialogAction(
          label: '开始复盘 / 预训练',
          isPrimary: true,
          tintColor: AppPalette.brand,
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
        ),
      ],
    );
    return result ?? false;
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final draft = _buildDraft();
    final error = draft.validate();
    if (error != null) {
      showAppToast(context, error, error: true);
      return;
    }
    final unknown = PromptComposer.unknownPlaceholders(draft.promptTemplate);
    if (unknown.isNotEmpty) {
      showAppToast(
        context,
        'Prompt 中存在未知占位符：${unknown.map((e) => '{{$e}}').join('、')}，请修正或删除后再保存。',
        error: true,
      );
      return;
    }
    _setState(() => _saving = true);
    try {
      final repo = ref.read(scenarioRepositoryProvider);
      final original = _original;
      if (original == null) {
        final id = await repo.createCustomScenario(draft);
        if (!mounted) return;
        _setState(() => _saving = false);
        final practiceNow = await _askPracticeNow();
        if (!mounted) return;
        if (practiceNow) {
          context.pushReplacement('/scenarios/$id/practice');
        } else {
          showAppToast(context, '场景已创建');
          context.pop();
        }
      } else {
        final nextVersion = original.promptVersion + 1;
        final changed = await repo.saveScenario(
          original: original,
          draft: draft,
          changeNote: '在编辑页更新 Prompt / 考核维度',
        );
        if (!mounted) return;
        showAppToast(
          context,
          changed ? '已保存，Prompt 版本升级为 v$nextVersion' : '已保存场景信息',
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) showAppToast(context, '保存失败：$e', error: true);
    } finally {
      if (mounted && _saving) _setState(() => _saving = false);
    }
  }

  Future<void> _restoreDefault() async {
    final row = _original;
    if (row == null) return;
    final ok = await showConfirmDialog(
      context,
      title: '恢复官方默认？',
      message: '将把 Prompt 与考核维度恢复为官方默认内容，并生成一个新版本；历史修订仍可回滚。名称、描述等基本信息不受影响。',
      confirmLabel: '恢复默认',
    );
    if (!ok || !mounted) return;
    try {
      final changed = await ref
          .read(scenarioRepositoryProvider)
          .restoreOfficialDefault(row);
      if (!mounted) return;
      await _load(silent: true);
      if (mounted) {
        showAppToast(
          context,
          changed ? '已恢复官方默认 Prompt 与考核维度' : '没有可恢复的官方默认内容',
          info: !changed,
        );
      }
    } catch (e) {
      if (mounted) showAppToast(context, '恢复失败：$e', error: true);
    }
  }

  Future<void> _rollback(PromptRevisionRow revision) async {
    final row = _original;
    if (row == null) return;
    final ok = await showConfirmDialog(
      context,
      title: '回滚至 v${revision.version}？',
      message: '当前 Prompt 与考核维度会被该版本的内容替换，并生成一个新版本；若内容与当前完全一致则不会生成新版本。已有的版本记录都会保留，可再次回滚。',
      confirmLabel: '回滚',
    );
    if (!ok || !mounted) return;
    try {
      final changed = await ref
          .read(scenarioRepositoryProvider)
          .rollbackToRevision(row, revision);
      if (!mounted) return;
      await _load(silent: true);
      if (mounted) {
        showAppToast(
          context,
          changed
              ? '已回滚至 v${revision.version}，并生成新版本'
              : '当前内容与 v${revision.version} 一致，无需回滚',
          info: !changed,
        );
      }
    } catch (e) {
      if (mounted) showAppToast(context, '回滚失败：$e', error: true);
    }
  }
}
