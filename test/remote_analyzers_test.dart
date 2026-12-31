import 'package:communication/features/analysis/data/remote_analyzers.dart';
import 'package:communication/features/analysis/domain/analysis_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
