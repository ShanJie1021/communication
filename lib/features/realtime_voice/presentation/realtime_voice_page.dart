import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_back_button.dart';
import '../../../core/ui/app_background.dart';
import '../../../core/ui/buttons.dart';
import '../../../core/ui/feedback.dart';
import '../../../core/ui/page.dart';
import '../../../core/ui/pills.dart';
import '../../../core/ui/scenario_visuals.dart';
import '../../../core/ui/section_card.dart';
import '../../../core/ui/state_views.dart';
import '../../scenarios/application/scenario_providers.dart';
import '../../settings/application/settings_providers.dart';
import '../../settings/domain/ai_config.dart';
import '../application/voice_session_engine.dart';
import '../domain/voice_session_models.dart';

/// 实时语音预训练占位页：说明预留能力、预览场景的实时提示词，并演示占位引擎的显式未实现反馈。
class RealtimeVoicePage extends ConsumerStatefulWidget {
  const RealtimeVoicePage({super.key, this.scenarioId});

  final String? scenarioId;

  @override
  ConsumerState<RealtimeVoicePage> createState() => _RealtimeVoicePageState();
}

class _RealtimeVoicePageState extends ConsumerState<RealtimeVoicePage> {
  late final ReservedVoiceSessionEngine _engine;
  StreamSubscription<VoiceSessionSnapshot>? _sub;
  VoiceSessionStatus _status = VoiceSessionStatus.idle;
  String? _selectedId;
  bool _connecting = false;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.scenarioId;
    _engine = ReservedVoiceSessionEngine();
    _sub = _engine.snapshots.listen((snapshot) {
      if (!mounted) return;
      setState(() => _status = snapshot.status);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _engine.dispose();
    super.dispose();
  }

  ScenarioRow? _resolveScenario(List<ScenarioRow> scenarios) {
    if (scenarios.isEmpty) return null;
    if (_selectedId != null) {
      for (final s in scenarios) {
        if (s.id == _selectedId) return s;
      }
    }
    return scenarios.first;
  }

  Future<void> _tryConnect(ScenarioRow scenario) async {
    if (_connecting) return;
    setState(() => _connecting = true);
    try {
      final draft = ref.read(scenarioRepositoryProvider).draftFromRow(scenario);
      final config = ref.read(aiConfigProvider).value ?? AiConfig.defaults;
      await _engine.connect(scenario: draft, config: config);
    } on UnsupportedError catch (e) {
      if (!mounted) return;
      await showMessageDialog(
        context,
        title: '实时语音预训练暂不可用',
        message:
            e.message?.toString() ??
            ReservedVoiceSessionEngine.unavailableMessage,
      );
    } catch (e) {
      if (mounted) showAppToast(context, '连接失败：$e', error: true);
    } finally {
      if (mounted) setState(() => _connecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scenariosAsync = ref.watch(activeScenariosProvider);
    final scenarios = scenariosAsync.value ?? const <ScenarioRow>[];
    final selected = _resolveScenario(scenarios);
    final aiConfig = ref.watch(aiConfigProvider).value ?? AiConfig.defaults;

    return GlassScaffold(
      background: const AppBackground(),
      appBar: const GlassAppBar(
        surfaceStyle: GlassAppBarSurfaceStyle.fullBlur,
        leading: AppBackButton(fallback: '/settings'),
        title: Text('实时语音预训练', style: AppText.navTitle),
      ),
      body: PageScroll(
        maxWidth: 780,
        bottomPadding: 48,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppPalette.ink.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          LucideIcons.audioLines,
                          size: 24,
                          color: AppPalette.inkSoft,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text('和 AI 实时开口预训练', style: AppText.h2),
                                const TagPill(label: '预留能力', dense: true),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '当前版本先完成“录音复盘 / 预训练”，实时语音预训练的界面、接口与数据表已预留。',
                              style: AppText.caption.copyWith(height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const AppGap(16),
                  GlassWell(
                    padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
                    radius: 16,
                    tint: AppPalette.warning,
                    borderColor: AppPalette.warning.withValues(alpha: 0.2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(
                            LucideIcons.triangleAlert,
                            size: 17,
                            color: AppPalette.warning,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            ReservedVoiceSessionEngine.unavailableMessage,
                            style: AppText.bodySoft.copyWith(
                              fontSize: 13.5,
                              color: AppPalette.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const AppGap(16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      TagPill(
                        label: '引擎状态：${_status.label}',
                        icon: LucideIcons.plug,
                        color: _status == VoiceSessionStatus.error
                            ? AppPalette.danger
                            : AppPalette.inkSoft,
                        dense: true,
                      ),
                      TagPill(
                        label: '当前分析通道：${aiConfig.channel.label}',
                        icon: LucideIcons.bot,
                        dense: true,
                      ),
                    ],
                  ),
                  const AppGap(16),
                  PrimaryButton(
                    label: _connecting ? '正在尝试连接…' : '尝试连接（演示占位引擎）',
                    icon: LucideIcons.plug,
                    loading: _connecting,
                    enabled: selected != null,
                    onTap: selected == null
                        ? null
                        : () => _tryConnect(selected),
                  ),
                  const AppGap(8),
                  Text(
                    '点击后会调用预留引擎的 connect()，并收到明确的“暂不可用”提示，而不是静默失败。',
                    style: AppText.caption.copyWith(height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const AppGap(16),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const CardHeader(
                    title: '场景实时系统提示词',
                    subtitle: '选择场景，预览未来实时预训练时使用的系统 Prompt',
                    icon: LucideIcons.messageCircle,
                  ),
                  const AppGap(16),
                  if (scenariosAsync.hasError)
                    ErrorView(
                      message: '场景加载失败：${scenariosAsync.error}',
                      onRetry: () => ref.invalidate(activeScenariosProvider),
                    )
                  else if (!scenariosAsync.hasValue)
                    const LoadingView(
                      message: '正在读取场景…',
                      padding: EdgeInsets.symmetric(vertical: 24),
                    )
                  else if (scenarios.isEmpty)
                    const EmptyView(
                      icon: LucideIcons.messageCircle,
                      title: '还没有可用场景',
                      message: '先在场景页创建或恢复一个场景，再回来查看实时提示词。',
                      padding: EdgeInsets.symmetric(vertical: 20),
                    )
                  else ...[
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final s in scenarios)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoicePill(
                                label: s.name,
                                icon: scenarioIcon(s.iconKey),
                                selected: selected?.id == s.id,
                                onTap: () => setState(() => _selectedId = s.id),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const AppGap(16),
                    GlassWell(
                      padding: const EdgeInsets.all(14),
                      child: SelectableText(
                        (selected?.realtimeSystemPrompt ?? '').trim().isEmpty
                            ? '该场景还没有填写实时语音提示词，可在场景编辑页的“实时提示词”中补充。'
                            : selected!.realtimeSystemPrompt.trim(),
                        style: AppText.body.copyWith(
                          fontSize: 13.5,
                          height: 1.65,
                        ),
                      ),
                    ),
                    const AppGap(10),
                    Text(
                      '提示词会随场景保存，并纳入修订历史；未来实时引擎连接时直接以它作为系统提示词。',
                      style: AppText.caption.copyWith(height: 1.5),
                    ),
                  ],
                ],
              ),
            ),
            const AppGap(16),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const CardHeader(
                    title: '后续接入方向',
                    subtitle: '阶段 4 规划：在真机与实时引擎就绪后补齐',
                    icon: LucideIcons.rocket,
                  ),
                  const AppGap(16),
                  _RoadmapRow(
                    icon: LucideIcons.plug,
                    title: '替换引擎实现',
                    description: 'VoiceSessionEngine 已定义 connect / setPaused / commitUserTurn / interrupt / end，可接入 WebRTC、LiveKit 或实时多模态 API，替换 ReservedVoiceSessionEngine 即可。',
                  ),
                  const AppGap(12),
                  _RoadmapRow(
                    icon: LucideIcons.database,
                    title: '对话轮次落库',
                    description: 'conversation_turns 表已建立，按轮次保存 user / assistant / system 的转写文本、音频引用与反馈，用于复盘与回放。',
                  ),
                  const AppGap(12),
                  _RoadmapRow(
                    icon: LucideIcons.audioLines,
                    title: '场景提示词直连',
                    description:
                        '每个场景的实时语音提示词都可编辑并保留修订历史，引擎接入后作为系统 Prompt 使用，无需改动场景结构。',
                  ),
                  const AppGap(12),
                  _RoadmapRow(
                    icon: LucideIcons.smartphone,
                    title: '原生能力补齐',
                    description: '真机阶段补充麦克风权限、后台音频会话、打断（barge-in）与网络切换处理，并完成 Android / iOS 回归。',
                  ),
                  const AppGap(12),
                  _RoadmapRow(
                    icon: LucideIcons.clock,
                    title: '当前状态',
                    description: '界面、引擎接口、状态快照与数据表均已就绪；真实音频链路尚未接入，请先使用“录音复盘 / 预训练”完成表达分析。',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoadmapRow extends StatelessWidget {
  const _RoadmapRow({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppPalette.ink.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 16, color: AppPalette.inkSoft),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.h3.copyWith(fontSize: 14.5)),
              const SizedBox(height: 2),
              Text(
                description,
                style: AppText.bodySoft.copyWith(fontSize: 13.5, height: 1.55),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
