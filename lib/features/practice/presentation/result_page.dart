import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/platform/bytes_audio_player.dart';
import '../../../core/prompt/prompt_composer.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_background.dart';
import '../../../core/ui/audio_player_bar.dart';
import '../../../core/ui/buttons.dart';
import '../../../core/ui/feedback.dart';
import '../../../core/ui/inputs.dart';
import '../../../core/ui/page.dart';
import '../../../core/ui/pills.dart';
import '../../../core/ui/scenario_visuals.dart';
import '../../../core/ui/section_card.dart';
import '../../../core/ui/state_views.dart';
import '../../analysis/domain/analysis_models.dart';
import '../../scenarios/application/scenario_providers.dart';
import '../../scenarios/domain/scenario_models.dart';
import '../application/practice_providers.dart';
import '../data/practice_service.dart';
import '../domain/audio_asset.dart';
import '../domain/follow_up_models.dart';
import '../domain/session_purpose.dart';

/// 报告页（复盘报告 / 预训练反馈）：总分 / 维度 / 问题 / 改写示范 / 多版本对比 / 调整 Prompt 并重析。
class ResultPage extends ConsumerStatefulWidget {
  const ResultPage({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends ConsumerState<ResultPage> {
  final ScrollController _scroll = ScrollController();
  final TextEditingController _promptController = TextEditingController();

  String? _selectedResultId;
  bool _showPromptEditor = false;
  bool _editorInitialized = false;
  bool _showPromptSnapshot = false;
  bool _reanalyzing = false;
  CancelToken? _reanalyzeCancel;
  String? _reanalyzeError;

  @override
  void dispose() {
    _scroll.dispose();
    _promptController.dispose();
    super.dispose();
  }

  /// 去掉错误信息末尾附带的原始返回 / 调试信息，只保留给用户看的原因。
  String _friendlyError(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return '未知错误';
    final idx = text.indexOf('[原始返回');
    final head = (idx > 0 ? text.substring(0, idx) : text).trim();
    return head.isEmpty ? text : head;
  }

  int _effectiveIndex(List<AnalysisResultRow> results) {
    if (_selectedResultId != null) {
      final idx = results.indexWhere((r) => r.id == _selectedResultId);
      if (idx >= 0) return idx;
    }
    final latest = results.indexWhere((r) => r.isLatest == 1);
    return latest >= 0 ? latest : 0;
  }

  void _openEditorFromTop(String seed) {
    if (!_editorInitialized) {
      _editorInitialized = true;
      _promptController.text = seed;
    }
    setState(() {
      _showPromptEditor = true;
      _reanalyzeError = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _toggleEditorFromBottom(String seed) {
    if (_showPromptEditor) {
      setState(() {
        _showPromptEditor = false;
        _reanalyzeError = null;
      });
      return;
    }
    if (!_editorInitialized) {
      _editorInitialized = true;
      _promptController.text = seed;
    }
    setState(() {
      _showPromptEditor = true;
      _reanalyzeError = null;
    });
  }

  void _insertVariable(PromptVariable variable) {
    final text = _promptController.text;
    final selection = _promptController.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    final next = text.replaceRange(start, end, variable.token);
    _promptController.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start + variable.token.length),
    );
    setState(() {});
  }

  void _cancelReanalyze() {
    final cancel = _reanalyzeCancel;
    if (cancel == null || cancel.isCancelled) return;
    cancel.cancel('用户取消分析');
  }

  Future<void> _runAnalyze({required bool override}) async {
    if (_reanalyzing) return;
    FocusScope.of(context).unfocus();
    if (override) {
      final text = _promptController.text.trim();
      if (text.isEmpty) {
        setState(() => _reanalyzeError = 'Prompt 内容不能为空。');
        return;
      }
      final unknown = PromptComposer.unknownPlaceholders(text);
      if (unknown.isNotEmpty) {
        setState(
          () => _reanalyzeError =
              '存在不支持的占位符：${unknown.map((e) => '{{$e}}').join('、')}，请修正或删除后再重析。',
        );
        return;
      }
    }
    final cancel = CancelToken();
    _reanalyzeCancel = cancel;
    setState(() {
      _reanalyzing = true;
      _reanalyzeError = null;
    });
    try {
      await ref
          .read(practiceServiceProvider)
          .analyzeSession(
            widget.sessionId,
            override: override
                ? AnalyzeOverride(promptTemplate: _promptController.text.trim())
                : null,
            cancelToken: cancel,
          );
      if (!mounted) return;
      setState(() {
        _reanalyzing = false;
        _selectedResultId = null;
        _showPromptEditor = false;
        _reanalyzeError = null;
      });
      showAppToast(context, override ? '重析完成，已生成一个新版本' : '分析完成');
    } on AiAnalysisException catch (e) {
      if (mounted) {
        setState(() {
          _reanalyzing = false;
          _reanalyzeError = _friendlyError(e.message);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _reanalyzing = false;
          _reanalyzeError = _friendlyError('$e');
        });
      }
    } finally {
      if (identical(_reanalyzeCancel, cancel)) _reanalyzeCancel = null;
    }
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) showAppToast(context, '已复制到剪贴板');
  }

  @override
  Widget build(BuildContext context) {
    final sessionAsync = ref.watch(sessionProvider(widget.sessionId));
    final session = sessionAsync.value;
    final resultsAsync = session == null
        ? null
        : ref.watch(sessionResultsProvider(widget.sessionId));
    final scenarioAsync = session == null
        ? null
        : ref.watch(scenarioByIdProvider(session.scenarioId));
    final scenario = scenarioAsync?.value;
    final purpose = SessionPurpose.parse(session?.purpose);

    return GlassScaffold(
      background: const AppBackground(),
      appBar: GlassAppBar(
        // 滚动后内容穿过标题栏时，显示库自带的磨砂遮罩与细分隔线，避免正文与标题重叠。
        surfaceStyle: GlassAppBarSurfaceStyle.fullBlur,
        title: Text(purpose.reportTitle, style: AppText.navTitle),
      ),
      body: sessionAsync.when(
        loading: () => const Center(child: LoadingView(message: '正在打开报告…')),
        error: (e, _) => Center(
          child: ErrorView(
            message: '记录加载失败：$e',
            onRetry: () => ref.invalidate(sessionProvider(widget.sessionId)),
          ),
        ),
        data: (row) {
          if (row == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ErrorView(
                  message: '这条记录不存在，可能已被删除或本地数据已清空。',
                  onRetry: () => context.go('/history'),
                  retryLabel: '返回记录页',
                ),
              ),
            );
          }
          final results = resultsAsync?.value;
          return _buildBody(row, results, scenario);
        },
      ),
    );
  }

  Widget _buildBody(
    PracticeSessionRow session,
    List<AnalysisResultRow>? results,
    ScenarioRow? scenario,
  ) {
    final purpose = SessionPurpose.parse(session.purpose);
    if (session.status == SessionStatus.analyzing) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LoadingView(
                message: purpose.analyzingLabel,
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: 10),
              Text(
                purpose.analyzingHint,
                style: AppText.caption,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    if (results == null) {
      return const Center(child: LoadingView(message: '正在读取分析结果…'));
    }
    if (results.isEmpty) {
      return _buildNoResult(session);
    }
    return _buildReport(session, scenario, results);
  }

  Widget _buildNoResult(PracticeSessionRow session) {
    final err = _friendlyError(session.errorMessage);
    final hasError = session.errorMessage.trim().isNotEmpty;
    final purpose = SessionPurpose.parse(session.purpose);
    return PageScroll(
      maxWidth: 640,
      bottomPadding: 56,
      child: SectionCard(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: (hasError ? AppPalette.danger : AppPalette.brandDeep)
                    .withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasError ? LucideIcons.circleAlert : LucideIcons.sparkles,
                size: 26,
                color: hasError ? AppPalette.danger : AppPalette.brandDeep,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hasError ? '这次分析没有完成' : '还没有生成${purpose.reportTitle}',
              style: AppText.h2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              hasError
                  ? '音频与本次会话已保留，你可以直接重试，不会重复创建记录。'
                  : '音频已保存，但还没有生成${purpose.reportTitle}。',
              style: AppText.caption,
              textAlign: TextAlign.center,
            ),
            if (hasError) ...[
              const SizedBox(height: 14),
              GlassWell(
                tint: AppPalette.danger,
                borderColor: AppPalette.danger.withValues(alpha: 0.22),
                child: Text(
                  err,
                  style: AppText.bodySoft.copyWith(
                    fontSize: 13.5,
                    height: 1.6,
                    color: AppPalette.ink,
                  ),
                ),
              ),
            ],
            const AppGap(18),
            PrimaryButton(
              label: _reanalyzing
                  ? '正在分析…'
                  : (hasError ? purpose.retryLabel : purpose.actionLabel),
              icon: hasError ? LucideIcons.refreshCw : LucideIcons.sparkles,
              loading: _reanalyzing,
              onTap: () => _runAnalyze(override: false),
            ),
            if (_reanalyzing) ...[
              const AppGap(10),
              SecondaryButton(
                label: '取消分析',
                icon: LucideIcons.x,
                expand: true,
                compact: true,
                foreground: AppPalette.danger,
                onTap: _cancelReanalyze,
              ),
            ],
            const AppGap(12),
            SecondaryButton(
              label: '返回',
              icon: LucideIcons.arrowLeft,
              expand: true,
              enabled: !_reanalyzing,
              onTap: () => context.go('/history'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReport(
    PracticeSessionRow session,
    ScenarioRow? scenario,
    List<AnalysisResultRow> results,
  ) {
    final index = _effectiveIndex(results);
    final selected = results[index];
    final parsed = AnalysisResult.fromRow(selected);
    final previous = index + 1 < results.length ? results[index + 1] : null;
    final delta = previous == null
        ? null
        : selected.overallScore - previous.overallScore;
    final seed = (scenario?.promptTemplate.trim().isNotEmpty ?? false)
        ? scenario!.promptTemplate
        : (selected.promptSnapshot.trim().isNotEmpty
              ? selected.promptSnapshot
              : PromptComposer.lockedLayer);
    final latestError = _friendlyError(session.errorMessage);
    final hasLatestError = session.errorMessage.trim().isNotEmpty;

    return PageScroll(
      controller: _scroll,
      maxWidth: 800,
      bottomPadding: 64,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasLatestError && !_reanalyzing) ...[
            GlassWell(
              padding: const EdgeInsets.all(13),
              radius: 16,
              tint: AppPalette.warning,
              borderColor: AppPalette.warning.withValues(alpha: 0.3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    LucideIcons.triangleAlert,
                    size: 17,
                    color: AppPalette.warning,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '最近一次重析没有成功，下面仍展示上一版结果',
                          style: AppText.body.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          latestError,
                          style: AppText.caption.copyWith(
                            color: AppPalette.inkSoft,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const AppGap(16),
          ],
          if (results.length > 1) ...[
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CardHeader(
                    title: '分析版本',
                    icon: LucideIcons.history,
                    subtitle: '同一段音频的 ${results.length} 次分析，点击版本切换对比',
                    trailing: LinkButton(
                      label: '调整 Prompt 重析',
                      icon: LucideIcons.wandSparkles,
                      fontSize: 12.5,
                      onTap: _reanalyzing
                          ? null
                          : () => _openEditorFromTop(seed),
                    ),
                  ),
                  const AppGap(12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < results.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoicePill(
                              label:
                                  'v${results.length - i} · ${results[i].overallScore} 分',
                              icon: results[i].isLatest == 1
                                  ? LucideIcons.star
                                  : null,
                              selected: i == index,
                              onTap: () => setState(
                                () => _selectedResultId = results[i].id,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const AppGap(8),
                  Text(
                    'v${results.length - index} · ${formatDateTime(selected.createdAt)} · ${selected.provider}${selected.modelName.trim().isEmpty ? '' : ' / ${selected.modelName}'}',
                    style: AppText.caption,
                  ),
                ],
              ),
            ),
            const AppGap(16),
          ],
          _buildScoreCard(
            session,
            scenario,
            selected,
            parsed,
            results,
            index,
            delta,
          ),
          const AppGap(16),
          _buildFollowUpEntry(session, selected, parsed),
          const AppGap(16),
          _buildDimensionCard(parsed),
          const AppGap(16),
          _buildTranscriptCard(parsed),
          const AppGap(16),
          _buildIssuesCard(parsed),
          const AppGap(16),
          _buildStrengthsCard(parsed),
          const AppGap(16),
          _buildRewrittenCard(parsed),
          const AppGap(16),
          _buildActionsCard(parsed),
          const AppGap(16),
          _buildAudioCard(session),
          const AppGap(16),
          _buildMetaCard(session, scenario, selected),
          const AppGap(16),
          if (_showPromptEditor) ...[
            _buildPromptEditor(scenario),
            const AppGap(16),
          ],
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppPalette.ink.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        LucideIcons.wandSparkles,
                        size: 18,
                        color: AppPalette.inkSoft,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('对结果不满意？', style: AppText.h2),
                          const SizedBox(height: 2),
                          Text(
                            '基于同一段音频重析，新结果会作为新版本保存，旧版本仍可对比。',
                            style: AppText.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const AppGap(16),
                PrimaryButton(
                  label: _showPromptEditor ? '收起 Prompt 编辑' : '调整 Prompt 并重析',
                  icon: _showPromptEditor
                      ? LucideIcons.chevronDown
                      : LucideIcons.wandSparkles,
                  enabled: !_reanalyzing,
                  onTap: () => _toggleEditorFromBottom(seed),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreCard(
    PracticeSessionRow session,
    ScenarioRow? scenario,
    AnalysisResultRow selected,
    AnalysisResult parsed,
    List<AnalysisResultRow> results,
    int index,
    int? delta,
  ) {
    final score = parsed.overallScore;
    final color = scoreColor(score);
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TagPill(
              label: scoreLabel(score),
              icon: LucideIcons.star,
              color: color,
            ),
            if (delta != null)
              TagPill(
                label: delta == 0
                    ? '与上一版持平'
                    : (delta > 0 ? '较上一版 +$delta 分' : '较上一版 $delta 分'),
                icon: delta > 0
                    ? LucideIcons.chevronUp
                    : (delta < 0 ? LucideIcons.chevronDown : LucideIcons.x),
                color: delta > 0
                    ? AppPalette.success
                    : (delta < 0 ? AppPalette.danger : AppPalette.inkSoft),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          parsed.summary.trim().isEmpty
              ? '本次分析没有返回一句话总结。'
              : parsed.summary.trim(),
          style: AppText.body.copyWith(
            fontSize: 15.5,
            fontWeight: FontWeight.w600,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${scenario?.name ?? '未知场景'} · Prompt v${selected.promptVersionUsed} · ${formatDateTime(selected.createdAt)}',
          style: AppText.caption,
        ),
      ],
    );

    return SectionCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 340) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ScoreRing(score: score, size: 104, stroke: 9),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TagPill(
                            label: '综合表现 · ${scoreLabel(score)}',
                            icon: LucideIcons.star,
                            color: color,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '本次分析共 ${parsed.issues.length} 处待改进',
                            style: AppText.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                info,
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ScoreRing(score: score, size: 128, stroke: 10),
              const SizedBox(width: 18),
              Expanded(child: info),
            ],
          );
        },
      ),
    );
  }

  /// 报告页的 AI 追问入口：跳到绑定当前分析版本的对话页；点建议问题会直接作为首条追问发送。
  Widget _buildFollowUpEntry(
    PracticeSessionRow session,
    AnalysisResultRow selected,
    AnalysisResult parsed,
  ) {
    final suggestions = followUpSuggestions(parsed);

    void open([String? ask]) {
      final base = '/sessions/${session.id}/chat?resultId=${selected.id}';
      context.push(
        ask == null
            ? base
            : '$base&ask=${Uri.encodeQueryComponent(ask)}',
      );
    }

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '还想追问？和 AI 接着聊',
            icon: LucideIcons.messageCircleMore,
            subtitle: 'AI 已读完这份报告和转写稿，可以继续追问、改写话术或模拟练习。',
          ),
          const AppGap(12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in suggestions)
                ChoicePill(
                  label: s,
                  selected: false,
                  icon: LucideIcons.sparkles,
                  onTap: () => open(s),
                ),
            ],
          ),
          const AppGap(16),
          PrimaryButton(
            label: '继续和 AI 聊',
            icon: LucideIcons.messageCircleMore,
            onTap: () => open(),
          ),
        ],
      ),
    );
  }

  Widget _buildDimensionCard(AnalysisResult parsed) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: '维度得分',
            icon: LucideIcons.barChart3,
            subtitle: '按场景考核维度逐项评分（0–100）',
          ),
          const AppGap(16),
          if (parsed.dimensionScores.isEmpty)
            const Text('本次分析没有返回维度得分。', style: AppText.caption)
          else
            for (var i = 0; i < parsed.dimensionScores.length; i++) ...[
              if (i > 0) const AppGap(16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      parsed.dimensionScores[i].name,
                      style: AppText.body.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${parsed.dimensionScores[i].score}',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.ink,
                      height: 1.1,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Text('分', style: AppText.caption),
                ],
              ),
              const SizedBox(height: 8),
              ScoreBar(score: parsed.dimensionScores[i].score),
              if (parsed.dimensionScores[i].comment.trim().isNotEmpty) ...[
                const SizedBox(height: 7),
                Text(
                  parsed.dimensionScores[i].comment.trim(),
                  style: AppText.bodySoft.copyWith(
                    fontSize: 13.5,
                    height: 1.55,
                  ),
                ),
              ],
            ],
        ],
      ),
    );
  }

  Widget _buildTranscriptCard(AnalysisResult parsed) {
    final transcript = parsed.transcript.trim();
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '转写稿',
            icon: LucideIcons.fileText,
            subtitle: '高亮部分为下方“问题诊断”引用的原句',
          ),
          const AppGap(12),
          if (transcript.isEmpty)
            const Text('本次分析没有返回转写稿。', style: AppText.caption)
          else
            GlassWell(
              padding: const EdgeInsets.all(14),
              child: SelectableText.rich(
                TextSpan(
                  style: AppText.body.copyWith(height: 1.8),
                  children: _highlightSpans(transcript, parsed.issues),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<InlineSpan> _highlightSpans(String transcript, List<IssueItem> issues) {
    final quotes =
        issues
            .map((e) => e.quote.trim())
            .where((q) => q.isNotEmpty)
            .toSet()
            .toList()
          ..sort((a, b) => b.length.compareTo(a.length));
    final spans = <InlineSpan>[];
    if (quotes.isEmpty) {
      spans.add(TextSpan(text: transcript));
      return spans;
    }
    var cursor = 0;
    var guard = 0;
    while (cursor < transcript.length && guard < 200) {
      guard += 1;
      var bestIndex = -1;
      String? bestQuote;
      for (final q in quotes) {
        final idx = transcript.indexOf(q, cursor);
        if (idx < 0) continue;
        if (bestIndex < 0 ||
            idx < bestIndex ||
            (idx == bestIndex && q.length > (bestQuote?.length ?? 0))) {
          bestIndex = idx;
          bestQuote = q;
        }
      }
      if (bestIndex < 0 || bestQuote == null) {
        spans.add(TextSpan(text: transcript.substring(cursor)));
        break;
      }
      if (bestIndex > cursor) {
        spans.add(TextSpan(text: transcript.substring(cursor, bestIndex)));
      }
      spans.add(
        TextSpan(
          text: bestQuote,
          style: const TextStyle(
            backgroundColor: Color(0xFFFFE7C2),
            fontWeight: FontWeight.w600,
            color: AppPalette.ink,
          ),
        ),
      );
      cursor = bestIndex + bestQuote.length;
    }
    return spans;
  }

  Widget _buildIssuesCard(AnalysisResult parsed) {
    final issues = parsed.issues;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: '问题诊断',
            icon: LucideIcons.circleAlert,
            subtitle: issues.isEmpty
                ? '本次分析没有列出具体问题'
                : '共 ${issues.length} 处，按严重程度标注',
          ),
          const AppGap(16),
          for (var i = 0; i < issues.length; i++) ...[
            if (i > 0) const AppGap(12),
            _IssueTile(index: i, issue: issues[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildStrengthsCard(AnalysisResult parsed) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '做得好的地方',
            icon: LucideIcons.sparkles,
            subtitle: '继续保持这些表达习惯',
          ),
          const AppGap(12),
          if (parsed.strengths.isEmpty)
            const Text('本次分析没有列出亮点。', style: AppText.caption)
          else
            for (var i = 0; i < parsed.strengths.length; i++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: i == parsed.strengths.length - 1 ? 0 : 10,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        LucideIcons.circleCheck,
                        size: 18,
                        color: AppPalette.success,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        parsed.strengths[i],
                        style: AppText.body.copyWith(height: 1.6),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildRewrittenCard(AnalysisResult parsed) {
    final sample = parsed.rewrittenSample.trim();
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: '改写示范',
            icon: LucideIcons.quote,
            subtitle: '结合本场景风格优化后的表达，可直接背下来复用',
            trailing: sample.isEmpty
                ? null
                : LinkButton(
                    label: '复制',
                    icon: LucideIcons.copy,
                    fontSize: 12.5,
                    onTap: () => _copy(sample),
                  ),
          ),
          const AppGap(12),
          if (sample.isEmpty)
            const Text('本次分析没有返回改写示范。', style: AppText.caption)
          else
            GlassWell(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              radius: 16,
              child: SelectableText(
                sample,
                style: AppText.body.copyWith(
                  height: 1.8,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionsCard(AnalysisResult parsed) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '下次开口行动清单',
            icon: LucideIcons.listChecks,
            subtitle: '下一次开口前，先记住这几件事',
          ),
          const AppGap(12),
          if (parsed.actionItems.isEmpty)
            const Text('本次分析没有返回行动建议。', style: AppText.caption)
          else
            for (var i = 0; i < parsed.actionItems.length; i++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: i == parsed.actionItems.length - 1 ? 0 : 12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppPalette.brandDeep.withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppPalette.brandDeep,
                          height: 1.0,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        parsed.actionItems[i],
                        style: AppText.body.copyWith(height: 1.6),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildAudioCard(PracticeSessionRow session) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '原音频',
            icon: LucideIcons.volume2,
            subtitle: '回放本次复盘或预训练的录音 / 上传文件',
          ),
          const AppGap(12),
          _SessionAudioCard(
            audioRef: session.audioRef,
            mimeType: session.audioMime,
            durationMs: session.durationMs,
          ),
        ],
      ),
    );
  }

  Widget _buildMetaCard(
    PracticeSessionRow session,
    ScenarioRow? scenario,
    AnalysisResultRow selected,
  ) {
    final snapshot = selected.promptSnapshot.trim();
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '本次分析信息',
            icon: LucideIcons.info,
            subtitle: '便于复现与对比的元数据',
          ),
          const AppGap(12),
          _metaRow(
            '用途',
            SessionPurpose.parse(session.purpose) == SessionPurpose.review
                ? '复盘 · 回看已发生的沟通'
                : '预训练 · 为重要沟通预演',
          ),
          _metaRow('使用场景', scenario?.name ?? '未知场景'),
          _metaRow(
            '本次题目',
            session.title.trim().isEmpty ? '自由表达' : session.title.trim(),
          ),
          _metaRow(
            '补充备注',
            session.customNote.trim().isEmpty ? '无' : session.customNote.trim(),
          ),
          _metaRow(
            '音频来源',
            '${AudioSourceType.parse(session.sourceType).label} · ${formatDurationMs(session.durationMs)} · ${formatBytes(session.fileSizeBytes)}',
          ),
          _metaRow(
            '分析通道',
            '${selected.provider}${selected.modelName.trim().isEmpty ? '' : ' / ${selected.modelName}'}',
          ),
          _metaRow(
            '模型耗时',
            selected.latencyMs > 0
                ? '${(selected.latencyMs / 1000).toStringAsFixed(1)} 秒'
                : '—',
          ),
          _metaRow('Prompt 版本', 'v${selected.promptVersionUsed}'),
          _metaRow('分析时间', formatFullDateTime(selected.createdAt)),
          const Divider(height: 22, color: AppPalette.line),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () =>
                setState(() => _showPromptSnapshot = !_showPromptSnapshot),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(
                    LucideIcons.fileText,
                    size: 16,
                    color: AppPalette.inkSoft,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('查看本版本使用的 Prompt 快照', style: AppText.bodySoft),
                  ),
                  Icon(
                    _showPromptSnapshot
                        ? LucideIcons.chevronUp
                        : LucideIcons.chevronDown,
                    size: 18,
                    color: AppPalette.inkFaint,
                  ),
                ],
              ),
            ),
          ),
          if (_showPromptSnapshot) ...[
            const AppGap(10),
            GlassWell(
              padding: const EdgeInsets.all(13),
              child: SelectableText(
                snapshot.isEmpty ? '（该版本没有保存 Prompt 快照）' : snapshot,
                style: AppText.bodySoft.copyWith(
                  fontSize: 12.5,
                  height: 1.65,
                  color: AppPalette.ink,
                ),
              ),
            ),
            const AppGap(6),
            const Text(
              '以上为渲染占位符后的可编辑层；请求时还会自动追加只读的系统锁定层。',
              style: AppText.caption,
            ),
          ],
        ],
      ),
    );
  }

  Widget _metaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 78, child: Text(label, style: AppText.caption)),
          Expanded(
            child: Text(
              value,
              style: AppText.bodySoft.copyWith(fontSize: 13.5, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromptEditor(ScenarioRow? scenario) {
    final template = _promptController.text;
    final unknown = PromptComposer.unknownPlaceholders(template);
    final rubricCount = RubricCodec.decode(scenario?.rubricJson).length;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: '调整 Prompt 并重析',
            icon: LucideIcons.wandSparkles,
            subtitle: '仅对本次重析生效，不会改动场景保存的 Prompt；系统锁定层保持不变',
            trailing: IconButton(
              tooltip: '收起',
              onPressed: _reanalyzing
                  ? null
                  : () => setState(() {
                      _showPromptEditor = false;
                      _reanalyzeError = null;
                    }),
              icon: const Icon(
                LucideIcons.x,
                size: 18,
                color: AppPalette.inkFaint,
              ),
            ),
          ),
          const AppGap(12),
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
                    onTap: _reanalyzing ? () {} : () => _insertVariable(v),
                  ),
                ),
            ],
          ),
          const AppGap(12),
          AppTextField(
            controller: _promptController,
            hint: '可编辑层 Prompt 模板…',
            maxLines: 12,
            minLines: 8,
            enabled: !_reanalyzing,
            onChanged: (_) => setState(() {}),
          ),
          const AppGap(8),
          Text(
            '将沿用场景当前的 ${rubricCount > 0 ? rubricCount : '全部'} 个考核维度；重析时会先按模板渲染占位符，再追加只读的系统锁定层。',
            style: AppText.caption,
          ),
          if (unknown.isNotEmpty) ...[
            const AppGap(10),
            GlassWell(
              padding: const EdgeInsets.all(11),
              radius: 14,
              tint: AppPalette.danger,
              borderColor: AppPalette.danger.withValues(alpha: 0.25),
              child: Text(
                '不支持的占位符：${unknown.map((e) => '{{$e}}').join('、')}。它们不会被替换，请修正或删除后再重析。',
                style: AppText.caption.copyWith(color: AppPalette.danger),
              ),
            ),
          ],
          if (_reanalyzeError != null) ...[
            const AppGap(10),
            GlassWell(
              padding: const EdgeInsets.all(12),
              tint: AppPalette.danger,
              borderColor: AppPalette.danger.withValues(alpha: 0.25),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    LucideIcons.circleAlert,
                    size: 16,
                    color: AppPalette.danger,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '重析没有完成：$_reanalyzeError',
                      style: AppText.caption.copyWith(
                        color: AppPalette.ink,
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const AppGap(16),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: '取消',
                  expand: true,
                  enabled: !_reanalyzing,
                  onTap: () => setState(() {
                    _showPromptEditor = false;
                    _reanalyzeError = null;
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  label: _reanalyzing ? '正在重析…' : '用此 Prompt 重析',
                  icon: LucideIcons.refreshCw,
                  loading: _reanalyzing,
                  onTap: () => _runAnalyze(override: true),
                ),
              ),
            ],
          ),
          if (_reanalyzing) ...[
            const AppGap(8),
            Center(
              child: LinkButton(
                label: '取消本次重析',
                icon: LucideIcons.x,
                color: AppPalette.danger,
                onTap: _cancelReanalyze,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _IssueTile extends StatelessWidget {
  const _IssueTile({required this.index, required this.issue});

  final int index;
  final IssueItem issue;

  @override
  Widget build(BuildContext context) {
    final color = severityColor(issue.severity.index);
    final quote = issue.quote.trim();
    return GlassWell(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 13),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TagPill(
                label: '严重度 · ${issue.severity.label}',
                color: color,
                dense: true,
              ),
              const SizedBox(width: 6),
              TagPill(
                label: issue.category.trim().isEmpty
                    ? '综合'
                    : issue.category.trim(),
                color: AppPalette.inkSoft,
                dense: true,
              ),
              const Spacer(),
              Text(
                '#${index + 1}',
                style: AppText.caption.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          if (quote.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: color, width: 3)),
              ),
              child: SelectableText(
                '“$quote”',
                style: AppText.body.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.6,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          _labeled(
            '问题',
            issue.problem.trim().isEmpty ? '（未说明）' : issue.problem.trim(),
          ),
          const AppGap(8),
          GlassWell(
            padding: const EdgeInsets.all(10),
            radius: 14,
            tint: AppPalette.success,
            borderColor: AppPalette.success.withValues(alpha: 0.18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    LucideIcons.lightbulb,
                    size: 15,
                    color: AppPalette.success,
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '可以这样改',
                        style: AppText.caption.copyWith(
                          color: AppPalette.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        issue.suggestion.trim().isEmpty
                            ? '（未给出建议）'
                            : issue.suggestion.trim(),
                        style: AppText.body.copyWith(fontSize: 14, height: 1.6),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _labeled(String label, String text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppText.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: AppPalette.inkSoft,
          ),
        ),
        const SizedBox(height: 2),
        Text(text, style: AppText.body.copyWith(fontSize: 14, height: 1.6)),
      ],
    );
  }
}

/// 结果页原音频回放：从本地存储读取字节，交给 BytesAudioPlayer 播放。
class _SessionAudioCard extends ConsumerStatefulWidget {
  const _SessionAudioCard({
    required this.audioRef,
    required this.mimeType,
    required this.durationMs,
  });

  final String audioRef;
  final String mimeType;
  final int durationMs;

  @override
  ConsumerState<_SessionAudioCard> createState() => _SessionAudioCardState();
}

class _SessionAudioCardState extends ConsumerState<_SessionAudioCard> {
  late final BytesAudioPlayer _player;
  String? _loadedRef;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _player = BytesAudioPlayer();
  }

  @override
  void dispose() {
    _player.stop();
    _player.dispose();
    super.dispose();
  }

  Future<void> _load(Uint8List bytes) async {
    try {
      await _player.setBytes(bytes, mimeType: widget.mimeType);
    } catch (_) {
      // 无法解码时仍展示播放条，由用户点击播放时给出提示。
    }
    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.audioRef.trim().isEmpty) {
      return _missing('这次记录没有保存原始音频。');
    }
    final async = ref.watch(sessionAudioProvider(widget.audioRef));
    return async.when(
      loading: () => const Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 10),
          Text('正在读取音频…', style: AppText.caption),
        ],
      ),
      error: (e, _) => _missing('读取音频失败：$e'),
      data: (bytes) {
        if (bytes == null || bytes.isEmpty) {
          return _missing('原始音频已被清理，文字分析结果仍然保留，可继续查看、重析或对比版本。');
        }
        if (_loadedRef != widget.audioRef) {
          _loadedRef = widget.audioRef;
          _ready = false;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _load(bytes);
          });
        }
        if (!_ready) {
          return const Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 10),
              Text('正在准备播放器…', style: AppText.caption),
            ],
          );
        }
        return GlassWell(
          padding: const EdgeInsets.all(12),
          radius: 18,
          child: AudioPlayerBar(
            player: _player,
            label: '原音频',
            subtitle: formatDurationMs(widget.durationMs),
            fallbackDurationMs: widget.durationMs,
            onPlaybackError: (message) {
              if (mounted) showAppToast(context, message, warning: true);
            },
          ),
        );
      },
    );
  }

  Widget _missing(String message) {
    return GlassWell(
      padding: const EdgeInsets.all(13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(LucideIcons.volume2, size: 17, color: AppPalette.inkFaint),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: AppText.caption.copyWith(height: 1.55)),
          ),
        ],
      ),
    );
  }
}
