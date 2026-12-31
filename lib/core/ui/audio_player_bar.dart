import 'package:just_audio/just_audio.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/practice/domain/audio_asset.dart';
import '../platform/bytes_audio_player.dart';
import '../theme/app_theme.dart';

/// 内存字节音频的播放条：播放 / 暂停、进度条与时间，跟随播放器状态流刷新。
/// 播放键使用 [GlassButton]，进度使用 [GlassProgressIndicator.linear]。
class AudioPlayerBar extends StatelessWidget {
  const AudioPlayerBar({
    super.key,
    required this.player,
    required this.label,
    this.subtitle,
    this.accent = AppPalette.brandDeep,
    this.fallbackDurationMs = 0,
    this.onPlaybackError,
  });

  final BytesAudioPlayer player;
  final String label;
  final String? subtitle;
  final Color accent;

  /// 播放器尚未解析出时长时的兜底展示时长（毫秒）。
  final int fallbackDurationMs;
  final ValueChanged<String>? onPlaybackError;

  Future<void> _toggle(PlayerState? state) async {
    final audio = player.player;
    try {
      if (audio.playing) {
        await audio.pause();
      } else {
        if (state?.processingState == ProcessingState.completed) {
          await audio.seek(Duration.zero);
        }
        await audio.play();
      }
    } catch (e) {
      onPlaybackError?.call('播放失败：该音频格式可能不受当前设备支持。');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Duration?>(
      stream: player.player.durationStream,
      initialData: player.player.duration,
      builder: (context, durationSnap) {
        final known = durationSnap.data;
        final duration = (known != null && known > Duration.zero)
            ? known
            : Duration(milliseconds: fallbackDurationMs);
        return StreamBuilder<PlayerState>(
          stream: player.player.playerStateStream,
          initialData: player.player.playerState,
          builder: (context, stateSnap) {
            final state = stateSnap.data;
            final playing =
                (state?.playing ?? false) &&
                state?.processingState != ProcessingState.completed;
            return StreamBuilder<Duration>(
              stream: player.player.positionStream,
              initialData: player.player.position,
              builder: (context, posSnap) {
                final position = posSnap.data ?? Duration.zero;
                final totalMs = duration.inMilliseconds <= 0
                    ? 0
                    : duration.inMilliseconds;
                final posMs = totalMs <= 0
                    ? 0
                    : position.inMilliseconds.clamp(0, totalMs);
                final progress = totalMs <= 0 ? 0.0 : posMs / totalMs;
                return Row(
                  children: [
                    GlassButton(
                      icon: Icon(
                        playing ? LucideIcons.pause : LucideIcons.play,
                        size: 20,
                      ),
                      onTap: () => _toggle(state),
                      style: GlassButtonStyle.prominent,
                      surfaceStyle: GlassSurfaceStyle.solid,
                      tintColor: accent,
                      color: accent,
                      iconColor: Colors.white,
                      glowColor: Colors.transparent,
                      shape: const LiquidOval(),
                      width: 48,
                      height: 48,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.body.copyWith(
                                    fontWeight: FontWeight.w600,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                              if (subtitle != null) ...[
                                const SizedBox(width: 8),
                                Text(subtitle!, style: AppText.caption),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                          GlassProgressIndicator.linear(
                            value: progress.toDouble(),
                            height: 5,
                            minWidth: 40,
                            color: accent,
                            backgroundColor: AppPalette.line,
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              Text(
                                formatDurationMs(posMs),
                                style: AppText.caption,
                              ),
                              const Spacer(),
                              Text(
                                totalMs <= 0
                                    ? '--:--'
                                    : formatDurationMs(totalMs),
                                style: AppText.caption,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}
