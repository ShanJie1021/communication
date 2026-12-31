import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:record/record.dart';

import '../../../core/database/app_database.dart';
import '../../../core/platform/bytes_audio_player.dart';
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
import '../../../core/ui/segmented_tabs.dart';
import '../../../core/ui/state_views.dart';
import '../../analysis/domain/analysis_models.dart';
import '../../scenarios/application/scenario_providers.dart';
import '../../scenarios/domain/scenario_models.dart';
import '../../settings/application/settings_providers.dart';
import '../../settings/domain/ai_config.dart';
import '../application/audio_capture_service.dart';
import '../application/practice_providers.dart';
import '../data/audio_picker.dart';
import '../domain/audio_asset.dart';
import '../domain/session_purpose.dart';

const int _kLevelCount = 28;

/// 复盘 / 预训练页：选择用途 → 选题目 → 录音 / 上传 → 试听确认 → 一键复盘或生成预训练反馈。
class PracticePage extends ConsumerStatefulWidget {
  const PracticePage({super.key, required this.scenarioId});

  final String scenarioId;

  @override
  ConsumerState<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends ConsumerState<PracticePage> {
  late final AudioCaptureService _capture;
  late final BytesAudioPlayer _player;
  final TextEditingController _note = TextEditingController();

  StreamSubscription<Amplitude>? _ampSub;
  Timer? _ticker;

  SessionPurpose _purpose = SessionPurpose.review;
  int _mode = 0;
  String? _question;
  AudioAsset? _asset;
  String? _sessionId;

  bool _starting = false;
  bool _recording = false;
  bool _paused = false;
  bool _picking = false;
  bool _submitting = false;
  CancelToken? _analyzeCancel;
  int _elapsedMs = 0;
  List<double> _levels = List<double>.filled(_kLevelCount, 0);
  String? _submitError;

  bool get _busyCapture => _starting || _picking;

  @override
  void initState() {
    super.initState();
    _capture = AudioCaptureService();
    _player = BytesAudioPlayer();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _ampSub?.cancel();
    final capture = _capture;
    if (capture.isRecording) {
      capture.cancel();
    }
    capture.dispose();
    _player.stop();
    _player.dispose();
    _note.dispose();
    super.dispose();
  }

  double _normalizeAmp(double raw) {
    if (raw <= 0) return ((raw + 55) / 55).clamp(0.0, 1.0);
    return raw.clamp(0.0, 1.0);
  }

  Future<void> _loadPlayer(AudioAsset asset) async {
    try {
      await _player.setBytes(asset.bytes, mimeType: asset.mimeType);
    } catch (_) {
      // 个别音频编码可能无法试听，不影响分析流程。
    }
  }

  Future<void> _startRecording() async {
    if (_busyCapture || _recording) return;
    setState(() => _starting = true);
    try {
      final granted = await _capture.hasPermission();
      if (!granted) {
        throw const AudioCaptureException('没有麦克风权限。请在系统设置中允许“沟通复盘”使用麦克风后重试。');
      }
      await _capture.start();
      if (!mounted) return;
      setState(() {
        _recording = true;
        _paused = false;
        _elapsedMs = 0;
        _levels = List<double>.filled(_kLevelCount, 0);
        _starting = false;
        _submitError = null;
        _sessionId = null;
      });
      _ampSub?.cancel();
      _ampSub = _capture.amplitudeStream().listen((amp) {
        if (!mounted || !_recording) return;
        final value = _normalizeAmp(amp.current);
        setState(() {
          _levels = [..._levels.skip(1), value];
        });
      });
      _ticker?.cancel();
      _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
        if (!mounted || !_recording) return;
        final ms = _capture.elapsedMs;
        if (ms >= kMaxAudioDurationMs) {
          setState(() => _elapsedMs = kMaxAudioDurationMs);
          _stopRecording(auto: true);
          return;
        }
        setState(() => _elapsedMs = ms);
      });
    } on AudioCaptureException catch (e) {
      if (mounted) showAppToast(context, e.message, error: true);
    } catch (e) {
      if (mounted) showAppToast(context, '无法开始录音：$e', error: true);
    } finally {
      if (mounted && _starting) setState(() => _starting = false);
    }
  }

  Future<void> _togglePause() async {
    if (!_recording || _busyCapture) return;
    try {
      if (_paused) {
        await _capture.resume();
      } else {
        await _capture.pause();
      }
      if (mounted) setState(() => _paused = !_paused);
    } catch (e) {
      if (mounted) showAppToast(context, '操作失败：$e', error: true);
    }
  }

  Future<void> _cancelRecording() async {
    _ticker?.cancel();
    _ampSub?.cancel();
    try {
      await _capture.cancel();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _recording = false;
      _paused = false;
      _elapsedMs = 0;
      _levels = List<double>.filled(_kLevelCount, 0);
    });
  }

  Future<void> _stopRecording({bool auto = false}) async {
    if (!_recording) return;
    _ticker?.cancel();
    _ampSub?.cancel();
    setState(() {
      _recording = false;
      _paused = false;
      _starting = true;
    });
    try {
      final asset = await _capture.stop();
      if (!mounted) return;
      if (asset == null) {
        showAppToast(context, '没有录到有效音频，请重试。', error: true);
        return;
      }
      if (asset.bytes.length > kMaxAudioBytes) {
        showAppToast(context, '录音文件超过 25MB，请缩短录制时长后重试。', error: true);
        return;
      }
      setState(() {
        _asset = asset;
        _submitError = null;
        _sessionId = null;
        _elapsedMs = 0;
        _levels = List<double>.filled(_kLevelCount, 0);
      });
      if (auto) showAppToast(context, '已达到 15 分钟上限，录音已自动结束', info: true);
      await _loadPlayer(asset);
    } on AudioCaptureException catch (e) {
      if (mounted) showAppToast(context, e.message, error: true);
    } catch (e) {
      if (mounted) showAppToast(context, '结束录音失败：$e', error: true);
    } finally {
      if (mounted) {
        setState(() {
          _starting = false;
          _elapsedMs = 0;
          _levels = List<double>.filled(_kLevelCount, 0);
        });
      }
    }
  }

  Future<void> _discardAsset() async {
    try {
      await _player.stop();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _asset = null;
      _submitError = null;
    });
  }

  Future<void> _pickUpload() async {
    if (_busyCapture || _recording || _submitting) return;
    setState(() => _picking = true);
    try {
      final picked = await pickAudioFile();
      if (picked == null || !mounted) return;
      final asset = await buildUploadedAudio(picked);
      if (!mounted) return;
      await _player.stop();
      setState(() {
        _asset = asset;
        _submitError = null;
        _sessionId = null;
      });
      await _loadPlayer(asset);
      // 上传成功后停留在当前模式，下方展示试听。
    } on AudioCaptureException catch (e) {
      if (mounted) showAppToast(context, e.message, error: true);
    } catch (e) {
      if (mounted) showAppToast(context, '读取音频失败：$e', error: true);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _cancelAnalyze() {
    final cancel = _analyzeCancel;
    if (cancel == null || cancel.isCancelled) return;
    cancel.cancel('用户取消分析');
  }

  Future<void> _analyze() async {
    if (_submitting || _asset == null || _recording) return;
    final scenario = ref.read(scenarioByIdProvider(widget.scenarioId)).value;
    if (scenario == null) {
      showAppToast(context, '场景不存在或已归档，无法分析。', error: true);
      return;
    }
    FocusScope.of(context).unfocus();
    try {
      await _player.stop();
    } catch (_) {}
    if (!mounted) return;
    final config = await ref.read(settingsRepositoryProvider).loadAiConfig();
    if (!mounted) return;
    final configError = config.validate();
    if (configError != null) {
      showAppToast(context, 'AI 通道尚未配置完整：$configError', error: true);
      return;
    }
    final cancel = CancelToken();
    _analyzeCancel = cancel;
    setState(() {
      _submitting = true;
      _submitError = null;
    });
    final service = ref.read(practiceServiceProvider);
    try {
      var sessionId = _sessionId;
      if (sessionId == null) {
        sessionId = await service.createSession(
          scenario: scenario,
          asset: _asset!,
          questionText: _question ?? '',
          customNote: _note.text,
          purpose: _purpose,
        );
        _sessionId = sessionId;
      } else {
        // 重试：同步用户可能修改过的题目与备注，复用同一个会话。
        await service.updateSessionInputs(
          sessionId,
          questionText: _question ?? '',
          customNote: _note.text,
        );
      }
      await service.analyzeSession(sessionId, cancelToken: cancel);
      if (!mounted) return;
      context.pushReplacement('/sessions/$sessionId');
    } on AiAnalysisException catch (e) {
      if (mounted) setState(() => _submitError = e.message);
    } catch (e) {
      if (mounted) setState(() => _submitError = '分析失败：$e');
    } finally {
      if (identical(_analyzeCancel, cancel)) _analyzeCancel = null;
      if (mounted) setState(() => _submitting = false);
    }
  }

  String _channelText(AiConfig config) {
    final model = switch (config.channel) {
      AnalysisChannel.direct => config.model.trim(),
      AnalysisChannel.twoStage => config.effectiveTextModel.trim(),
    };
    final modelLabel = model.isEmpty ? '模型未填写' : model;
    final asrLabel = config.asrSource == AsrSource.builtIn
        ? '内置 VoxNexus'
        : '${config.asrModel.trim().isEmpty ? '远程 ASR' : config.asrModel.trim()} 远程转写';
    return switch (config.channel) {
      AnalysisChannel.direct =>
        '当前通道：多模态直连 · ${config.provider.label} · $modelLabel',
      AnalysisChannel.twoStage => '当前通道：两段式 · $asrLabel → $modelLabel 评估',
    };
  }

  IconData _channelIcon(AiConfig config) {
    return switch (config.channel) {
      AnalysisChannel.direct => LucideIcons.sparkles,
      AnalysisChannel.twoStage => LucideIcons.audioLines,
    };
  }

  @override
  Widget build(BuildContext context) {
    final scenarioAsync = ref.watch(scenarioByIdProvider(widget.scenarioId));
    final config = ref.watch(aiConfigProvider).value ?? AiConfig.defaults;

    return GlassScaffold(
      background: const AppBackground(),
      appBar: GlassAppBar(
        // 滚动后内容穿过标题栏时，显示库自带的磨砂遮罩与细分隔线，避免正文与标题重叠。
        surfaceStyle: GlassAppBarSurfaceStyle.fullBlur,
        leading: const AppBackButton(fallback: '/scenarios'),
        title: const Text('复盘 / 预训练', style: AppText.navTitle),
      ),
      body: scenarioAsync.when(
        loading: () => const Center(child: LoadingView(message: '正在加载场景…')),
        error: (e, _) => Center(
          child: ErrorView(
            message: '场景加载失败：$e',
            onRetry: () =>
                ref.invalidate(scenarioByIdProvider(widget.scenarioId)),
          ),
        ),
        data: (scenario) {
          if (scenario == null || scenario.isArchived == 1) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ErrorView(
                  message: '场景不存在或已归档，请返回场景页重新选择。',
                  onRetry: () => context.go('/scenarios'),
                  retryLabel: '返回场景页',
                ),
              ),
            );
          }
          return _buildBody(scenario, config);
        },
      ),
    );
  }

  Widget _buildBody(ScenarioRow scenario, AiConfig config) {
    final accent = scenarioColor(scenario.accentColor);
    final samples = decodeStringList(scenario.samplePromptsJson);
    final rubric = RubricCodec.decode(scenario.rubricJson);
    final locked = _submitting;
    final configError = config.validate();
    final purpose = _purpose;
    final purposeLocked = _sessionId != null;

    return PageScroll(
      maxWidth: 760,
      bottomPadding: 56,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedTabs(
                  items: const [
                    SegmentItem(label: '复盘已发生的沟通', icon: LucideIcons.history),
                    SegmentItem(
                      label: '预训练即将到来的沟通',
                      icon: LucideIcons.sparkles,
                    ),
                  ],
                  selectedIndex: purpose.index,
                  enabled: !locked && !purposeLocked && !_recording,
                  color: AppPalette.brand,
                  onChanged: (i) {
                    if (purposeLocked) {
                      showAppToast(context, '本次记录已创建，用途不可再更改', info: true);
                      return;
                    }
                    setState(() {
                      _purpose = SessionPurpose.values[i];
                      _submitError = null;
                    });
                  },
                ),
                const AppGap(12),
                Text(
                  purpose.guidance,
                  style: AppText.bodySoft.copyWith(fontSize: 14, height: 1.55),
                ),
                if (purposeLocked) ...[
                  const AppGap(8),
                  const Text(
                    '本次记录已创建，用途不可再更改；重试会复用同一条记录。',
                    style: AppText.caption,
                  ),
                ],
              ],
            ),
          ),
          const AppGap(16),
          SectionCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    scenarioIcon(scenario.iconKey),
                    size: 24,
                    color: accent,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(scenario.name, style: AppText.h2),
                      if (scenario.description.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          scenario.description.trim(),
                          style: AppText.bodySoft.copyWith(fontSize: 13.5),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          TagPill(
                            label: '${rubric.length} 个考核维度',
                            icon: LucideIcons.target,
                          ),
                          TagPill(
                            label: 'Prompt v${scenario.promptVersion}',
                            icon: LucideIcons.bookmark,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const AppGap(16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardHeader(
                  title: '本次题目',
                  icon: LucideIcons.quote,
                  subtitle: purpose.questionHint,
                ),
                const AppGap(12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoicePill(
                      label: '自由表达',
                      icon: LucideIcons.messageCircle,
                      selected: _question == null,
                      onTap: () {
                        if (!locked) setState(() => _question = null);
                      },
                    ),
                    for (final q in samples)
                      ChoicePill(
                        label: q,
                        icon: LucideIcons.quote,
                        selected: _question == q,
                        onTap: () {
                          if (!locked) setState(() => _question = q);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          const AppGap(16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedTabs(
                  items: const [
                    SegmentItem(label: '现场录音', icon: LucideIcons.mic),
                    SegmentItem(label: '上传音频', icon: LucideIcons.upload),
                  ],
                  selectedIndex: _mode,
                  enabled: !_recording && !locked,
                  onChanged: (i) {
                    if (_recording) {
                      showAppToast(context, '请先完成或取消当前录音', info: true);
                      return;
                    }
                    setState(() => _mode = i);
                  },
                ),
                const AppGap(18),
                if (_asset != null && !_recording)
                  _buildAssetPreview(_asset!, locked)
                else if (_mode == 0)
                  _buildRecorder()
                else
                  _buildUploader(),
              ],
            ),
          ),
          const AppGap(16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardHeader(
                  title: purpose.noteTitle,
                  icon: LucideIcons.pencil,
                  subtitle: '选填：告诉 AI 教练你的听众、目标或特别在意的地方',
                ),
                const AppGap(12),
                AppTextField(
                  controller: _note,
                  hint: purpose.noteHint,
                  maxLines: 3,
                  maxLength: 200,
                  enabled: !locked,
                ),
              ],
            ),
          ),
          const AppGap(16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      _channelIcon(config),
                      size: 16,
                      color: AppPalette.inkSoft,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _channelText(config),
                        style: AppText.caption.copyWith(
                          color: AppPalette.inkSoft,
                          height: 1.5,
                        ),
                      ),
                    ),
                    LinkButton(
                      label: '调整通道',
                      onTap: locked ? null : () => context.push('/settings'),
                    ),
                  ],
                ),
                if (configError != null) ...[
                  const AppGap(12),
                  GlassWell(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    radius: 12,
                    tint: AppPalette.warning,
                    borderColor: AppPalette.warning.withValues(alpha: 0.22),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(
                            LucideIcons.keyRound,
                            size: 15,
                            color: AppPalette.warning,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'AI 通道尚未配置完整：$configError。请点右上角“调整通道”到设置中填写，保存后即可开始。',
                            style: AppText.caption.copyWith(
                              color: AppPalette.inkSoft,
                              height: 1.55,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (_submitError != null) ...[
                  const AppGap(12),
                  GlassWell(
                    tint: AppPalette.danger,
                    borderColor: AppPalette.danger.withValues(alpha: 0.25),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          LucideIcons.triangleAlert,
                          size: 17,
                          color: AppPalette.danger,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '分析没有完成',
                                style: AppText.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppPalette.danger,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _submitError!,
                                style: AppText.caption.copyWith(
                                  color: AppPalette.inkSoft,
                                  height: 1.55,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                '音频与本次会话已保留，可直接重试，不会重复创建记录。',
                                style: AppText.caption,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const AppGap(16),
                PrimaryButton(
                  label: locked
                      ? purpose.analyzingLabel
                      : (_submitError != null
                            ? purpose.retryLabel
                            : purpose.actionLabel),
                  icon: _submitError != null
                      ? LucideIcons.refreshCw
                      : LucideIcons.sparkles,
                  loading: locked,
                  enabled: _asset != null && !_recording && !_busyCapture,
                  onTap: _analyze,
                ),
                if (locked) ...[
                  const AppGap(10),
                  SecondaryButton(
                    label: '取消分析',
                    icon: LucideIcons.x,
                    expand: true,
                    compact: true,
                    foreground: AppPalette.danger,
                    onTap: _cancelAnalyze,
                  ),
                ],
                const AppGap(8),
                Text(
                  locked
                      ? purpose.analyzingHint
                      : (_asset == null
                            ? purpose.emptyGuide
                            : purpose.savedHint),
                  style: AppText.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecorder() {
    const accentColor = AppPalette.brandDeep;
    if (!_recording) {
      return Column(
        children: [
          const SizedBox(height: 4),
          GlassButton.custom(
            onTap: _starting ? () {} : _startRecording,
            enabled: !_starting,
            style: GlassButtonStyle.prominent,
            surfaceStyle: GlassSurfaceStyle.solid,
            color: accentColor,
            tintColor: accentColor,
            glowColor: Colors.transparent,
            shape: const LiquidOval(),
            width: 88,
            height: 88,
            child: Center(
              child: _starting
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(LucideIcons.mic, size: 32, color: Colors.white),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _starting ? '正在启动麦克风…' : '点击开始录音 · ${_purpose.recordTitle}',
            style: AppText.h3,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            _purpose.recordHint,
            style: AppText.caption,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
        ],
      );
    }

    final barColor = _paused ? AppPalette.inkFaint : accentColor;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _paused ? AppPalette.warning : AppPalette.danger,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatDurationMs(_elapsedMs),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: AppPalette.ink,
                height: 1.1,
                letterSpacing: -0.4,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _paused ? '已暂停 · 点击“继续”接着录' : '正在录音 · 点击“完成”结束并试听',
          style: AppText.caption.copyWith(
            color: _paused ? AppPalette.warning : AppPalette.danger,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 52,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final level in _levels)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 110),
                  width: 5,
                  height: 6 + (_paused ? 2 : level * 42),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: barColor.withValues(
                      alpha: _paused ? 0.4 : 0.35 + level * 0.65,
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: '取消',
                icon: LucideIcons.x,
                expand: true,
                compact: true,
                foreground: AppPalette.danger,
                onTap: _starting ? null : _cancelRecording,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SecondaryButton(
                label: _paused ? '继续' : '暂停',
                icon: _paused ? LucideIcons.play : LucideIcons.pause,
                expand: true,
                compact: true,
                onTap: _starting ? null : _togglePause,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: PrimaryButton(
                label: _starting ? '处理中…' : '完成',
                icon: LucideIcons.check,
                expand: true,
                compact: true,
                loading: _starting,
                onTap: _stopRecording,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _buildUploader() {
    const accentColor = AppPalette.brandDeep;
    return GlassWell(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: const Icon(LucideIcons.upload, size: 24, color: accentColor),
          ),
          const SizedBox(height: 12),
          Text(
            _purpose.uploadTitle,
            style: AppText.h3,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          const Text(
            '支持 mp3 / m4a / wav / aac / ogg / webm\n单个文件不超过 25MB，时长不超过 15 分钟',
            style: AppText.caption,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: _picking ? '正在读取并解析音频…' : '选择音频文件',
            icon: LucideIcons.folderOpen,
            expand: false,
            loading: _picking,
            onTap: _pickUpload,
          ),
        ],
      ),
    );
  }

  Widget _buildAssetPreview(AudioAsset asset, bool locked) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassWell(
          padding: const EdgeInsets.all(12),
          child: AudioPlayerBar(
            player: _player,
            label: asset.sourceType == AudioSourceType.recorded
                ? '我的录音'
                : '已上传音频',
            subtitle: asset.ext.toUpperCase(),
            fallbackDurationMs: asset.durationMs,
            onPlaybackError: (message) {
              if (mounted) showAppToast(context, message, warning: true);
            },
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            TagPill(
              label: '时长 ${formatDurationMs(asset.durationMs)}',
              icon: LucideIcons.clock,
            ),
            TagPill(
              label: formatBytes(asset.sizeBytes),
              icon: LucideIcons.fileText,
            ),
            TagPill(
              label: asset.sourceType.label,
              icon: asset.sourceType == AudioSourceType.recorded
                  ? LucideIcons.mic
                  : LucideIcons.upload,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: _mode == 0 ? '重录一段' : '重新选择文件',
                icon: _mode == 0
                    ? LucideIcons.refreshCw
                    : LucideIcons.folderOpen,
                expand: true,
                enabled: !locked && !_busyCapture,
                onTap: _mode == 0 ? _discardAsset : _pickUpload,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _mode == 0
              ? '点击“重录一段”会清除当前录音并回到录音界面（不会自动开始）。'
              : '点击“重新选择文件”可更换音频；取消选择会保留当前音频。',
          style: AppText.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
