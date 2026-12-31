import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/home_shell.dart';
import '../../../core/database/app_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_background.dart';
import '../../../core/ui/app_tab_bar.dart';
import '../../../core/ui/buttons.dart';
import '../../../core/ui/feedback.dart';
import '../../../core/ui/page.dart';
import '../../../core/ui/pills.dart';
import '../../../core/ui/scenario_visuals.dart';
import '../../../core/ui/section_card.dart';
import '../../../core/ui/state_views.dart';
import '../../practice/application/practice_providers.dart';
import '../application/scenario_providers.dart';
import '../domain/scenario_models.dart';

/// 场景首页：复盘与预训练的入口。展示预置与自定义场景，支持新建、编辑、复制、归档、恢复默认。
class ScenariosPage extends ConsumerStatefulWidget {
  const ScenariosPage({super.key});

  @override
  ConsumerState<ScenariosPage> createState() => _ScenariosPageState();
}

class _ScenariosPageState extends ConsumerState<ScenariosPage> {
  bool _showArchived = false;
  String? _busyId;

  Future<void> _runAction(String id, Future<void> Function() action) async {
    if (_busyId != null) return;
    setState(() => _busyId = id);
    try {
      await action();
    } catch (e) {
      if (mounted) showAppToast(context, '操作失败：$e', error: true);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _duplicate(ScenarioRow row) async {
    await _runAction(row.id, () async {
      await ref.read(scenarioRepositoryProvider).duplicateScenario(row);
      if (mounted) showAppToast(context, '已复制为「${row.name} 副本」');
    });
  }

  Future<void> _archive(ScenarioRow row) async {
    final ok = await showConfirmDialog(
      context,
      title: '归档「${row.name}」？',
      message: '归档后场景不再出现在首页，但它名下的复盘与预训练记录会完整保留，可随时在“已归档”中恢复。',
      confirmLabel: '归档',
    );
    if (!ok || !mounted) return;
    await _runAction(row.id, () async {
      await ref.read(scenarioRepositoryProvider).archiveScenario(row.id);
      if (mounted) showAppToast(context, '已归档，可在页面底部“已归档”中恢复');
    });
  }

  Future<void> _restoreDefault(ScenarioRow row) async {
    final ok = await showConfirmDialog(
      context,
      title: '恢复官方默认？',
      message:
          '将把该预置场景的 Prompt 与考核维度恢复为官方默认内容，并生成一个新版本（历史修订仍可回滚）。名称、描述、图标等不受影响。',
      confirmLabel: '恢复默认',
    );
    if (!ok || !mounted) return;
    await _runAction(row.id, () async {
      final changed = await ref
          .read(scenarioRepositoryProvider)
          .restoreOfficialDefault(row);
      if (mounted) {
        showAppToast(
          context,
          changed ? '已恢复官方默认 Prompt 与考核维度' : '没有可恢复的官方默认内容',
          info: !changed,
        );
      }
    });
  }

  Future<void> _restore(ScenarioRow row) async {
    await _runAction(row.id, () async {
      await ref.read(scenarioRepositoryProvider).restoreScenario(row.id);
      if (mounted) showAppToast(context, '已恢复「${row.name}」');
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeAsync = ref.watch(activeScenariosProvider);
    final archivedAsync = ref.watch(archivedScenariosProvider);
    final sessionsAsync = ref.watch(sessionsProvider);
    final onSelectTab = TabSwitchScope.maybeOf(context)?.onSelect ?? (int _) {};

    final active = activeAsync.value ?? const <ScenarioRow>[];
    final archived = archivedAsync.value ?? const <ScenarioRow>[];
    final sessions = sessionsAsync.value ?? const <PracticeSessionRow>[];
    final practiceCounts = <String, int>{};
    for (final s in sessions) {
      practiceCounts[s.scenarioId] = (practiceCounts[s.scenarioId] ?? 0) + 1;
    }
    final coveredScenarios = practiceCounts.keys.length;

    return GlassScaffold(
      background: const AppBackground(),
      appBar: GlassAppBar(
        // 滚动后内容穿过标题栏时，显示库自带的磨砂遮罩与细分隔线，避免正文与标题重叠。
        surfaceStyle: GlassAppBarSurfaceStyle.fullBlur,
        centerTitle: false,
        title: const Text('沟通复盘', style: AppText.navTitle),
        actions: [
          GlassIconButton(
            icon: const Icon(LucideIcons.plus, size: 20),
            onPressed: () => context.push('/scenarios/new'),
            surfaceStyle: GlassSurfaceStyle.solid,
            color: Colors.white.withValues(alpha: 0.72),
            iconColor: AppPalette.brand,
            semanticLabel: '新建场景',
          ),
          const SizedBox(width: 4),
        ],
      ),
      bottomBar: buildAppTabBar(context, 0, onSelectTab),
      body: PageScroll(
        maxWidth: 1040,
        top: 8,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _PageIntro(),
            const AppGap(20),
            SectionCard(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: StatTile(value: '${sessions.length}', label: '累计记录'),
                  ),
                  const _StatDivider(),
                  Expanded(
                    child: StatTile(
                      value: '$coveredScenarios',
                      label: '已覆盖场景',
                      color: AppPalette.brandDeep,
                    ),
                  ),
                  const _StatDivider(),
                  Expanded(
                    child: StatTile(value: '${active.length}', label: '可用场景'),
                  ),
                ],
              ),
            ),
            const AppGap(26),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('选择场景', style: AppText.h2),
                      SizedBox(height: 3),
                      Text(
                        '每个场景内置考核维度与双层 Prompt，可自由调整。',
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
                LinkButton(
                  label: '新建场景',
                  icon: LucideIcons.plus,
                  onTap: () => context.push('/scenarios/new'),
                ),
              ],
            ),
            const AppGap(12),
            if (activeAsync.hasError)
              ErrorView(
                message: '场景加载失败：${activeAsync.error}',
                onRetry: () => ref.invalidate(activeScenariosProvider),
              )
            else if (!activeAsync.hasValue)
              const LoadingView(message: '正在准备场景…')
            else if (active.isEmpty)
              SectionCard(
                child: EmptyView(
                  icon: LucideIcons.layoutGrid,
                  title: '还没有可用场景',
                  message: '新建一个自定义场景开始复盘或预训练，或到下方“已归档”里恢复已有场景。',
                  actionLabel: '新建场景',
                  onAction: () => context.push('/scenarios/new'),
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final twoColumns = constraints.maxWidth >= 760;
                  final cardWidth = twoColumns
                      ? (constraints.maxWidth - 16) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      for (final row in active)
                        SizedBox(
                          width: cardWidth,
                          child: _ScenarioCard(
                            row: row,
                            practiceCount: practiceCounts[row.id] ?? 0,
                            busy: _busyId == row.id,
                            onPractice: () =>
                                context.push('/scenarios/${row.id}/practice'),
                            onEdit: () =>
                                context.push('/scenarios/${row.id}/edit'),
                            onDuplicate: () => _duplicate(row),
                            onArchive: () => _archive(row),
                            onRestoreDefault: row.isPreset == 1
                                ? () => _restoreDefault(row)
                                : null,
                          ),
                        ),
                    ],
                  );
                },
              ),
            if (archived.isNotEmpty) ...[
              const AppGap(20),
              SectionCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () =>
                          setState(() => _showArchived = !_showArchived),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              LucideIcons.archive,
                              size: 19,
                              color: AppPalette.inkSoft,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '已归档场景（${archived.length}）',
                                style: AppText.h3,
                              ),
                            ),
                            Text(
                              _showArchived ? '收起' : '展开',
                              style: AppText.caption.copyWith(
                                color: AppPalette.brandDeep,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              _showArchived
                                  ? LucideIcons.chevronUp
                                  : LucideIcons.chevronDown,
                              size: 18,
                              color: AppPalette.brandDeep,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_showArchived) ...[
                      Divider(
                        height: 1,
                        color: AppPalette.line.withValues(alpha: 0.5),
                      ),
                      for (var i = 0; i < archived.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1,
                            indent: 20,
                            endIndent: 20,
                            color: AppPalette.line.withValues(alpha: 0.45),
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: scenarioColor(archived[i].accentColor)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  scenarioIcon(archived[i].iconKey),
                                  size: 20,
                                  color: scenarioColor(archived[i].accentColor),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      archived[i].name,
                                      style: AppText.body.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      practiceCounts[archived[i].id] != null
                                          ? '保留 ${practiceCounts[archived[i].id]} 条记录'
                                          : '暂无记录',
                                      style: AppText.caption,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              SecondaryButton(
                                label: '恢复',
                                icon: LucideIcons.rotateCcw,
                                compact: true,
                                enabled: _busyId == null,
                                onTap: () => _restore(archived[i]),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              '所有数据仅保存在本机设备中；清理数据可在“设置”中完成。',
              style: AppText.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36,
      margin: const EdgeInsets.symmetric(horizontal: 14),
      color: AppPalette.line,
    );
  }
}

/// 页面开头的排版式标题区（Apple 风格的大标题，直接压在壁纸上，不包卡片）。
class _PageIntro extends StatelessWidget {
  const _PageIntro();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('复盘每一次关键沟通', style: AppText.display),
          const SizedBox(height: 2),
          const Text('预训练下一场重要对话', style: AppText.display),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(
              '复盘：回放一段真实发生过的沟通，AI 按考核维度帮你拆解得失、提炼可复用的说法。预训练：在重要沟通开始前先预演一遍，带着反馈上场。',
              style: AppText.bodySoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScenarioCard extends StatelessWidget {
  const _ScenarioCard({
    required this.row,
    required this.practiceCount,
    required this.busy,
    required this.onPractice,
    required this.onEdit,
    required this.onDuplicate,
    required this.onArchive,
    this.onRestoreDefault,
  });

  final ScenarioRow row;
  final int practiceCount;
  final bool busy;
  final VoidCallback onPractice;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback onArchive;
  final VoidCallback? onRestoreDefault;

  @override
  Widget build(BuildContext context) {
    final accent = scenarioColor(row.accentColor);
    final rubric = RubricCodec.decode(row.rubricJson);
    final samples = decodeStringList(row.samplePromptsJson);
    final description = row.description.trim().isEmpty
        ? '暂无场景描述'
        : row.description.trim();

    return SectionCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(scenarioIcon(row.iconKey), size: 24, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.h2.copyWith(height: 1.25),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodySoft.copyWith(
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              GlassMenu(
                useRootOverlay: true,
                triggerBuilder: (context, toggle) => GlassIconButton(
                  icon: const Icon(LucideIcons.ellipsisVertical, size: 18),
                  onPressed: toggle,
                  surfaceStyle: GlassSurfaceStyle.solid,
                  color: Colors.white.withValues(alpha: 0.6),
                  iconColor: AppPalette.inkSoft,
                  semanticLabel: '场景操作',
                ),
                items: [
                  GlassMenuItem(
                    title: '编辑场景',
                    icon: const Icon(LucideIcons.pencil, size: 18),
                    onTap: onEdit,
                  ),
                  GlassMenuItem(
                    title: '复制为新场景',
                    icon: const Icon(LucideIcons.copy, size: 18),
                    onTap: onDuplicate,
                  ),
                  if (onRestoreDefault != null)
                    GlassMenuItem(
                      title: '恢复官方默认',
                      icon: const Icon(LucideIcons.rotateCcw, size: 18),
                      onTap: onRestoreDefault!,
                    ),
                  GlassMenuItem(
                    title: '归档',
                    icon: const Icon(LucideIcons.archive, size: 18),
                    isDestructive: true,
                    onTap: onArchive,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              TagPill(
                label: '${rubric.length} 个考核维度',
                icon: LucideIcons.target,
              ),
              TagPill(
                label: 'Prompt v${row.promptVersion}',
                icon: LucideIcons.bookmark,
              ),
              if (samples.isNotEmpty)
                TagPill(
                  label: '${samples.length} 道示例题',
                  icon: LucideIcons.listChecks,
                ),
              if (practiceCount > 0)
                TagPill(
                  label: '已复盘 / 预训练 $practiceCount 次',
                  icon: LucideIcons.clockArrowUp,
                ),
              if (row.isPreset != 1) const TagPill(label: '自定义'),
            ],
          ),
          const AppGap(18),
          Row(
            children: [
              SecondaryButton(
                label: '编辑',
                icon: LucideIcons.pencil,
                compact: true,
                enabled: !busy,
                onTap: onEdit,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PrimaryButton(
                  label: busy ? '处理中…' : '开始复盘 / 预训练',
                  icon: LucideIcons.sparkles,
                  compact: true,
                  loading: busy,
                  onTap: onPractice,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
