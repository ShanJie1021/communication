import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/prompt/prompt_composer.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_background.dart';
import '../../../core/ui/buttons.dart';
import '../../../core/ui/feedback.dart';
import '../../../core/ui/inputs.dart';
import '../../../core/ui/page.dart';
import '../../../core/ui/pills.dart';
import '../../../core/ui/scenario_visuals.dart';
import '../../../core/ui/section_card.dart';
import '../../../core/ui/state_views.dart';
import '../application/scenario_providers.dart';
import '../domain/scenario_models.dart';

const String _kNewScenarioTemplate =
    '''你是一位资深的沟通教练。请针对「{{scenario_name}}」场景下的这段表达进行专业评估。

【考核维度】
{{rubric_list}}

【本次题目】{{question_text}}
【音频时长】{{duration_sec}} 秒
【表达者的补充说明】{{custom_note}}

请先忠实转写音频内容，再严格按考核维度逐项评分，指出最值得改进的问题，并给出可直接照做的改写示范。''';

/// 场景新建 / 编辑页：基本信息、考核维度、示例题目、Prompt 编辑与预览、修订历史。
class ScenarioEditorPage extends ConsumerStatefulWidget {
  const ScenarioEditorPage({super.key, this.scenarioId});

  final String? scenarioId;

  @override
  ConsumerState<ScenarioEditorPage> createState() => _ScenarioEditorPageState();
}

class _ScenarioEditorPageState extends ConsumerState<ScenarioEditorPage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _desc = TextEditingController();
  final TextEditingController _prompt = TextEditingController();
  final TextEditingController _realtime = TextEditingController();
  final List<_RubricDraft> _rubric = [];
  final List<TextEditingController> _samples = [];

  String _iconKey = 'message-circle';
  String _accentColor = '#4F6BFF';

  ScenarioRow? _original;
  bool _loading = true;
  bool _loadFailed = false;
  bool _saving = false;
  bool _showPreview = false;

  bool get _isEditing => widget.scenarioId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _prompt.dispose();
    _realtime.dispose();
    for (final r in _rubric) {
      r.dispose();
    }
    for (final s in _samples) {
      s.dispose();
    }
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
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
          if (mounted) setState(() => _loadFailed = true);
          return;
        }
      }
      if (!mounted) return;
      setState(() {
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
        setState(() {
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
    setState(() {});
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
    setState(() => _saving = true);
    try {
      final repo = ref.read(scenarioRepositoryProvider);
      final original = _original;
      if (original == null) {
        final id = await repo.createCustomScenario(draft);
        if (!mounted) return;
        setState(() => _saving = false);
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
      if (mounted && _saving) setState(() => _saving = false);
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

  @override
  Widget build(BuildContext context) {
    final hasRow = _original != null;
    final revisionsAsync = _isEditing && hasRow
        ? ref.watch(scenarioRevisionsProvider(widget.scenarioId!))
        : null;

    return GlassScaffold(
      background: const AppBackground(),
      appBar: GlassAppBar(
        // 滚动后内容穿过标题栏时，显示库自带的磨砂遮罩与细分隔线，避免正文与标题重叠。
        surfaceStyle: GlassAppBarSurfaceStyle.fullBlur,
        title: Text(_isEditing ? '编辑场景' : '新建场景', style: AppText.navTitle),
        actions: [
          if (!_loading && !_loadFailed)
            GlassIconButton(
              icon: const Icon(LucideIcons.check, size: 20),
              onPressed: _saving ? null : _save,
              surfaceStyle: GlassSurfaceStyle.solid,
              iconColor: AppPalette.brandDeep,
              semanticLabel: '保存场景',
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: _loading
          ? const Center(child: LoadingView(message: '正在加载场景…'))
          : _loadFailed
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ErrorView(
                  message: '场景不存在或已被删除。',
                  onRetry: () => context.pop(),
                  retryLabel: '返回',
                ),
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 900;
                final left = _buildLeftColumn(hasRow);
                final right = _buildRightColumn(revisionsAsync);
                return PageScroll(
                  maxWidth: 1020,
                  bottomPadding: 64,
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 11, child: left),
                            const SizedBox(width: 20),
                            Expanded(flex: 10, child: right),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [left, const SizedBox(height: 16), right],
                        ),
                );
              },
            ),
    );
  }

  Widget _buildLeftColumn(bool hasRow) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_original != null && _original!.isPreset == 1) ...[
          SectionCard(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Row(
              children: [
                const Icon(
                  LucideIcons.lock,
                  size: 16,
                  color: AppPalette.inkSoft,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '预置场景：可自由编辑，随时可恢复官方默认。',
                    style: AppText.caption.copyWith(color: AppPalette.inkSoft),
                  ),
                ),
                LinkButton(
                  label: '恢复默认',
                  icon: LucideIcons.rotateCcw,
                  onTap: _restoreDefault,
                ),
              ],
            ),
          ),
          const AppGap(16),
        ],
        _buildBasicCard(),
        const AppGap(16),
        _buildRubricCard(),
        const AppGap(16),
        _buildSamplesCard(),
        const AppGap(16),
        _buildRealtimeCard(),
      ],
    );
  }

  Widget _buildBasicCard() {
    final accent = scenarioColor(_accentColor);
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '基本信息',
            icon: LucideIcons.panelTop,
            subtitle: '名称、描述与视觉标识',
          ),
          const AppGap(16),
          const FieldLabel(label: '场景名称', hint: '不超过 24 字'),
          AppTextField(
            controller: _name,
            hint: '例如：产品需求评审汇报',
            maxLength: 24,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
          ),
          const AppGap(6),
          const FieldLabel(label: '场景描述', hint: '选填，一句话说明适用情境'),
          AppTextField(
            controller: _desc,
            hint: '例如：在跨部门评审会上清晰陈述方案、依据与风险',
            maxLines: 2,
            maxLength: 80,
          ),
          const AppGap(16),
          const FieldLabel(label: '图标'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < kScenarioIconKeys.length; i++)
                Tooltip(
                  message: kScenarioIconLabels[i],
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () =>
                        setState(() => _iconKey = kScenarioIconKeys[i]),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _iconKey == kScenarioIconKeys[i]
                            ? accent
                            : AppPalette.surfaceWarm,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _iconKey == kScenarioIconKeys[i]
                              ? accent
                              : AppPalette.line,
                          width: 1.2,
                        ),
                      ),
                      child: Icon(
                        scenarioIcon(kScenarioIconKeys[i]),
                        size: 20,
                        color: _iconKey == kScenarioIconKeys[i]
                            ? Colors.white
                            : AppPalette.inkSoft,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const AppGap(16),
          const FieldLabel(label: '主题色'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final hex in kScenarioAccentColors)
                InkWell(
                  borderRadius: BorderRadius.circular(99),
                  onTap: () => setState(() => _accentColor = hex),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: scenarioColor(hex),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _accentColor == hex
                            ? AppPalette.ink
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: _accentColor == hex
                        ? const Icon(
                            LucideIcons.check,
                            size: 16,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRubricCard() {
    final weights = [
      for (final r in _rubric)
        (int.tryParse(r.weight.text.trim()) ?? 1).clamp(1, 100),
    ];
    final percents = _rubric.isEmpty
        ? const <int>[]
        : RubricCodec.normalizedPercents([
            for (var i = 0; i < _rubric.length; i++)
              RubricDimension(name: _rubric[i].name.text, weight: weights[i]),
          ]);

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: '考核维度',
            icon: LucideIcons.target,
            subtitle: '1–8 个维度；权重为 1–100 的相对值，右侧自动换算占比',
            trailing: _rubric.length < 8
                ? LinkButton(
                    label: '添加',
                    icon: LucideIcons.plus,
                    onTap: () => setState(() {
                      _rubric.add(
                        _RubricDraft(name: '', weight: '20', hint: ''),
                      );
                    }),
                  )
                : const TagPill(label: '已达上限 8 个', dense: true),
          ),
          const AppGap(16),
          if (_rubric.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppPalette.surfaceWarm,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                '还没有考核维度，至少添加 1 个维度后才能保存。',
                style: AppText.caption,
              ),
            ),
          for (var i = 0; i < _rubric.length; i++) ...[
            if (i > 0) const AppGap(10),
            _RubricEditor(
              key: ObjectKey(_rubric[i]),
              index: i,
              draft: _rubric[i],
              accent: scenarioColor(_accentColor),
              percent: i < percents.length ? percents[i] : 0,
              canRemove: _rubric.length > 1 || _rubric.length == 1,
              onChanged: () => setState(() {}),
              onRemove: () => setState(() {
                final removed = _rubric.removeAt(i);
                removed.dispose();
              }),
            ),
          ],
          const AppGap(10),
          Text(
            '提示：最终占比 = 当前维度权重 ÷ 全部权重之和。修改权重后，占比会实时更新。',
            style: AppText.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildSamplesCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: '引导题目',
            icon: LucideIcons.listChecks,
            subtitle: '选填，复盘或预训练时可从这些题目中选一个，也可自由表达；单条不超过 120 字',
            trailing: _samples.length < 8
                ? LinkButton(
                    label: '添加',
                    icon: LucideIcons.plus,
                    onTap: () =>
                        setState(() => _samples.add(TextEditingController())),
                  )
                : const TagPill(label: '已达上限', dense: true),
          ),
          const AppGap(16),
          if (_samples.isEmpty)
            const GlassWell(
              padding: EdgeInsets.all(14),
              child: Text(
                '暂无引导题目。复盘或预训练时将以“自由表达”作为本次题目。',
                style: AppText.caption,
              ),
            ),
          for (var i = 0; i < _samples.length; i++) ...[
            if (i > 0) const AppGap(8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppPalette.ink.withValues(alpha: 0.06),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.inkSoft,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppTextField(
                    key: ObjectKey(_samples[i]),
                    controller: _samples[i],
                    hint: '例如：请用 1 分钟说明你的方案',
                    inputFormatters: [LengthLimitingTextInputFormatter(120)],
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: '删除题目',
                  onPressed: () => setState(() {
                    final removed = _samples.removeAt(i);
                    removed.dispose();
                  }),
                  icon: const Icon(
                    LucideIcons.trash2,
                    size: 17,
                    color: AppPalette.inkFaint,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRealtimeCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '实时语音预训练提示词',
            icon: LucideIcons.audioLines,
            subtitle: '预留能力：作为实时预训练引擎的系统提示词，当前版本暂未接入',
          ),
          const AppGap(12),
          AppTextField(
            controller: _realtime,
            hint: '选填。例如：你扮演面试官，围绕候选人的回答连续追问……',
            maxLines: 3,
            maxLength: 500,
          ),
        ],
      ),
    );
  }

  Widget _buildRightColumn(
    AsyncValue<List<PromptRevisionRow>>? revisionsAsync,
  ) {
    final unknown = PromptComposer.unknownPlaceholders(_prompt.text);
    final knownCount = PromptComposer.countKnownPlaceholders(_prompt.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CardHeader(
                title: '分析 Prompt',
                icon: LucideIcons.wandSparkles,
                subtitle: '可编辑层：角色、考核标准与诊断重点',
              ),
              const AppGap(16),
              const FieldLabel(label: '插入占位符', hint: '点击插入到光标处'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final v in kPromptVariables)
                    Tooltip(
                      message: v.description,
                      child: ChoicePill(
                        label: v.token,
                        icon: LucideIcons.plus,
                        selected: false,
                        onTap: () => _insertVariable(v),
                      ),
                    ),
                ],
              ),
              const AppGap(16),
              AppTextField(
                controller: _prompt,
                hint: '在这里编写场景专属的分析 Prompt……',
                maxLines: 14,
                minLines: 12,
                onChanged: (_) => setState(() {}),
              ),
              const AppGap(8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '已使用 $knownCount / ${kPromptVariables.length} 种占位符 · ${_prompt.text.characters.length} 字',
                      style: AppText.caption,
                    ),
                  ),
                  if (unknown.isNotEmpty)
                    TagPill(
                      label: '${unknown.length} 个未知占位符',
                      icon: LucideIcons.circleAlert,
                      color: AppPalette.danger,
                      dense: true,
                    ),
                ],
              ),
              if (unknown.isNotEmpty) ...[
                const AppGap(10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppPalette.danger.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppPalette.danger.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        LucideIcons.triangleAlert,
                        size: 16,
                        color: AppPalette.danger,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '不支持的占位符：${unknown.map((e) => '{{$e}}').join('、')}。它们不会被替换，保存前请修正或删除。',
                          style: AppText.caption.copyWith(
                            color: AppPalette.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const AppGap(10),
              Text(
                '系统会在可编辑层之后自动追加只读的“输出契约锁定层”，无需手动编写 JSON 格式要求。',
                style: AppText.caption,
              ),
            ],
          ),
        ),
        const AppGap(16),
        SectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: () => setState(() => _showPreview = !_showPreview),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppPalette.ink.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          LucideIcons.fileText,
                          size: 18,
                          color: AppPalette.inkSoft,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('最终 Prompt 预览', style: AppText.h2),
                            SizedBox(height: 2),
                            Text(
                              '渲染占位符后的可编辑层 + 客户端锁定层（只读）',
                              style: AppText.caption,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        _showPreview
                            ? LucideIcons.chevronUp
                            : LucideIcons.chevronDown,
                        size: 20,
                        color: AppPalette.inkFaint,
                      ),
                    ],
                  ),
                ),
              ),
              if (_showPreview) ...[
                const Divider(height: 1, color: AppPalette.line),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: GlassWell(
                    padding: const EdgeInsets.all(14),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 380),
                      child: SingleChildScrollView(
                        child: SelectableText(
                          _previewText(),
                          style: AppText.bodySoft.copyWith(
                            fontSize: 12.5,
                            height: 1.65,
                            color: AppPalette.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (revisionsAsync != null) ...[
          const AppGap(16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CardHeader(
                  title: '修订历史',
                  icon: LucideIcons.history,
                  subtitle: '最多保留最近 20 条 Prompt / 考核维度修订，可随时回滚',
                ),
                const AppGap(12),
                revisionsAsync.when(
                  loading: () => const LoadingView(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    message: '加载修订记录…',
                  ),
                  error: (e, _) => Text('修订记录加载失败：$e', style: AppText.caption),
                  data: (revisions) {
                    if (revisions.isEmpty) {
                      return const Text('暂无修订记录。', style: AppText.caption);
                    }
                    final currentVersion = _original?.promptVersion ?? -1;
                    return Column(
                      children: [
                        for (var i = 0; i < revisions.length; i++) ...[
                          if (i > 0)
                            const Divider(height: 1, color: AppPalette.line),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TagPill(
                                  label: 'v${revisions[i].version}',
                                  dense: true,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        revisions[i].changeNote.trim().isEmpty
                                            ? '更新 Prompt / 考核维度'
                                            : revisions[i].changeNote.trim(),
                                        style: AppText.body.copyWith(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          height: 1.4,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${formatDateTime(revisions[i].createdAt)} · ${RubricCodec.decode(revisions[i].rubricJson).length} 个维度 · ${revisions[i].promptTemplate.length} 字',
                                        style: AppText.caption,
                                      ),
                                    ],
                                  ),
                                ),
                                if (revisions[i].version == currentVersion)
                                  const Padding(
                                    padding: EdgeInsets.only(left: 6, top: 4),
                                    child: TagPill(label: '当前', dense: true),
                                  )
                                else
                                  LinkButton(
                                    label: '回滚',
                                    icon: LucideIcons.undo2,
                                    fontSize: 12.5,
                                    onTap: () => _rollback(revisions[i]),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
        const AppGap(20),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: '取消',
                expand: true,
                enabled: !_saving,
                onTap: () => context.pop(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: PrimaryButton(
                label: _isEditing ? '保存修改' : '创建场景',
                icon: LucideIcons.save,
                loading: _saving,
                onTap: _save,
              ),
            ),
          ],
        ),
        const AppGap(8),
        const Text(
          '保存后即可用该场景开始复盘或预训练。',
          style: AppText.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _RubricDraft {
  _RubricDraft({String name = '', String weight = '20', String hint = ''})
    : name = TextEditingController(text: name),
      weight = TextEditingController(text: weight),
      hint = TextEditingController(text: hint);

  final TextEditingController name;
  final TextEditingController weight;
  final TextEditingController hint;

  void dispose() {
    name.dispose();
    weight.dispose();
    hint.dispose();
  }
}

class _RubricEditor extends StatelessWidget {
  const _RubricEditor({
    super.key,
    required this.index,
    required this.draft,
    required this.accent,
    required this.percent,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
  });

  final int index;
  final _RubricDraft draft;
  final Color accent;
  final int percent;
  final bool canRemove;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return GlassWell(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 12),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppPalette.ink.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.inkSoft,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppTextField(
                  controller: draft.name,
                  hint: '维度名称，如：逻辑结构',
                  onChanged: (_) => onChanged(),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 62,
                child: AppTextField(
                  controller: draft.weight,
                  hint: '权重',
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                  onChanged: (_) => onChanged(),
                ),
              ),
              IconButton(
                tooltip: '删除维度',
                onPressed: canRemove ? onRemove : null,
                icon: const Icon(
                  LucideIcons.trash2,
                  size: 17,
                  color: AppPalette.inkFaint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: AppTextField(
                  controller: draft.hint,
                  hint: '评分说明（选填），会注入到 {{rubric_list}}',
                  textInputAction: TextInputAction.done,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: TagPill(
                  label: '占比 $percent%',
                  color: accent,
                  dense: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
