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
import '../../../core/ui/feedback.dart';
import '../../../core/ui/page.dart';
import '../../../core/ui/pills.dart';
import '../../../core/ui/scenario_visuals.dart';
import '../../../core/ui/section_card.dart';
import '../../../core/ui/state_views.dart';
import '../../practice/application/practice_providers.dart';
import '../../practice/data/practice_service.dart';
import '../../practice/domain/audio_asset.dart';
import '../../practice/domain/session_purpose.dart';
import '../../scenarios/application/scenario_providers.dart';

/// 复盘记录页：汇总所有复盘与预训练，按场景筛选、关键词搜索、按日期分组，查看 / 删除记录。
class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  final TextEditingController _query = TextEditingController();
  String? _scenarioFilter;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _delete(PracticeSessionRow session) async {
    final ok = await showConfirmDialog(
      context,
      title: '删除这条记录？',
      message: '将同时删除它的全部分析版本与原始音频，且无法恢复。',
      confirmLabel: '删除',
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await ref.read(practiceServiceProvider).deleteSession(session.id);
      if (mounted) showAppToast(context, '已删除该记录');
    } catch (e) {
      if (mounted) showAppToast(context, '删除失败：$e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(sessionsProvider);
    final scenariosAsync = ref.watch(allScenariosProvider);
    final onSelectTab = TabSwitchScope.maybeOf(context)?.onSelect ?? (int _) {};

    final sessions = sessionsAsync.value ?? const <PracticeSessionRow>[];
    final scenarios = scenariosAsync.value ?? const <ScenarioRow>[];
    final scenarioMap = {for (final s in scenarios) s.id: s};
    final keyword = _query.text.trim().toLowerCase();

    final filtered = sessions.where((s) {
      if (_scenarioFilter != null && s.scenarioId != _scenarioFilter) {
        return false;
      }
      if (keyword.isEmpty) return true;
      final scenarioName = scenarioMap[s.scenarioId]?.name ?? '';
      return s.title.toLowerCase().contains(keyword) ||
          s.customNote.toLowerCase().contains(keyword) ||
          scenarioName.toLowerCase().contains(keyword);
    }).toList();

    final now = DateTime.now().millisecondsSinceEpoch;
    final weekCount = sessions
        .where((s) => now - s.createdAt <= 7 * 24 * 3600 * 1000)
        .length;
    final completedCount = sessions
        .where((s) => s.status == SessionStatus.completed)
        .length;

    final sceneIdsWithSessions = <String>[];
    for (final s in sessions) {
      if (!sceneIdsWithSessions.contains(s.scenarioId) &&
          scenarioMap.containsKey(s.scenarioId)) {
        sceneIdsWithSessions.add(s.scenarioId);
      }
    }

    return GlassScaffold(
      background: const AppBackground(),
      appBar: GlassAppBar(
        // 滚动后内容穿过标题栏时，显示库自带的磨砂遮罩与细分隔线，避免正文与标题重叠。
        surfaceStyle: GlassAppBarSurfaceStyle.fullBlur,
        centerTitle: false,
        title: const Text('复盘记录', style: AppText.navTitle),
      ),
      bottomBar: buildAppTabBar(context, 1, onSelectTab),
      body: PageScroll(
        maxWidth: 840,
        top: 8,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionCard(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: StatTile(value: '${sessions.length}', label: '全部记录'),
                  ),
                  Container(width: 1, height: 36, color: AppPalette.line),
                  const SizedBox(width: 14),
                  Expanded(
                    child: StatTile(
                      value: '$weekCount',
                      label: '近 7 天',
                      color: AppPalette.brandDeep,
                    ),
                  ),
                  Container(width: 1, height: 36, color: AppPalette.line),
                  const SizedBox(width: 14),
                  Expanded(
                    child: StatTile(value: '$completedCount', label: '已出报告'),
                  ),
                ],
              ),
            ),
            const AppGap(16),
            GlassSearchBar(
              controller: _query,
              placeholder: '搜索题目、备注或场景名称',
              onChanged: (_) => setState(() {}),
              height: 48,
              textStyle: AppText.body,
              placeholderStyle: AppText.bodySoft.copyWith(
                color: AppPalette.inkFaint,
              ),
              searchIconColor: AppPalette.inkFaint,
              clearIconColor: AppPalette.inkFaint,
            ),
            if (sceneIdsWithSessions.length > 1) ...[
              const AppGap(12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoicePill(
                        label: '全部场景',
                        icon: LucideIcons.layoutGrid,
                        selected: _scenarioFilter == null,
                        onTap: () => setState(() => _scenarioFilter = null),
                      ),
                    ),
                    for (final id in sceneIdsWithSessions)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoicePill(
                          label: scenarioMap[id]!.name,
                          icon: scenarioIcon(scenarioMap[id]!.iconKey),
                          selected: _scenarioFilter == id,
                          onTap: () => setState(
                            () => _scenarioFilter = _scenarioFilter == id
                                ? null
                                : id,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const AppGap(20),
            if (sessionsAsync.hasError)
              ErrorView(
                message: '记录加载失败：${sessionsAsync.error}',
                onRetry: () => ref.invalidate(sessionsProvider),
              )
            else if (!sessionsAsync.hasValue)
              const LoadingView(message: '正在读取记录…')
            else if (sessions.isEmpty)
              SectionCard(
                child: EmptyView(
                  icon: LucideIcons.history,
                  title: '还没有复盘或预训练记录',
                  message: '去场景页选一个场景：回放一段真实沟通做复盘，或为重要沟通做一次预训练。',
                  actionLabel: '去选场景',
                  onAction: () => onSelectTab(0),
                ),
              )
            else if (filtered.isEmpty)
              SectionCard(
                child: EmptyView(
                  icon: LucideIcons.search,
                  title: '没有匹配的记录',
                  message: '换个关键词，或清除场景筛选再试试。',
                  actionLabel: '清除筛选',
                  onAction: () => setState(() {
                    _scenarioFilter = null;
                    _query.clear();
                  }),
                ),
              )
            else
              ..._buildGroupedList(filtered, scenarioMap),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildGroupedList(
    List<PracticeSessionRow> rows,
    Map<String, ScenarioRow> scenarioMap,
  ) {
    final widgets = <Widget>[];
    String? lastLabel;
    for (final session in rows) {
      final label = dayGroupLabel(session.createdAt);
      if (label != lastLabel) {
        if (lastLabel != null) widgets.add(const AppGap(6));
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
            child: Row(
              children: [
                Text(
                  label,
                  style: AppText.caption.copyWith(
                    color: AppPalette.inkSoft,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: Divider(height: 1, color: AppPalette.line)),
              ],
            ),
          ),
        );
        lastLabel = label;
      }
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _SessionCard(
            key: ValueKey(session.id),
            session: session,
            scenario: scenarioMap[session.scenarioId],
            onOpen: () => context.push('/sessions/${session.id}'),
            onDelete: () => _delete(session),
          ),
        ),
      );
    }
    widgets.add(const AppGap(4));
    widgets.add(
      const Text(
        '点击记录查看完整报告；同一段音频可保留多个分析版本。',
        style: AppText.caption,
        textAlign: TextAlign.center,
      ),
    );
    return widgets;
  }
}

class _SessionCard extends ConsumerWidget {
  const _SessionCard({
    super.key,
    required this.session,
    required this.scenario,
    required this.onOpen,
    required this.onDelete,
  });

  final PracticeSessionRow session;
  final ScenarioRow? scenario;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync = ref.watch(sessionResultsProvider(session.id));
    final results = resultsAsync.value ?? const <AnalysisResultRow>[];
    final latest = results.isEmpty
        ? null
        : results.firstWhere(
            (r) => r.isLatest == 1,
            orElse: () => results.first,
          );
    final accent = scenarioColor(scenario?.accentColor ?? '#007AFF');
    final title = session.title.trim().isEmpty ? '自由表达' : session.title.trim();
    final failed = latest == null && session.status == SessionStatus.failed;
    final analyzing = session.status == SessionStatus.analyzing;
    final purpose = SessionPurpose.parse(session.purpose);

    return SectionCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  scenarioIcon(scenario?.iconKey ?? 'message-circle'),
                  size: 20,
                  color: accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${scenario?.name ?? '未知场景'} · ${formatDateTime(session.createdAt)} · ${formatDurationMs(session.durationMs)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (latest != null)
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scoreColor(latest.overallScore)
                        .withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: scoreColor(latest.overallScore)
                          .withValues(alpha: 0.28),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    '${latest.overallScore}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: scoreColor(latest.overallScore),
                      height: 1.0,
                    ),
                  ),
                )
              else
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: (failed ? AppPalette.danger : AppPalette.inkFaint)
                        .withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    failed ? LucideIcons.circleAlert : LucideIcons.clock,
                    size: 20,
                    color: failed ? AppPalette.danger : AppPalette.inkFaint,
                  ),
                ),
              GlassMenu(
                useRootOverlay: true,
                triggerBuilder: (context, toggle) => GlassIconButton(
                  icon: const Icon(LucideIcons.ellipsisVertical, size: 18),
                  onPressed: toggle,
                  surfaceStyle: GlassSurfaceStyle.solid,
                  color: Colors.white.withValues(alpha: 0.55),
                  iconColor: AppPalette.inkFaint,
                  size: 34,
                  semanticLabel: '记录操作',
                ),
                items: [
                  GlassMenuItem(
                    title: '查看报告',
                    icon: const Icon(LucideIcons.fileText, size: 18),
                    onTap: onOpen,
                  ),
                  GlassMenuItem(
                    title: '删除记录',
                    icon: const Icon(LucideIcons.trash2, size: 18),
                    isDestructive: true,
                    onTap: onDelete,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                TagPill(
                  label: purpose.label,
                  icon: purpose == SessionPurpose.review
                      ? LucideIcons.history
                      : LucideIcons.sparkles,
                  dense: true,
                ),
                if (latest != null)
                  TagPill(label: scoreLabel(latest.overallScore), dense: true),
                TagPill(
                  label: AudioSourceType.parse(session.sourceType).label,
                  icon:
                      AudioSourceType.parse(session.sourceType) ==
                          AudioSourceType.recorded
                      ? LucideIcons.mic
                      : LucideIcons.upload,
                  dense: true,
                ),
                if (results.length > 1)
                  TagPill(
                    label: '${results.length} 个版本',
                    icon: LucideIcons.layers,
                    dense: true,
                  ),
                if (latest != null)
                  TagPill(
                    label: 'Prompt v${latest.promptVersionUsed}',
                    icon: LucideIcons.bookmark,
                    dense: true,
                  ),
                if (failed)
                  const TagPill(
                    label: '分析失败 · 点击查看并重试',
                    icon: LucideIcons.circleAlert,
                    color: AppPalette.danger,
                    dense: true,
                  ),
                if (analyzing)
                  const TagPill(
                    label: '分析中…',
                    icon: LucideIcons.loaderCircle,
                    dense: true,
                  ),
                if (latest == null && !failed && !analyzing)
                  const TagPill(label: '待分析', dense: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
