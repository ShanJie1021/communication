part of '../settings_page.dart';

// AI 配置的状态读取、保存前校验、未保存标记与供应商 / 通道切换逻辑。

extension _SettingsAiLogic on _SettingsPageState {
  Future<void> _probeModel() async {
    try {
      final probe = await VoxNexusLocalAsr.instance.probe();
      if (!mounted) return;
      _setState(() {
        _modelProbe = probe;
        _modelProbeError = null;
        _probingModel = false;
      });
    } catch (e) {
      if (!mounted) return;
      _setState(() {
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
        _setState(() {
          _modelProbe = probe;
          _modelProbeError = null;
          _probingModel = false;
        });
      }
    }
    return loaded.isAvailable ? null : loaded.unavailableReason;
  }

  void _markDirty() {
    if (_applying || !_initialized || _dirty) return;
    _setState(() => _dirty = true);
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
      _setState(() {
        _loadedConfig = config;
        _applyConfig(config);
        _initialized = true;
        _dirty = false;
      });
    } catch (e) {
      if (!mounted) return;
      _setState(() {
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
    _setState(() => _saving = true);
    try {
      await ref.read(settingsRepositoryProvider).saveAiConfig(config);
      if (!mounted) return;
      _setState(() {
        _loadedConfig = config;
        _dirty = false;
      });
      showAppToast(context, 'AI 配置已保存，下次分析生效');
    } catch (e) {
      if (mounted) showAppToast(context, '保存失败：$e', error: true);
    } finally {
      if (mounted) _setState(() => _saving = false);
    }
  }

  Future<void> _resetDefaults() async {
    if (_saving) return;
    final ok = await showConfirmDialog(
      context,
      title: '恢复默认 AI 配置？',
      message: '将恢复为默认配置（两段式 ASR + LLM、OpenAI 兼容接口），并清空已填写的 Base URL、模型、密钥，保存后立即生效。',
      confirmLabel: '恢复默认',
    );
    if (!ok || !mounted) return;
    _setState(() => _saving = true);
    try {
      const defaults = AiConfig.defaults;
      await ref.read(settingsRepositoryProvider).saveAiConfig(defaults);
      if (!mounted) return;
      _setState(() {
        _loadedConfig = defaults;
        _applyConfig(defaults);
        _dirty = false;
      });
      showAppToast(context, '已恢复默认配置');
    } catch (e) {
      if (mounted) showAppToast(context, '恢复默认失败：$e', error: true);
    } finally {
      if (mounted) _setState(() => _saving = false);
    }
  }

  void _onProviderChanged(int index) {
    final next = AiProvider.values[index];
    if (next == _provider) return;
    _setState(() {
      _provider = next;
      // 两段式仅支持 OpenAI 兼容接口，切到 Gemini 时自动改用多模态直连。
      if (next == AiProvider.gemini && _channel == AnalysisChannel.twoStage) {
        _channel = AnalysisChannel.direct;
      }
      // 地址与模型完全由用户填写：切换供应商不改写已填内容，也不预填任何默认值。
      _dirty = true;
    });
  }

  void _onAsrSourceChanged(int index) {
    final next = AsrSource.values[index];
    if (next == _asrSource) return;
    _setState(() {
      _asrSource = next;
      _dirty = true;
    });
  }

  void _onChannelChanged(int index) {
    final next = AnalysisChannel.values[index];
    if (next == _channel) return;
    var switchedProvider = false;
    _setState(() {
      _channel = next;
      if (next == AnalysisChannel.twoStage && _provider == AiProvider.gemini) {
        // 只切换供应商，不改写用户已填（或尚未填写）的地址与模型。
        _provider = AiProvider.openaiCompatible;
        switchedProvider = true;
      }
      _dirty = true;
    });
    if (switchedProvider) {
      showAppToast(context, '两段式仅支持 OpenAI 兼容接口，已切换供应商', info: true);
    }
  }
}
