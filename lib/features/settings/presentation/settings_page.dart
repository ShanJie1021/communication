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

part 'settings_page_parts/ai_logic.dart';
part 'settings_page_parts/actions.dart';
part 'settings_page_parts/ai_card.dart';
part 'settings_page_parts/other_cards.dart';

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

  AnalysisChannel _channel = AiConfig.defaults.channel;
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

  /// 拆到 part 文件里的扩展无法直接调用受保护的 [State.setState]，统一走这里。
  void _setState(VoidCallback fn) => setState(fn);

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
}
