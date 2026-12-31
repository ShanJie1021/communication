import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/home_shell.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_background.dart';
import '../../../core/ui/app_tab_bar.dart';
import '../../../core/ui/buttons.dart';
import '../../../core/ui/feedback.dart';
import '../../../core/ui/inputs.dart';
import '../../../core/ui/page.dart';
import '../../../core/ui/pills.dart';
import '../../../core/ui/section_card.dart';
import '../../../core/ui/segmented_tabs.dart';
import '../../analysis/data/asr/local_model.dart';
import '../../analysis/data/asr/voxnexus_local_asr.dart';
import '../../practice/application/practice_providers.dart';
import '../../scenarios/data/scenario_package_service.dart';
import '../application/maintenance_service.dart';
import '../application/settings_providers.dart';
import '../domain/ai_config.dart';

/// 设置页：AI 分析通道配置、场景包导入导出、本地数据清理与实时语音入口。
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final TextEditingController _baseUrl = TextEditingController();
  final TextEditingController _apiKey = TextEditingController();
  final TextEditingController _model = TextEditingController();
  final TextEditingController _asrModel = TextEditingController();
  final TextEditingController _asrBaseUrl = TextEditingController();
  final TextEditingController _asrApiKey = TextEditingController();
  final TextEditingController _textModel = TextEditingController();

  AnalysisChannel _channel = AnalysisChannel.mock;
  AiProvider _provider = AiProvider.openaiCompatible;
  AsrSource _asrSource = AsrSource.builtIn;
  double _temperature = AiConfig.defaults.temperature;

  LocalModelProbe? _modelProbe;
  bool _probingModel = true;
  String? _modelProbeError;

  bool _obscureKey = true;
  bool _obscureAsrKey = true;
  bool _initialized = false;
  bool _applying = false;
  bool _dirty = false;
  bool _saving = false;
  String? _busy;
  AiConfig _loadedConfig = AiConfig.defaults;

  static const int _maxPackBytes = 5 * 1024 * 1024;

  @override
  void initState() {
    super.initState();
    for (final c in [
      _baseUrl,
      _apiKey,
      _model,
      _asrModel,
      _asrBaseUrl,
      _asrApiKey,
      _textModel,
    ]) {
      c.addListener(_markDirty);
    }
    _loadConfig();
    _probeModel();
  }

  Future<void> _probeModel() async {
    try {
      final probe = await VoxNexusLocalAsr.instance.probe();
      if (!mounted) return;
      setState(() {
        _modelProbe = probe;
        _modelProbeError = null;
        _probingModel = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _modelProbe = null;
        _modelProbeError = '$e';
        _probingModel = false;
      });
    }
  }

  /// 保存前确认内置模型确实打进了当前包；返回 null 表示可用。
  Future<String?> _builtInModelError() async {
    var loaded = _modelProbe;
    if (loaded == null) {
      try {
        loaded = await VoxNexusLocalAsr.instance.probe();
      } catch (e) {
        return '无法检查内置模型：$e';
      }
      final probe = loaded;
      if (mounted) {
        setState(() {
          _modelProbe = probe;
          _modelProbeError = null;
          _probingModel = false;
        });
      }
    }
    return loaded.isAvailable ? null : loaded.unavailableReason;
  }

  @override
  void dispose() {
    for (final c in [
      _baseUrl,
      _apiKey,
      _model,
      _asrModel,
      _asrBaseUrl,
      _asrApiKey,
      _textModel,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _markDirty() {
    if (_applying || !_initialized || _dirty) return;
    setState(() => _dirty = true);
  }

  void _applyConfig(AiConfig config) {
    _applying = true;
    _baseUrl.text = config.baseUrl;
    _apiKey.text = config.apiKey;
    _model.text = config.model;
    _asrModel.text = config.asrModel;
    _asrBaseUrl.text = config.asrBaseUrl;
    _asrApiKey.text = config.asrApiKey;
    _textModel.text = config.textModel;
    _applying = false;
    _channel = config.channel;
    _provider = config.provider;
    _asrSource = config.asrSource;
    _temperature = config.temperature.clamp(0.0, 1.5);
  }

  Future<void> _loadConfig() async {
    try {
      final config = await ref.read(settingsRepositoryProvider).loadAiConfig();
      if (!mounted) return;
      setState(() {
        _loadedConfig = config;
        _applyConfig(config);
        _initialized = true;
        _dirty = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadedConfig = AiConfig.defaults;
        _applyConfig(AiConfig.defaults);
        _initialized = true;
        _dirty = false;
      });
      showAppToast(context, '读取 AI 配置失败，已显示默认值：$e', error: true);
    }
  }

  AiConfig _buildConfig() {
    return AiConfig(
      channel: _channel,
      provider: _provider,
      baseUrl: _baseUrl.text.trim(),
      apiKey: _apiKey.text.trim(),
      model: _model.text.trim(),
      asrSource: _asrSource,
      asrModel: _asrModel.text.trim(),
      asrBaseUrl: _asrBaseUrl.text.trim(),
      asrApiKey: _asrApiKey.text.trim(),
      textModel: _textModel.text.trim(),
      temperature: _temperature,
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    final config = _buildConfig();
    final error = config.validate();
    if (error != null) {
      showAppToast(context, error, error: true);
      return;
    }
    if (config.channel == AnalysisChannel.twoStage &&
        config.asrSource == AsrSource.builtIn) {
      final modelError = await _builtInModelError();
      if (!mounted) return;
      if (modelError != null) {
        showAppToast(context, modelError, error: true);
        return;
      }
    }
    setState(() => _saving = true);
    try {
      await ref.read(settingsRepositoryProvider).saveAiConfig(config);
      if (!mounted) return;
      setState(() {
        _loadedConfig = config;
        _dirty = false;
      });
      showAppToast(context, 'AI 配置已保存，下次分析生效');
    } catch (e) {
      if (mounted) showAppToast(context, '保存失败：$e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _resetDefaults() async {
    if (_saving) return;
    final ok = await showConfirmDialog(
      context,
      title: '恢复默认 AI 配置？',
      message: '将回到 Mock 演示通道，并清空已填写的 Base URL、密钥与模型名，保存后立即生效。',
      confirmLabel: '恢复默认',
    );
    if (!ok || !mounted) return;
    setState(() => _saving = true);
    try {
      const defaults = AiConfig.defaults;
      await ref.read(settingsRepositoryProvider).saveAiConfig(defaults);
      if (!mounted) return;
      setState(() {
        _loadedConfig = defaults;
        _applyConfig(defaults);
        _dirty = false;
      });
      showAppToast(context, '已恢复默认配置（Mock 演示）');
    } catch (e) {
      if (mounted) showAppToast(context, '恢复默认失败：$e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  bool _isLegacyField(String value, String legacyDefault) {
    final v = value.trim();
    return v.isEmpty || v == legacyDefault;
  }

  void _onProviderChanged(int index) {
    final next = AiProvider.values[index];
    if (next == _provider) return;
    final previous = _provider;
    setState(() {
      if (_isLegacyField(_baseUrl.text, previous.defaultBaseUrl)) {
        _baseUrl.text = next.defaultBaseUrl;
      }
      if (_isLegacyField(_model.text, previous.defaultModel)) {
        _model.text = next.defaultModel;
      }
      _provider = next;
      // 两段式仅支持 OpenAI 兼容接口，切到 Gemini 时自动改用多模态直连。
      if (next == AiProvider.gemini && _channel == AnalysisChannel.twoStage) {
        _channel = AnalysisChannel.direct;
      }
      // 文本字段沿用默认值时上面的赋值会触发 _markDirty；手动改过地址 / 模型时
      // 文本不会变化，需要在这里显式标记未保存。
      _dirty = true;
    });
  }

  void _onAsrSourceChanged(int index) {
    final next = AsrSource.values[index];
    if (next == _asrSource) return;
    setState(() {
      _asrSource = next;
      _dirty = true;
    });
  }

  void _onChannelChanged(int index) {
    final next = AnalysisChannel.values[index];
    if (next == _channel) return;
    var switchedProvider = false;
    setState(() {
      _channel = next;
      if (next == AnalysisChannel.twoStage && _provider == AiProvider.gemini) {
        final previous = _provider;
        if (_isLegacyField(_baseUrl.text, previous.defaultBaseUrl)) {
          _baseUrl.text = AiProvider.openaiCompatible.defaultBaseUrl;
        }
        if (_isLegacyField(_model.text, previous.defaultModel)) {
          _model.text = AiProvider.openaiCompatible.defaultModel;
        }
        _provider = AiProvider.openaiCompatible;
        switchedProvider = true;
      }
      _dirty = true;
    });
    if (switchedProvider) {
      showAppToast(context, '两段式仅支持 OpenAI 兼容接口，已切换供应商', info: true);
    }
  }

  Future<void> _exportPack() async {
    if (_busy != null) return;
    setState(() => _busy = 'export');
    try {
      final rows = await ref.read(databaseProvider).getAllScenarios();
      final json = ref.read(scenarioPackageServiceProvider).exportPack(rows);
      final fileName =
          'communication-scenarios-${DateFormat('yyyyMMdd-HHmm').format(DateTime.now())}.json';
      final uri = await FilePicker.saveFile(
        dialogTitle: '导出场景包',
        fileName: fileName,
        bytes: Uint8List.fromList(utf8.encode(json)),
        mimeType: ScenarioPackageService.mimeType,
      );
      if (!mounted) return;
      if (uri != null) {
        showAppToast(context, '已导出 ${rows.length} 个场景');
      }
    } catch (e) {
      if (mounted) showAppToast(context, '导出失败：$e', error: true);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _importPack() async {
    if (_busy != null) return;
    setState(() => _busy = 'import');
    try {
      final file = await FilePicker.pickFile(
        dialogTitle: '选择场景包（JSON）',
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.length > _maxPackBytes) {
        if (mounted) {
          await showMessageDialog(
            context,
            title: '导入失败',
            message: '场景包文件过大（超过 5 MB），请确认选择了正确的 JSON 文件。',
          );
        }
        return;
      }
      String text;
      try {
        text = utf8.decode(bytes);
      } on FormatException {
        if (mounted) {
          await showMessageDialog(
            context,
            title: '导入失败',
            message: '文件不是有效的 UTF-8 文本，无法作为场景包导入。',
          );
        }
        return;
      }
      final result = await ref
          .read(scenarioPackageServiceProvider)
          .importPack(text);
      if (!mounted) return;
      final lines = <String>[result.summary];
      if (result.warnings.isNotEmpty) {
        lines.add('');
        lines.add('提示：');
        lines.addAll(result.warnings.map((w) => '· $w'));
      }
      await showMessageDialog(
        context,
        title: '导入完成',
        message: lines.join('\n'),
      );
    } on ScenarioPackException catch (e) {
      if (mounted) {
        await showMessageDialog(context, title: '导入失败', message: e.message);
      }
    } catch (e) {
      if (mounted) showAppToast(context, '导入失败：$e', error: true);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _clearAudio() async {
    if (_busy != null) return;
    final ok = await showConfirmDialog(
      context,
      title: '仅清理音频？',
      message: '将删除全部记录的原始录音与上传文件，文字报告、转写稿与历史记录会保留，且无法恢复音频。',
      confirmLabel: '清理音频',
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = 'audio');
    try {
      final count = await ref.read(maintenanceServiceProvider).clearAudioOnly();
      ref.invalidate(sessionAudioProvider);
      if (mounted) {
        showAppToast(
          context,
          count == 0 ? '没有可清理的音频' : '已清理 $count 段音频，文字报告仍保留',
        );
      }
    } catch (e) {
      if (mounted) showAppToast(context, '清理音频失败：$e', error: true);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _clearAll() async {
    if (_busy != null) return;
    final ok = await showConfirmDialog(
      context,
      title: '清空全部本地数据？',
      message: '将删除所有场景、复盘与预训练记录、分析报告、音频与 AI 配置，并恢复为 5 个官方预置场景。此操作无法撤销。',
      confirmLabel: '清空全部数据',
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = 'all');
    try {
      await ref.read(maintenanceServiceProvider).clearAllData();
      ref.invalidate(sessionAudioProvider);
      final config = await ref.read(settingsRepositoryProvider).loadAiConfig();
      if (!mounted) return;
      setState(() {
        _loadedConfig = config;
        _applyConfig(config);
        _dirty = false;
      });
      showAppToast(context, '已清空全部数据，并恢复预置场景与默认配置');
    } catch (e) {
      if (mounted) showAppToast(context, '清空数据失败：$e', error: true);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<AiConfig>>(aiConfigProvider, (previous, next) {
      final config = next.value;
      if (config == null || !_initialized || _dirty) return;
      if (jsonEncode(config.toJson()) == jsonEncode(_loadedConfig.toJson())) {
        return;
      }
      setState(() {
        _loadedConfig = config;
        _applyConfig(config);
      });
    });

    final onSelectTab = TabSwitchScope.maybeOf(context)?.onSelect ?? (int _) {};

    return GlassScaffold(
      background: const AppBackground(),
      appBar: GlassAppBar(
        // 滚动后内容穿过标题栏时，显示库自带的磨砂遮罩与细分隔线，避免正文与标题重叠。
        surfaceStyle: GlassAppBarSurfaceStyle.fullBlur,
        centerTitle: false,
        title: const Text('设置', style: AppText.navTitle),
      ),
      bottomBar: buildAppTabBar(context, 2, onSelectTab),
      body: PageScroll(
        maxWidth: 840,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildAiCard(),
            const AppGap(16),
            _buildPackCard(),
            const AppGap(16),
            _buildRealtimeCard(),
            const AppGap(16),
            _buildPrivacyCard(),
            const AppGap(16),
            _buildAboutCard(),
          ],
        ),
      ),
    );
  }

  Widget _hintBox({
    required IconData icon,
    required String text,
    Color color = AppPalette.inkSoft,
  }) {
    final neutral = color == AppPalette.inkSoft;
    return GlassWell(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      radius: 12,
      tint: neutral ? null : color,
      borderColor: neutral ? null : color.withValues(alpha: 0.18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 15, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppText.caption.copyWith(
                color: neutral ? AppPalette.inkSoft : color,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocalModelStatus() {
    final probe = _modelProbe;
    if (_probingModel) {
      return _hintBox(
        icon: LucideIcons.hardDrive,
        text: '正在检查 App 内置的 VoxNexus 模型…',
      );
    }
    if (_modelProbeError != null) {
      return _hintBox(
        icon: LucideIcons.info,
        text: '检查内置模型失败：$_modelProbeError',
        color: AppPalette.warning,
      );
    }
    if (probe == null) {
      return _hintBox(
        icon: LucideIcons.info,
        text: '无法获取内置模型状态，请重新打开设置页再试。',
        color: AppPalette.warning,
      );
    }
    final info = probe.info;
    if (info != null) {
      return _hintBox(
        icon: LucideIcons.hardDrive,
        text:
            '内置模型已就绪：使用 ${info.label}（assets/asr/voxnexus/${info.folder}/，Powered by VoxNexus）。'
            '首次转写会在本机加载模型，可能需要数秒到十几秒，请耐心等待。',
        color: AppPalette.success,
      );
    }
    return _hintBox(
      icon: LucideIcons.info,
      text: probe.unavailableReason,
      color: AppPalette.warning,
    );
  }

  Widget _buildAiCard() {
    final isMock = _channel == AnalysisChannel.mock;
    final isTwoStage = _channel == AnalysisChannel.twoStage;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: 'AI 分析通道',
            subtitle: '默认使用 Mock 演示，无需密钥即可完整体验流程',
            icon: LucideIcons.bot,
            trailing: _dirty
                ? const TagPill(
                    label: '有未保存的修改',
                    color: AppPalette.warning,
                    dense: true,
                  )
                : null,
          ),
          const AppGap(16),
          SegmentedTabs(
            items: const [
              SegmentItem(label: 'Mock 演示', icon: LucideIcons.flaskConical),
              SegmentItem(label: '多模态直连', icon: LucideIcons.sparkles),
              SegmentItem(label: '两段式', icon: LucideIcons.blocks),
            ],
            selectedIndex: _channel.index,
            onChanged: _onChannelChanged,
          ),
          const AppGap(10),
          Text(
            _channel.description,
            style: AppText.caption.copyWith(height: 1.55),
          ),
          if (isMock) ...[
            const AppGap(16),
            _hintBox(
              icon: LucideIcons.flaskConical,
              text: 'Mock 模式无需填写任何密钥，离线生成结构完整的样例分析用于界面联调。切换到真实通道后，再填写接口地址、临时密钥与模型名称。',
              color: AppPalette.brandDeep,
            ),
          ] else ...[
            const AppGap(16),
            const FieldLabel(label: '接口供应商'),
            SegmentedTabs(
              items: const [
                SegmentItem(label: 'OpenAI 兼容', icon: LucideIcons.server),
                SegmentItem(label: 'Gemini', icon: LucideIcons.sparkles),
              ],
              selectedIndex: _provider.index,
              onChanged: _onProviderChanged,
            ),
            const AppGap(16),
            FieldLabel(
              label: 'API Base URL',
              hint: _channel == AnalysisChannel.twoStage ? '同时用于文本模型' : null,
            ),
            AppTextField(
              controller: _baseUrl,
              hint: _provider.defaultBaseUrl,
              keyboardType: TextInputType.url,
              prefixIcon: LucideIcons.server,
            ),
            const AppGap(6),
            Text(
              '填写与所选供应商匹配的接口地址（通常以 /v1 结尾）；若使用自建网关或反向代理，请填其完整地址。',
              style: AppText.caption.copyWith(height: 1.5),
            ),
            const AppGap(16),
            const FieldLabel(label: '临时 API Key', hint: '仅保存在本机数据库'),
            AppTextField(
              controller: _apiKey,
              hint: 'sk-…',
              obscureText: _obscureKey,
              prefixIcon: LucideIcons.keyRound,
              suffix: IconButton(
                tooltip: _obscureKey ? '显示密钥' : '隐藏密钥',
                onPressed: () => setState(() => _obscureKey = !_obscureKey),
                icon: Icon(
                  _obscureKey ? LucideIcons.eye : LucideIcons.eyeOff,
                  size: 18,
                  color: AppPalette.inkFaint,
                ),
              ),
            ),
            const AppGap(16),
            const FieldLabel(label: '模型名称', hint: '只填模型 ID，不要粘贴整条命令'),
            AppTextField(
              controller: _model,
              hint: _provider.defaultModel,
              prefixIcon: LucideIcons.cpu,
            ),
            const AppGap(16),
            FieldLabel(
              label: '采样温度',
              hint: '越低越稳定，越高越发散',
              trailing: TagPill(
                label: _temperature.toStringAsFixed(1),
                dense: true,
              ),
            ),
            GlassSlider(
              value: _temperature.clamp(0.0, 1.5),
              min: 0,
              max: 1.5,
              divisions: 15,
              label: _temperature.toStringAsFixed(1),
              activeColor: AppPalette.brand,
              inactiveColor: AppPalette.line,
              thumbColor: AppPalette.brand,
              trackHeight: 5,
              thumbRadius: 11,
              glowColor: Colors.transparent,
              onChanged: (v) => setState(() {
                _temperature = v.clamp(0.0, 1.5);
                _dirty = true;
              }),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('0.0 严谨', style: AppText.caption),
                  Text('1.5 发散', style: AppText.caption),
                ],
              ),
            ),
            if (isTwoStage) ...[
              const AppGap(18),
              const Divider(height: 1, color: AppPalette.line),
              const AppGap(16),
              Row(
                children: [
                  const Icon(
                    LucideIcons.audioLines,
                    size: 16,
                    color: AppPalette.brandDeep,
                  ),
                  const SizedBox(width: 6),
                  Text('第一段：语音转写（ASR）', style: AppText.h3),
                ],
              ),
              const AppGap(12),
              const FieldLabel(label: '转写方式'),
              SegmentedTabs(
                items: const [
                  SegmentItem(label: '内置 VoxNexus', icon: LucideIcons.mic),
                  SegmentItem(label: '远程 ASR 接口', icon: LucideIcons.server),
                ],
                selectedIndex: _asrSource.index,
                onChanged: _onAsrSourceChanged,
              ),
              const AppGap(10),
              Text(
                _asrSource.description,
                style: AppText.caption.copyWith(height: 1.55),
              ),
              const AppGap(12),
              if (_asrSource == AsrSource.builtIn) ...[
                _buildLocalModelStatus(),
                const AppGap(12),
                _hintBox(
                  icon: LucideIcons.lock,
                  text:
                      '内置模型随 App 一起运行，音频只在当前设备内转写，不会发送给 ASR 服务；'
                      '随后只把转写稿与声学摘要发给上方配置的 LLM 接口。如需更换模型，可按 README 放入 '
                      'assets/asr/voxnexus/offline/、offline-int8/（或 int8/）后重新构建。',
                ),
              ] else ...[
                const FieldLabel(label: 'ASR 模型名称', hint: '远程必填'),
                AppTextField(
                  controller: _asrModel,
                  hint: 'whisper-1 或 VoxNexus-ASR-zh-28M-v1',
                  prefixIcon: LucideIcons.mic,
                ),
                const AppGap(16),
                const FieldLabel(label: 'ASR Base URL', hint: '选填，留空复用上方地址'),
                AppTextField(
                  controller: _asrBaseUrl,
                  hint: '留空复用上方；本机侧车填 http://127.0.0.1:8765/v1',
                  keyboardType: TextInputType.url,
                  prefixIcon: LucideIcons.server,
                ),
                const AppGap(16),
                const FieldLabel(label: 'ASR API Key', hint: '选填，留空复用上方密钥'),
                AppTextField(
                  controller: _asrApiKey,
                  hint: '留空则复用主 API Key',
                  obscureText: _obscureAsrKey,
                  prefixIcon: LucideIcons.keyRound,
                  suffix: IconButton(
                    tooltip: _obscureAsrKey ? '显示密钥' : '隐藏密钥',
                    onPressed: () =>
                        setState(() => _obscureAsrKey = !_obscureAsrKey),
                    icon: Icon(
                      _obscureAsrKey ? LucideIcons.eye : LucideIcons.eyeOff,
                      size: 18,
                      color: AppPalette.inkFaint,
                    ),
                  ),
                ),
                const AppGap(12),
                _hintBox(
                  icon: LucideIcons.hardDrive,
                  text:
                      '远程 ASR 调用 OpenAI 兼容的 /audio/transcriptions 接口。也可以指向本机侧车：'
                      '先运行 python tool/asr_server.py，再填 ASR 模型 VoxNexus-ASR-zh-28M-v1、'
                      'ASR Base URL http://127.0.0.1:8765/v1，ASR API Key 填任意非空字符串（如 local）。'
                      '第二段文本评估仍需可用的 LLM 接口。',
                ),
              ],
              const AppGap(18),
              const Divider(height: 1, color: AppPalette.line),
              const AppGap(16),
              Row(
                children: [
                  const Icon(
                    LucideIcons.fileText,
                    size: 16,
                    color: AppPalette.brandDeep,
                  ),
                  const SizedBox(width: 6),
                  Text('第二段：文本评估（LLM）', style: AppText.h3),
                ],
              ),
              const AppGap(12),
              const FieldLabel(label: '文本模型名称', hint: '选填，留空复用上方模型'),
              AppTextField(
                controller: _textModel,
                hint: '留空则复用模型名称（如 gpt-4o-mini）',
                prefixIcon: LucideIcons.cpu,
              ),
              const AppGap(12),
              _hintBox(
                icon: LucideIcons.info,
                text: '两段式仅支持 OpenAI 兼容接口：第一段由内置模型（或远程 ASR 接口）转写，第二段把转写稿与声学摘要交给文本模型评估。',
              ),
            ],
            const AppGap(12),
            _hintBox(
              icon: LucideIcons.lock,
              text: '密钥仅保存在本机数据库，不会上传到除你所配置的接口以外的任何服务；在“数据与隐私”中清空全部数据会同时移除密钥。',
              color: AppPalette.success,
            ),
          ],
          const AppGap(18),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: _saving ? '保存中…' : '保存配置',
                  icon: LucideIcons.save,
                  loading: _saving,
                  onTap: _save,
                ),
              ),
              const SizedBox(width: 10),
              SecondaryButton(
                label: '恢复默认',
                icon: LucideIcons.rotateCcw,
                onTap: _saving ? null : _resetDefaults,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPackCard() {
    final exporting = _busy == 'export';
    final importing = _busy == 'import';
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '场景包',
            subtitle: '把全部场景备份为 JSON，或导入他人分享的场景包',
            icon: LucideIcons.package,
          ),
          const AppGap(16),
          Text(
            '导出内容包含场景的基本信息、考核维度、Prompt 模板、引导题目与实时语音提示词，不包含复盘记录与密钥。导入时：同名预置场景会作为自定义副本导入，不会覆盖官方内容；自定义场景按 code 更新。',
            style: AppText.bodySoft.copyWith(fontSize: 13.5),
          ),
          const AppGap(16),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: exporting ? '导出中…' : '导出场景包',
                  icon: LucideIcons.download,
                  expand: true,
                  onTap: _busy == null ? _exportPack : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SecondaryButton(
                  label: importing ? '导入中…' : '导入场景包',
                  icon: LucideIcons.fileUp,
                  expand: true,
                  onTap: _busy == null ? _importPack : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRealtimeCard() {
    return SectionCard(
      onTap: () => context.push('/realtime'),
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppPalette.ink.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              LucideIcons.audioLines,
              size: 18,
              color: AppPalette.inkSoft,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('实时语音预训练', style: AppText.h3),
                    const SizedBox(width: 8),
                    const TagPill(label: '预留能力', dense: true),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '界面与接口骨架已就绪，当前版本尚未接入实时语音引擎，点击查看说明。',
                  style: AppText.caption.copyWith(height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            LucideIcons.chevronRight,
            size: 18,
            color: AppPalette.inkFaint,
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyCard() {
    final clearingAudio = _busy == 'audio';
    final clearingAll = _busy == 'all';
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '数据与隐私',
            subtitle: '所有场景、复盘与预训练记录、音频默认只保存在本机',
            icon: LucideIcons.shieldCheck,
          ),
          const AppGap(16),
          Text(
            '“仅清理音频”会删除原始录音与上传文件，释放存储空间，文字报告、转写稿和历史记录保持可用，只是无法再回放原音频。',
            style: AppText.bodySoft.copyWith(fontSize: 13.5),
          ),
          const AppGap(12),
          SecondaryButton(
            label: clearingAudio ? '正在清理音频…' : '仅清理音频（保留文字报告）',
            icon: LucideIcons.eraser,
            expand: true,
            compact: true,
            onTap: _busy == null ? _clearAudio : null,
          ),
          const AppGap(10),
          SecondaryButton(
            label: clearingAll ? '正在清空全部数据…' : '清空全部数据',
            icon: LucideIcons.trash2,
            expand: true,
            compact: true,
            foreground: AppPalette.danger,
            iconColor: AppPalette.danger,
            onTap: _busy == null ? _clearAll : null,
          ),
          const AppGap(12),
          Text(
            '“清空全部数据”会删除自定义场景、全部记录、分析版本、音频与 AI 配置，并把 5 个官方预置场景恢复到初始状态。',
            style: AppText.caption.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(title: '关于', icon: LucideIcons.info),
          const AppGap(16),
          _aboutRow('应用名称', '沟通复盘'),
          const Divider(height: 22, color: AppPalette.line),
          _aboutRow('产品定位', '复盘 · 预训练'),
          const Divider(height: 22, color: AppPalette.line),
          _aboutRow('版本', 'v1.0.0'),
          const Divider(height: 22, color: AppPalette.line),
          _aboutRow('数据存储', '仅保存在本机，可一键清空'),
          const Divider(height: 22, color: AppPalette.line),
          _aboutRow('内置语音转写', 'Powered by VoxNexus'),
          const AppGap(12),
          const Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              TagPill(label: 'Apple 液态玻璃', icon: LucideIcons.sparkles),
              TagPill(label: 'Android / iOS', icon: LucideIcons.badgeCheck),
              TagPill(label: '本地优先存储', icon: LucideIcons.hardDrive),
              TagPill(label: 'AI 可选 Mock', icon: LucideIcons.flaskConical),
              TagPill(label: '离线语音转写', icon: LucideIcons.mic),
            ],
          ),
          const AppGap(12),
          Text(
            '沟通复盘是一款“复盘 · 预训练”工具：回放真实发生过的沟通，或为重要沟通提前预演，按场景考核维度获得结构化反馈。实时语音预训练为预留能力，将在后续版本接入。',
            style: AppText.caption.copyWith(height: 1.55),
          ),
        ],
      ),
    );
  }

  Widget _aboutRow(String label, String value) {
    return Row(
      children: [
        Text(label, style: AppText.caption),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppText.body.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}
