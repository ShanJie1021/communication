import 'dart:convert';

import 'package:communication/features/settings/domain/ai_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AiConfig', () {
    test('默认配置为两段式真实通道，地址 / 模型 / 密钥均为空并由用户自行填写', () {
      const c = AiConfig.defaults;
      expect(c.channel, AnalysisChannel.twoStage);
      expect(c.provider, AiProvider.openaiCompatible);
      expect(c.baseUrl, isEmpty);
      expect(c.model, isEmpty);
      expect(c.apiKey, isEmpty);
      expect(c.asrModel, isEmpty);
      expect(c.asrBaseUrl, isEmpty);
      expect(c.asrApiKey, isEmpty);
      expect(c.textModel, isEmpty);
      expect(c.asrSource, AsrSource.builtIn);
      expect(c.temperature, 0.3);
      expect(c.validate(), contains('Base URL'));
    });

    test('真实通道路由校验：Base URL、Key、模型', () {
      const base = AiConfig(
        channel: AnalysisChannel.direct,
        baseUrl: 'https://api.openai.com/v1',
        apiKey: 'sk-test',
        model: 'gpt-4o-mini',
      );
      expect(base.validate(), isNull);
      expect(base.copyWith(baseUrl: '').validate(), contains('Base URL'));
      expect(base.copyWith(baseUrl: 'not a url').validate(), contains('格式不正确'));
      expect(base.copyWith(apiKey: '  ').validate(), contains('API Key'));
      expect(base.copyWith(model: '').validate(), contains('模型'));
      expect(
        base.copyWith(model: 'cmdc --model recursive/flint-v1.1:free').validate(),
        contains('不能包含空格'),
      );
      expect(base.copyWith(model: 'recursive/flint-v1.1:free').validate(), isNull);
    });

    test('两段式内置 ASR 不需要 ASR 模型名，且只支持 OpenAI 兼容接口', () {
      const builtIn = AiConfig(
        channel: AnalysisChannel.twoStage,
        baseUrl: 'https://api.openai.com/v1',
        apiKey: 'sk-test',
        model: 'gpt-4o-mini',
        asrModel: '',
        asrBaseUrl: '',
        asrApiKey: '',
      );
      expect(builtIn.asrSource, AsrSource.builtIn);
      expect(builtIn.validate(), isNull);
      expect(
        builtIn.copyWith(provider: AiProvider.gemini).validate(),
        contains('仅支持 OpenAI 兼容接口'),
      );
      expect(
        builtIn
            .copyWith(
              provider: AiProvider.gemini,
              channel: AnalysisChannel.direct,
            )
            .validate(),
        isNull,
      );
    });

    test('两段式远程 ASR 需要 ASR 模型名', () {
      const remote = AiConfig(
        channel: AnalysisChannel.twoStage,
        baseUrl: 'https://api.openai.com/v1',
        apiKey: 'sk-test',
        model: 'gpt-4o-mini',
        asrSource: AsrSource.remote,
        asrModel: '',
      );
      expect(remote.validate(), contains('ASR 模型'));
      expect(remote.copyWith(asrModel: 'whisper-1').validate(), isNull);
      expect(
        remote
            .copyWith(asrModel: 'whisper-1', provider: AiProvider.gemini)
            .validate(),
        contains('仅支持 OpenAI 兼容接口'),
      );
    });

    test('effective 字段在留空时复用主配置', () {
      const c = AiConfig(
        channel: AnalysisChannel.twoStage,
        baseUrl: 'https://main.example.com/v1 ',
        apiKey: 'main-key',
        model: 'gpt-4o-mini',
        asrModel: 'whisper-1',
        asrBaseUrl: '  ',
        asrApiKey: '',
        textModel: '  ',
      );
      expect(c.effectiveAsrBaseUrl, 'https://main.example.com/v1');
      expect(c.effectiveAsrKey, 'main-key');
      expect(c.effectiveTextModel, 'gpt-4o-mini');
      final custom = c.copyWith(
        asrBaseUrl: 'https://asr.example.com/v1',
        asrApiKey: 'asr-key',
        textModel: 'gpt-4o',
      );
      expect(custom.effectiveAsrBaseUrl, 'https://asr.example.com/v1');
      expect(custom.effectiveAsrKey, 'asr-key');
      expect(custom.effectiveTextModel, 'gpt-4o');
    });

    test('JSON 往返保留全部字段，异常输入回落默认，温度夹取到 0–1.5', () {
      const c = AiConfig(
        channel: AnalysisChannel.twoStage,
        provider: AiProvider.gemini,
        baseUrl: 'https://proxy.example.com/v1',
        apiKey: 'sk-1',
        model: 'gemini-2.5-flash',
        asrSource: AsrSource.remote,
        asrModel: 'whisper-1',
        asrBaseUrl: 'https://asr.example.com/v1',
        asrApiKey: 'asr-key',
        textModel: 'gpt-4o-mini',
        temperature: 1.2,
      );
      final decoded = AiConfig.fromJsonString(jsonEncode(c.toJson()));
      expect(decoded.channel, AnalysisChannel.twoStage);
      expect(decoded.provider, AiProvider.gemini);
      expect(decoded.baseUrl, 'https://proxy.example.com/v1');
      expect(decoded.apiKey, 'sk-1');
      expect(decoded.model, 'gemini-2.5-flash');
      expect(decoded.asrSource, AsrSource.remote);
      expect(decoded.asrModel, 'whisper-1');
      expect(decoded.asrBaseUrl, 'https://asr.example.com/v1');
      expect(decoded.asrApiKey, 'asr-key');
      expect(decoded.textModel, 'gpt-4o-mini');
      expect(decoded.temperature, 1.2);

      expect(AiConfig.fromJsonString(null).channel, AnalysisChannel.twoStage);
      expect(
        AiConfig.fromJsonString('not-json').channel,
        AnalysisChannel.twoStage,
      );
      expect(
        AiConfig.fromJsonString('[]').channel,
        AnalysisChannel.twoStage,
      );
      expect(
        AiConfig.fromJson({
          'channel': 'weird',
          'provider': 'weird',
          'temperature': 9,
        }).channel,
        AnalysisChannel.twoStage,
      );
      // 旧版本保存的 mock 通道在升级后自动回落到默认的两段式真实通道。
      expect(
        AiConfig.fromJson({'channel': 'mock'}).channel,
        AnalysisChannel.twoStage,
      );
      expect(
        AiConfig.fromJson({
          'channel': 'weird',
          'provider': 'weird',
          'temperature': 9,
        }).provider,
        AiProvider.openaiCompatible,
      );
      expect(AiConfig.fromJson({'temperature': 9}).temperature, 1.5);
      expect(AiConfig.fromJson({'temperature': -3}).temperature, 0.0);

      // 缺失字段时同样回落到空值，不预填任何供应商的地址 / 模型 / 密钥。
      final empty = AiConfig.fromJson(const {});
      expect(empty.channel, AnalysisChannel.twoStage);
      expect(empty.baseUrl, isEmpty);
      expect(empty.model, isEmpty);
      expect(empty.apiKey, isEmpty);
      expect(empty.asrModel, isEmpty);
      expect(empty.asrBaseUrl, isEmpty);
      expect(empty.asrApiKey, isEmpty);
    });

    test('旧配置没有 asrSource 时按 ASR 字段回落，显式值优先', () {
      Map<String, dynamic> legacy(Map<String, dynamic> extra) => {
        'channel': 'twoStage',
        'baseUrl': 'https://api.openai.com/v1',
        'apiKey': 'sk-test',
        'model': 'gpt-4o-mini',
        ...extra,
      };
      expect(AiConfig.fromJson(legacy({})).asrSource, AsrSource.builtIn);
      expect(
        AiConfig.fromJson(legacy({'asrModel': 'whisper-1'})).asrSource,
        AsrSource.builtIn,
      );
      expect(
        AiConfig.fromJson(legacy({'asrModel': 'VoxNexus-ASR-zh-28M-v1'}))
            .asrSource,
        AsrSource.remote,
      );
      expect(
        AiConfig.fromJson(legacy({'asrBaseUrl': 'http://127.0.0.1:8765/v1'}))
            .asrSource,
        AsrSource.remote,
      );
      expect(
        AiConfig.fromJson(legacy({'asrApiKey': 'local'})).asrSource,
        AsrSource.remote,
      );
      // 用户明确选过内置模型（即使以前填过远程字段）时以 asrSource 为准。
      expect(
        AiConfig.fromJson(
          legacy({
            'asrSource': 'builtIn',
            'asrModel': 'VoxNexus-ASR-zh-28M-v1',
            'asrBaseUrl': 'http://127.0.0.1:8765/v1',
          }),
        ).asrSource,
        AsrSource.builtIn,
      );
      expect(
        AiConfig.fromJson(legacy({'asrSource': 'remote'})).asrSource,
        AsrSource.remote,
      );
      expect(
        AiConfig.fromJson(legacy({'asrSource': 'weird'})).asrSource,
        AsrSource.builtIn,
      );
    });

    test('枚举 parse 与文案', () {
      expect(AnalysisChannel.parse('direct'), AnalysisChannel.direct);
      expect(AnalysisChannel.parse('twoStage'), AnalysisChannel.twoStage);
      expect(AnalysisChannel.parse('unknown'), AnalysisChannel.twoStage);
      expect(AnalysisChannel.parse('mock'), AnalysisChannel.twoStage);
      expect(AnalysisChannel.values, hasLength(2));
      expect(AiProvider.parse('gemini'), AiProvider.gemini);
      expect(AiProvider.parse(null), AiProvider.openaiCompatible);
      expect(AsrSource.parse('remote'), AsrSource.remote);
      expect(AsrSource.parse('builtIn'), AsrSource.builtIn);
      expect(AsrSource.parse('unknown'), AsrSource.builtIn);
      expect(AsrSource.parse(null), AsrSource.builtIn);
      expect(
        AsrSource.values.map((e) => e.label).toSet().length,
        AsrSource.values.length,
      );
      expect(
        AnalysisChannel.values.map((e) => e.label).toSet().length,
        AnalysisChannel.values.length,
      );
      expect(
        AiProvider.values.every(
          (p) =>
              p.exampleBaseUrl.startsWith('https://') &&
              p.exampleModel.isNotEmpty,
        ),
        isTrue,
      );
      // 占位示例只是输入提示，不应等于默认配置里预填的值（默认全部为空）。
      expect(AiConfig.defaults.baseUrl, isEmpty);
      expect(AiConfig.defaults.model, isEmpty);
    });
  });
}
