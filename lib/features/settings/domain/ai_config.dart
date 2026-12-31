import 'dart:convert';

/// 分析通道（均为真实模型调用）：
/// - [direct]：原生多模态 LLM 直传音频（OpenAI 兼容 / Gemini）。
/// - [twoStage]：两段式 ASR 转写 + 文本 LLM 评估（OpenAI 兼容），默认通道。
enum AnalysisChannel {
  direct,
  twoStage;

  String get wire => name;

  String get label => switch (this) {
    AnalysisChannel.direct => '多模态直连',
    AnalysisChannel.twoStage => '两段式 ASR + LLM',
  };

  String get description => switch (this) {
    AnalysisChannel.direct => '把音频与拼装后的 Prompt 一次性发送给多模态模型。',
    AnalysisChannel.twoStage =>
      '先用 App 内置 VoxNexus 模型（或远程 ASR 接口）转写，再把转写稿与声学摘要交给文本模型评估。',
  };

  /// 旧版本保存的 `mock` 通道或未知值统一回落到默认的两段式通道。
  static AnalysisChannel parse(String? value) {
    return AnalysisChannel.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AnalysisChannel.twoStage,
    );
  }
}

/// 两段式第一段语音转写的来源。
/// - [builtIn]：App 内置 VoxNexus 模型，音频只在本机设备内处理。
/// - [remote]：OpenAI 兼容的 /audio/transcriptions 远程 ASR 接口。
enum AsrSource {
  builtIn,
  remote;

  String get wire => name;

  String get label => switch (this) {
    AsrSource.builtIn => '内置 VoxNexus',
    AsrSource.remote => '远程 ASR 接口',
  };

  String get description => switch (this) {
    AsrSource.builtIn => '使用 App 自带的 VoxNexus 模型转写，不需要 ASR 地址、Key 或模型名。',
    AsrSource.remote => '调用任意 OpenAI 兼容的 /audio/transcriptions 接口（云端或自建服务）。',
  };

  static AsrSource parse(String? value) {
    return AsrSource.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AsrSource.builtIn,
    );
  }
}

enum AiProvider {
  openaiCompatible,
  gemini;

  String get wire => name;

  String get label => switch (this) {
    AiProvider.openaiCompatible => 'OpenAI 兼容接口',
    AiProvider.gemini => 'Gemini',
  };

  /// 输入框里的占位示例地址：仅作填写提示，不会作为默认值预填，也不会在切换供应商时自动写入。
  String get exampleBaseUrl => switch (this) {
    AiProvider.openaiCompatible => 'https://api.openai.com/v1',
    AiProvider.gemini => 'https://generativelanguage.googleapis.com/v1beta',
  };

  /// 输入框里的占位示例模型名：仅作填写提示，不会作为默认值预填。
  String get exampleModel => switch (this) {
    AiProvider.openaiCompatible => 'gpt-4o-mini',
    AiProvider.gemini => 'gemini-2.5-flash',
  };

  static AiProvider parse(String? value) {
    return AiProvider.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AiProvider.openaiCompatible,
    );
  }
}

/// AI 通道配置：通道、供应商、Base URL、Key、模型与温度。
///
/// 默认值全部留空（Base URL、模型、API Key、ASR 模型等），不预填任何供应商的地址或模型，
/// 由用户在设置页自行填写；未填完整时 [validate] 会拦截保存与分析。
class AiConfig {
  const AiConfig({
    this.channel = AnalysisChannel.twoStage,
    this.provider = AiProvider.openaiCompatible,
    this.baseUrl = '',
    this.apiKey = '',
    this.model = '',
    this.asrSource = AsrSource.builtIn,
    this.asrModel = '',
    this.asrBaseUrl = '',
    this.asrApiKey = '',
    this.textModel = '',
    this.temperature = 0.3,
  });

  final AnalysisChannel channel;
  final AiProvider provider;
  final String baseUrl;
  final String apiKey;
  final String model;

  /// 两段式第一段 ASR 的来源，默认使用 App 内置模型。
  final AsrSource asrSource;

  /// 远程 ASR 模型（OpenAI 兼容接口，如 whisper-1）；内置模型不使用该字段。
  final String asrModel;

  /// 远程 ASR 独立地址 / Key（留空则复用 [baseUrl] / [apiKey]）；内置模型不使用。
  final String asrBaseUrl;
  final String asrApiKey;

  /// 两段式第二段使用的文本模型（留空则复用 [model]）。
  final String textModel;

  final double temperature;

  static const AiConfig defaults = AiConfig();

  String get effectiveAsrBaseUrl =>
      asrBaseUrl.trim().isEmpty ? baseUrl.trim() : asrBaseUrl.trim();
  String get effectiveAsrKey =>
      asrApiKey.trim().isEmpty ? apiKey.trim() : asrApiKey.trim();
  String get effectiveTextModel =>
      textModel.trim().isEmpty ? model.trim() : textModel.trim();

  AiConfig copyWith({
    AnalysisChannel? channel,
    AiProvider? provider,
    String? baseUrl,
    String? apiKey,
    String? model,
    AsrSource? asrSource,
    String? asrModel,
    String? asrBaseUrl,
    String? asrApiKey,
    String? textModel,
    double? temperature,
  }) {
    return AiConfig(
      channel: channel ?? this.channel,
      provider: provider ?? this.provider,
      baseUrl: baseUrl ?? this.baseUrl,
      apiKey: apiKey ?? this.apiKey,
      model: model ?? this.model,
      asrSource: asrSource ?? this.asrSource,
      asrModel: asrModel ?? this.asrModel,
      asrBaseUrl: asrBaseUrl ?? this.asrBaseUrl,
      asrApiKey: asrApiKey ?? this.asrApiKey,
      textModel: textModel ?? this.textModel,
      temperature: temperature ?? this.temperature,
    );
  }

  Map<String, dynamic> toJson() => {
    'channel': channel.wire,
    'provider': provider.wire,
    'baseUrl': baseUrl,
    'apiKey': apiKey,
    'model': model,
    'asrSource': asrSource.wire,
    'asrModel': asrModel,
    'asrBaseUrl': asrBaseUrl,
    'asrApiKey': asrApiKey,
    'textModel': textModel,
    'temperature': temperature,
  };

  factory AiConfig.fromJson(Map<String, dynamic> json) {
    final asrModel = (json['asrModel'] ?? '').toString();
    final asrBaseUrl = (json['asrBaseUrl'] ?? '').toString();
    final asrApiKey = (json['asrApiKey'] ?? '').toString();
    // 旧版本没有 asrSource：只要改过 ASR 模型 / 地址 / Key，就仍按远程 ASR 处理，
    // 避免已配置本机侧车或云端 ASR 的用户升级后被切到内置模型。
    // 注：旧版本默认 asrModel 为 'whisper-1'，与空值一样视为“未改动”。
    final hasAsrSource =
        json['asrSource'] != null && json['asrSource'].toString().isNotEmpty;
    final legacyRemote =
        (asrModel.trim().isNotEmpty && asrModel.trim() != 'whisper-1') ||
        asrBaseUrl.trim().isNotEmpty ||
        asrApiKey.trim().isNotEmpty;
    final asrSource = hasAsrSource
        ? AsrSource.parse(json['asrSource'].toString())
        : (legacyRemote ? AsrSource.remote : AsrSource.builtIn);
    return AiConfig(
      channel: AnalysisChannel.parse(json['channel'] as String?),
      provider: AiProvider.parse(json['provider'] as String?),
      baseUrl: (json['baseUrl'] ?? AiConfig.defaults.baseUrl).toString(),
      apiKey: (json['apiKey'] ?? '').toString(),
      model: (json['model'] ?? AiConfig.defaults.model).toString(),
      asrSource: asrSource,
      asrModel: asrModel,
      asrBaseUrl: asrBaseUrl,
      asrApiKey: asrApiKey,
      textModel: (json['textModel'] ?? '').toString(),
      temperature: ((json['temperature'] as num?) ?? 0.3).toDouble().clamp(
        0.0,
        1.5,
      ),
    );
  }

  static AiConfig fromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return defaults;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return AiConfig.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {}
    return defaults;
  }

  /// 保存前 / 发起分析前的配置校验；返回 null 表示可用，否则为可直接展示的中文原因。
  String? validate() {
    if (baseUrl.trim().isEmpty) return '请填写 API Base URL（可指向代理网关）';
    final uri = Uri.tryParse(baseUrl.trim());
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return 'Base URL 格式不正确，例如 https://api.openai.com/v1';
    }
    if (apiKey.trim().isEmpty) return '请填写 API Key（保存在系统安全存储）';
    if (model.trim().isEmpty) return '请填写模型名称';
    if (RegExp(r'\s').hasMatch(model.trim())) {
      return '模型名称不能包含空格：只填写接口文档里的模型 ID，不要粘贴整条命令或参数';
    }
    if (channel == AnalysisChannel.twoStage) {
      if (provider == AiProvider.gemini) {
        return '两段式 ASR + LLM 仅支持 OpenAI 兼容接口，Gemini 请使用“多模态直连”';
      }
      if (asrSource == AsrSource.remote && asrModel.trim().isEmpty) {
        return '远程 ASR 需要填写 ASR 模型名称（如 whisper-1）';
      }
    }
    return null;
  }
}
