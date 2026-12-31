part of '../result_page.dart';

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
