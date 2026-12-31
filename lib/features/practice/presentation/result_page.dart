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
import '../../../core/ui/app_back_button.dart';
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

part 'result_page_parts/report_view.dart';
part 'result_page_parts/score_view.dart';
part 'result_page_parts/detail_cards.dart';
part 'result_page_parts/prompt_editor.dart';
part 'result_page_parts/widgets.dart';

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

  /// 拆到 part 文件里的扩展无法直接调用受保护的 [State.setState]，统一走这里。
  void _setState(VoidCallback fn) => setState(fn);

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
        leading: const AppBackButton(fallback: '/history'),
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
}
