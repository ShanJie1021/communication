import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_back_button.dart';
import '../../../core/ui/app_background.dart';
import '../../../core/ui/buttons.dart';
import '../../../core/ui/feedback.dart';
import '../../../core/ui/inputs.dart';
import '../../../core/ui/pills.dart';
import '../../../core/ui/scenario_visuals.dart';
import '../../../core/ui/section_card.dart';
import '../../../core/ui/state_views.dart';
import '../../analysis/domain/analysis_models.dart';
import '../../scenarios/application/scenario_providers.dart';
import '../application/practice_providers.dart';
import '../data/practice_service.dart';
import '../domain/follow_up_models.dart';

const double _kChatMaxWidth = 760;

/// 报告页「继续和 AI 聊」：围绕某一份复盘报告 / 预训练反馈继续追问的多轮对话。
///
/// 对话按分析结果版本（[resultId]）归属并实时落库；[initialQuestion] 非空时进入后自动发送一次。
class FollowUpChatPage extends ConsumerStatefulWidget {
  const FollowUpChatPage({
    super.key,
    required this.sessionId,
    this.resultId,
    this.initialQuestion,
  });

  final String sessionId;

  /// 对话绑定的分析结果版本；为空或找不到时退回最新版本。
  final String? resultId;

  /// 从报告页建议追问进入时，自动发送的第一条追问。
  final String? initialQuestion;

  @override
  ConsumerState<FollowUpChatPage> createState() => _FollowUpChatPageState();
}

class _FollowUpChatPageState extends ConsumerState<FollowUpChatPage> {
  final TextEditingController _input = TextEditingController();
  final FocusNode _inputFocus = FocusNode();
  final ScrollController _scroll = ScrollController();

  bool _sending = false;
  CancelToken? _sendCancel;
  bool _initialSent = false;
  String? _error;
  String _draft = '';

  @override
  void dispose() {
    _input.dispose();
    _inputFocus.dispose();
    _scroll.dispose();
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

  AnalysisResultRow? _resolveResult(List<AnalysisResultRow> results) {
    if (results.isEmpty) return null;
    final wanted = widget.resultId;
    if (wanted != null && wanted.isNotEmpty) {
      for (final r in results) {
        if (r.id == wanted) return r;
      }
    }
    for (final r in results) {
      if (r.isLatest == 1) return r;
    }
    return results.first;
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/sessions/${widget.sessionId}');
    }
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) showAppToast(context, '已复制到剪贴板');
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final target = _scroll.position.maxScrollExtent;
      if (animated) {
        _scroll.animateTo(
          target,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
        );
      } else {
        _scroll.jumpTo(target);
      }
    });
  }

  /// 进入页面时若带有建议追问，自动发送一次；之后输入框为空可继续聊。
  void _scheduleInitialQuestion() {
    if (_initialSent) return;
    final q = widget.initialQuestion?.trim() ?? '';
    if (q.isEmpty) return;
    _initialSent = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _send(overrideText: q);
    });
  }

  void _cancelSend() {
    final cancel = _sendCancel;
    if (cancel == null || cancel.isCancelled) return;
    cancel.cancel('用户取消等待');
  }

  Future<void> _send({String? overrideText, bool retry = false}) async {
    if (_sending) return;
    final session = ref.read(sessionProvider(widget.sessionId)).value;
    final results =
        ref.read(sessionResultsProvider(widget.sessionId)).value ??
        const <AnalysisResultRow>[];
    final selected = _resolveResult(results);
    if (session == null || selected == null) {
      showAppToast(context, '这份记录还没有可用的报告，暂时不能追问。', error: true);
      return;
    }
    final scenarioName =
        ref.read(scenarioByIdProvider(session.scenarioId)).value?.name ?? '未知场景';
    final service = ref.read(followUpServiceProvider);

    var text = '';
    if (!retry) {
      text = (overrideText ?? _input.text).trim();
      if (text.isEmpty) {
        showAppToast(context, '先输入想问的内容。', info: true);
        return;
      }
      if (text.length > kFollowUpQuestionMaxChars) {
        showAppToast(
          context,
          '单条追问最多 $kFollowUpQuestionMaxChars 字，请精简后再发送。',
          warning: true,
        );
        return;
      }
    }

    if (overrideText == null) {
      // 建议追问从外部传入时不动输入框；手动发送才清空。
      _input.clear();
      setState(() => _draft = '');
    }
    _inputFocus.unfocus();
    final cancel = CancelToken();
    _sendCancel = cancel;
    setState(() {
      _sending = true;
      _error = null;
    });
    _scrollToBottom(animated: false);

    try {
      if (retry) {
        await service.retry(
          session: session,
          scenarioName: scenarioName,
          result: selected,
          cancelToken: cancel,
        );
      } else {
        await service.send(
          session: session,
          scenarioName: scenarioName,
          result: selected,
          text: text,
          cancelToken: cancel,
        );
      }
    } on AiAnalysisException catch (e) {
      if (mounted) setState(() => _error = _friendlyError(e.message));
      _scrollToBottom();
    } catch (e) {
      if (mounted) setState(() => _error = _friendlyError('$e'));
      _scrollToBottom();
    } finally {
      if (identical(_sendCancel, cancel)) _sendCancel = null;
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionAsync = ref.watch(sessionProvider(widget.sessionId));
    final session = sessionAsync.value;
    final results = session == null
        ? const <AnalysisResultRow>[]
        : ref
                  .watch(sessionResultsProvider(widget.sessionId))
                  .value ??
              const <AnalysisResultRow>[];
    final scenarioAsync = session == null
        ? null
        : ref.watch(scenarioByIdProvider(session.scenarioId));
    final scenarioName = scenarioAsync?.value?.name ?? '未知场景';
    final selected = _resolveResult(results);
    final resultId = selected?.id ?? '';
    final messagesAsync = ref.watch(followUpMessagesProvider(resultId));
    final messages = resultId.isEmpty
        ? const <FollowUpMessageRow>[]
        : messagesAsync.value ?? const <FollowUpMessageRow>[];

    // 新消息到达或开始等待回复时，自动滚到底部。
    ref.listen(followUpMessagesProvider(resultId), (prev, next) {
      final before = prev?.value?.length ?? 0;
      final after = next.value?.length ?? 0;
      if (after != before) _scrollToBottom();
    });

    final ready = session != null && selected != null;
    if (ready) _scheduleInitialQuestion();

    return GlassScaffold(
      background: const AppBackground(),
      extendBody: false,
      resizeToAvoidBottomInset: true,
      appBar: GlassAppBar(
        surfaceStyle: GlassAppBarSurfaceStyle.fullBlur,
        leading: AppBackButton(
          fallback: '/sessions/${widget.sessionId}',
          semanticLabel: '返回报告',
        ),
        title: Text('和 AI 继续聊', style: AppText.navTitle),
      ),
      body: sessionAsync.when(
        loading: () => const Center(child: LoadingView(message: '正在打开对话…')),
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
          if (session == null) {
            return const Center(child: LoadingView(message: '正在读取分析结果…'));
          }
          if (selected == null) {
            final analyzing = row.status == SessionStatus.analyzing;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.messageCircleOff,
                      size: 32,
                      color: AppPalette.inkFaint,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      analyzing
                          ? 'AI 还在复盘这次练习，完成后就能继续追问。'
                          : '这份记录还没有可用的报告，先完成一次复盘再来追问。',
                      style: AppText.bodySoft,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    SecondaryButton(
                      label: '返回报告',
                      icon: LucideIcons.arrowLeft,
                      onTap: _goBack,
                    ),
                  ],
                ),
              ),
            );
          }

          final index = results.indexWhere((r) => r.id == selected.id);
          final parsed = AnalysisResult.fromRow(selected);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _kChatMaxWidth),
                    child: GlassWell(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      radius: 14,
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.fileText,
                            size: 15,
                            color: AppPalette.inkSoft,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '已结合 v${results.length - index} 报告 · ${parsed.overallScore} 分 · $scenarioName',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.caption.copyWith(
                                color: AppPalette.inkSoft,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _buildConversation(
                  messagesAsync: messagesAsync,
                  messages: messages,
                  parsed: parsed,
                ),
              ),
              _buildInputBar(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildConversation({
    required AsyncValue<List<FollowUpMessageRow>> messagesAsync,
    required List<FollowUpMessageRow> messages,
    required AnalysisResult parsed,
  }) {
    if (messages.isEmpty && messagesAsync.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ErrorView(
            message: '对话记录读取失败。',
            onRetry: () => ref.invalidate(
              followUpMessagesProvider(_resolveResult(
                    ref.read(sessionResultsProvider(widget.sessionId)).value ??
                        const <AnalysisResultRow>[],
                  )?.id ??
                  ''),
            ),
          ),
        ),
      );
    }
    final showPending = _sending || _error != null;
    if (messages.isEmpty && !showPending) {
      return _buildEmptyState(parsed);
    }
    final count = messages.length + (showPending ? 1 : 0);
    return ListView.separated(
      controller: _scroll,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      itemCount: count,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final child = i < messages.length
            ? _buildBubble(messages[i])
            : _buildPending();
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _kChatMaxWidth),
            child: child,
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(AnalysisResult parsed) {
    final suggestions = followUpSuggestions(parsed);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppPalette.brandSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  LucideIcons.messageCircleMore,
                  size: 26,
                  color: AppPalette.brandDeep,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                '继续和 AI 聊这份复盘',
                style: AppText.h2,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'AI 已经读过上面的报告和转写稿。你可以直接点下面的问题，也可以自己输入想追问的内容。',
                style: AppText.caption.copyWith(height: 1.6),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final s in suggestions)
                    ChoicePill(
                      label: s,
                      selected: false,
                      icon: LucideIcons.sparkles,
                      onTap: () => _send(overrideText: s),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBubble(FollowUpMessageRow m) {
    final isUser = m.role == FollowUpRole.user;
    final content = m.content.trim();
    if (isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                decoration: BoxDecoration(
                  color: AppPalette.brandDeep,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18),
                    topRight: Radius.circular(18),
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(6),
                  ),
                ),
                child: SelectableText(
                  content,
                  style: AppText.body.copyWith(
                    color: Colors.white,
                    fontSize: 15.5,
                    height: 1.55,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(
                  formatDateTime(m.createdAt),
                  style: AppText.caption.copyWith(
                    fontSize: 11.5,
                    color: AppPalette.inkFaint,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final model = m.modelName.trim();
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlassWell(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              radius: 18,
              child: SelectableText(
                content,
                style: AppText.body.copyWith(fontSize: 15.5, height: 1.6),
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      'AI${model.isEmpty ? '' : ' · $model'} · ${formatDateTime(m.createdAt)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(
                        fontSize: 11.5,
                        color: AppPalette.inkFaint,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                LinkButton(
                  label: '复制',
                  icon: LucideIcons.copy,
                  fontSize: 12.5,
                  color: AppPalette.inkSoft,
                  onTap: () => _copy(content),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPending() {
    if (_sending) {
      return Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: GlassWell(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            radius: 18,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI 正在思考…',
                        style: AppText.body.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '复杂问题可能需要 1–2 分钟，请保持页面打开。',
                        style: AppText.caption.copyWith(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                LinkButton(
                  label: '取消等待',
                  icon: LucideIcons.x,
                  fontSize: 12.5,
                  color: AppPalette.danger,
                  onTap: _cancelSend,
                ),
              ],
            ),
          ),
        ),
      );
    }
    final error = _error ?? '';
    return GlassWell(
      padding: const EdgeInsets.all(13),
      radius: 16,
      tint: AppPalette.danger,
      borderColor: AppPalette.danger.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                LucideIcons.circleAlert,
                size: 17,
                color: AppPalette.danger,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  error,
                  style: AppText.caption.copyWith(
                    color: AppPalette.ink,
                    fontSize: 13.5,
                    height: 1.55,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: '重试上一条',
            icon: LucideIcons.refreshCw,
            compact: true,
            onTap: () => _send(retry: true),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    final trimmed = _draft.trim();
    final tooLong = trimmed.length > kFollowUpQuestionMaxChars;
    final canSend = trimmed.isNotEmpty && !tooLong && !_sending;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        border: Border(top: BorderSide(color: AppPalette.line)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _kChatMaxWidth + 32),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (tooLong)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        '已超出上限 ${trimmed.length - kFollowUpQuestionMaxChars} 字（单条最多 $kFollowUpQuestionMaxChars 字），请精简后再发送。',
                        style: AppText.caption.copyWith(
                          color: AppPalette.danger,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _input,
                          hint: '想问什么就问，例如：第一处问题怎么改？',
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.newline,
                          onChanged: (v) => setState(() => _draft = v),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GlassIconButton(
                        icon: _sending
                            ? const Icon(LucideIcons.square, size: 15)
                            : const Icon(LucideIcons.arrowUp, size: 20),
                        onPressed: _sending
                            ? _cancelSend
                            : (canSend ? () => _send() : null),
                        surfaceStyle: GlassSurfaceStyle.solid,
                        color: _sending
                            ? AppPalette.danger
                            : (canSend
                                  ? AppPalette.brandDeep
                                  : AppPalette.inkFaint.withValues(alpha: 0.35)),
                        iconColor: Colors.white,
                        size: 48,
                        semanticLabel: _sending ? '取消等待 AI 回复' : '发送追问',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
