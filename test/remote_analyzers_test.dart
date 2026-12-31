import 'dart:convert';
import 'dart:typed_data';

import 'package:communication/features/analysis/data/remote_analyzers.dart';
import 'package:communication/features/analysis/domain/analysis_models.dart';
import 'package:communication/features/scenarios/domain/scenario_models.dart';
import 'package:communication/features/settings/domain/ai_config.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

const _directConfig = AiConfig(
  channel: AnalysisChannel.direct,
  baseUrl: 'https://example.com/v1',
  apiKey: 'test-key',
  model: 'gpt-4o-mini',
);

AnalyzeRequest _request() {
  return AnalyzeRequest(
    scenarioCode: 'interview',
    scenarioName: '求职面试',
    rubric: const [RubricDimension(name: '表达', weight: 100)],
    questionText: '请做自我介绍',
    durationSec: 30,
    customNote: '',
    promptTemplate: '模板',
    renderedPrompt: '渲染后的模板',
    finalPrompt: '最终 Prompt',
    audioBytes: Uint8List.fromList([0, 1, 2, 3]),
    audioMime: 'audio/wav',
    audioExt: 'wav',
  );
}

class _SequenceAdapter implements HttpClientAdapter {
  _SequenceAdapter(this.responses);

  final List<(int, Map<String, dynamic>)> responses;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final index = calls < responses.length ? calls : responses.length - 1;
    calls++;
    final (status, body) = responses[index];
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _CancelAwareAdapter implements HttpClientAdapter {
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    if (cancelFuture != null) {
      await cancelFuture;
    }
    throw DioException(requestOptions: options, type: DioExceptionType.cancel);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('extractOpenAiText', () {
    test('支持字符串 content、分段数组 content 与旧版 text 字段', () {
      expect(
        extractOpenAiText({
          'choices': [
            {
              'message': {'content': '你好'},
            },
          ],
        }),
        '你好',
      );
      expect(
        extractOpenAiText({
          'choices': [
            {
              'message': {
                'content': [
                  {'type': 'text', 'text': '第一段'},
                  {'type': 'text', 'text': '第二段'},
                  '第三段',
                ],
              },
            },
          ],
        }),
        '第一段第二段第三段',
      );
      expect(
        extractOpenAiText({
          'choices': [
            {'text': 'legacy'},
          ],
        }),
        'legacy',
      );
    });

    test('响应结构异常时抛出 AiAnalysisException', () {
      expect(
        () => extractOpenAiText(null),
        throwsA(isA<AiAnalysisException>()),
      );
      expect(
        () => extractOpenAiText({'choices': []}),
        throwsA(isA<AiAnalysisException>()),
      );
      expect(
        () => extractOpenAiText({
          'choices': [
            {
              'message': {'content': 1},
            },
          ],
        }),
        throwsA(isA<AiAnalysisException>()),
      );
    });
  });

  group('openAiAudioFormat', () {
    test('只接受 wav 与 mp3', () {
      expect(openAiAudioFormat('audio/wav', 'wav'), 'wav');
      expect(openAiAudioFormat('audio/x-wav', ''), 'wav');
      expect(openAiAudioFormat('', '.WAV'), 'wav');
      expect(openAiAudioFormat('audio/mpeg', 'mp3'), 'mp3');
      expect(openAiAudioFormat('audio/mp3', ''), 'mp3');
      expect(openAiAudioFormat('application/octet-stream', '.MP3'), 'mp3');
      expect(openAiAudioFormat('audio/webm', 'webm'), isNull);
      expect(openAiAudioFormat('audio/mp4', 'm4a'), isNull);
      expect(openAiAudioFormat('', 'ogg'), isNull);
    });
  });

  group('extractGeminiText', () {
    test('拼接全部 parts 文本', () {
      final text = extractGeminiText({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': '第一段'},
                {'text': '第二段'},
                {'inlineData': {}},
              ],
            },
          },
        ],
      });
      expect(text, '第一段第二段');
    });

    test('安全策略拒绝或结构异常时抛出 AiAnalysisException', () {
      expect(
        () => extractGeminiText({
          'candidates': [
            {'finishReason': 'SAFETY'},
          ],
        }),
        throwsA(
          isA<AiAnalysisException>().having(
            (e) => e.message,
            'message',
            contains('安全策略'),
          ),
        ),
      );
      expect(
        () => extractGeminiText({
          'promptFeedback': {'blockReason': 'OTHER'},
        }),
        throwsA(
          isA<AiAnalysisException>().having(
            (e) => e.message,
            'message',
            contains('OTHER'),
          ),
        ),
      );
      expect(
        () => extractGeminiText({'candidates': []}),
        throwsA(isA<AiAnalysisException>()),
      );
      expect(
        () => extractGeminiText('oops'),
        throwsA(isA<AiAnalysisException>()),
      );
    });
  });

  group('buildAcousticSummary', () {
    test('根据时长与转写字数估算语速并给出提示', () {
      final slow = buildAcousticSummary(transcript: '字' * 100, durationSec: 60);
      expect(slow, contains('音频时长：60 秒'));
      expect(slow, contains('转写字数：100 字'));
      expect(slow, contains('偏慢'));

      final normal = buildAcousticSummary(
        transcript: '字' * 180,
        durationSec: 60,
      );
      expect(normal, contains('约 180 字/分钟'));
      expect(normal, contains('适中'));

      final fast = buildAcousticSummary(transcript: '字' * 400, durationSec: 60);
      expect(fast, contains('约 400 字/分钟'));
      expect(fast, contains('偏快'));

      final unknown = buildAcousticSummary(transcript: '  ', durationSec: 0);
      expect(unknown, contains('音频时长：未知 秒'));
      expect(unknown, contains('转写字数：0 字'));
      expect(unknown, isNot(contains('估算语速')));
    });
  });

  group('friendlyAiError', () {
    test('AiAnalysisException 原样返回', () {
      const e = AiAnalysisException('原始错误');
      expect(identical(friendlyAiError(e, action: '分析'), e), isTrue);
    });

    test('DioException 映射为中文提示并附带服务端信息', () {
      final options = RequestOptions(path: '/chat/completions');
      final error = DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: options,
          statusCode: 401,
          data: {
            'error': {'message': 'invalid api key'},
          },
        ),
      );
      final mapped = friendlyAiError(error, action: '分析');
      expect(mapped.message, contains('HTTP 401'));
      expect(mapped.message, contains('API Key 无效'));
      expect(mapped.message, contains('invalid api key'));

      final offline = DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
      final mappedOffline = friendlyAiError(offline, action: '分析');
      expect(mappedOffline.message, contains('网络连接失败'));
    });
  });

  group('isRetryableAiError 重试策略', () {
    DioException err(DioExceptionType type, {int? status}) {
      final options = RequestOptions(path: '/chat/completions');
      return DioException(
        requestOptions: options,
        type: type,
        response: status == null
            ? null
            : Response(requestOptions: options, statusCode: status),
      );
    }

    test('连接类错误与 5xx / 429 重试一次', () {
      expect(isRetryableAiError(err(DioExceptionType.connectionError)), isTrue);
      expect(
        isRetryableAiError(err(DioExceptionType.connectionTimeout)),
        isTrue,
      );
      expect(
        isRetryableAiError(err(DioExceptionType.badResponse, status: 500)),
        isTrue,
      );
      expect(
        isRetryableAiError(err(DioExceptionType.badResponse, status: 502)),
        isTrue,
      );
      expect(
        isRetryableAiError(err(DioExceptionType.badResponse, status: 429)),
        isTrue,
      );
    });

    test('发送 / 接收超时、4xx 与用户取消不重试', () {
      expect(isRetryableAiError(err(DioExceptionType.receiveTimeout)), isFalse);
      expect(isRetryableAiError(err(DioExceptionType.sendTimeout)), isFalse);
      expect(isRetryableAiError(err(DioExceptionType.cancel)), isFalse);
      for (final status in [400, 401, 403, 404, 413]) {
        expect(
          isRetryableAiError(err(DioExceptionType.badResponse, status: status)),
          isFalse,
        );
      }
    });
  });

  group('OpenAiCompatibleAnalyzer 网络行为', () {
    test('服务端 5xx 自动重试一次，仍失败时给出中文提示', () async {
      final adapter = _SequenceAdapter([
        (
          500,
          {
            'error': {'message': 'boom'},
          },
        ),
        (
          500,
          {
            'error': {'message': 'boom'},
          },
        ),
      ]);
      final dio = Dio()..httpClientAdapter = adapter;
      final analyzer = OpenAiCompatibleAnalyzer(_directConfig, dio: dio);
      await expectLater(
        () => analyzer.analyze(_request()),
        throwsA(
          isA<AiAnalysisException>().having(
            (e) => e.message,
            'message',
            contains('模型服务暂时不可用'),
          ),
        ),
      );
      expect(adapter.calls, 2);
    });

    test('4xx 不重试，直接映射为可展示的错误', () async {
      final adapter = _SequenceAdapter([
        (
          401,
          {
            'error': {'message': 'invalid api key'},
          },
        ),
      ]);
      final dio = Dio()..httpClientAdapter = adapter;
      final analyzer = OpenAiCompatibleAnalyzer(_directConfig, dio: dio);
      await expectLater(
        () => analyzer.analyze(_request()),
        throwsA(
          isA<AiAnalysisException>().having(
            (e) => e.message,
            'message',
            contains('API Key 无效'),
          ),
        ),
      );
      expect(adapter.calls, 1);
    });

    test('取消后请求中止、不重试，错误映射为请求已取消', () async {
      final adapter = _CancelAwareAdapter();
      final dio = Dio()..httpClientAdapter = adapter;
      final token = CancelToken();
      final analyzer = OpenAiCompatibleAnalyzer(
        _directConfig,
        dio: dio,
        cancelToken: token,
      );
      final future = analyzer.analyze(_request());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      token.cancel('用户取消分析');
      await expectLater(
        future,
        throwsA(
          isA<AiAnalysisException>().having(
            (e) => e.message,
            'message',
            contains('请求已取消'),
          ),
        ),
      );
      expect(adapter.calls, lessThanOrEqualTo(1));
    });
  });
}
