import 'dart:convert';

import 'package:dio/dio.dart';

import '../../settings/domain/ai_config.dart';
import '../domain/analysis_models.dart';
import 'ai_analyzer.dart';
import 'analysis_parser.dart';
import 'asr/asr_platform.dart';
import 'asr/voxnexus_local_asr.dart';
import 'mock_analyzer.dart';

// -----------------------------------------------------------------------------
// 公共工具
// -----------------------------------------------------------------------------

Dio buildAiDio() {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 180),
    ),
  );
}

String _trimTrailingSlash(String value) =>
    value.trim().replaceFirst(RegExp(r'/+$'), '');

/// 是否值得自动重试一次：只重试“连接阶段失败”与“服务端临时错误”。
///
/// - 重试：HTTP 5xx / 429、连接失败、连接超时。
/// - 不重试：发送超时 / 接收超时（说明请求已经等了很久，再自动重试只会让用户
///   白等双倍时间，模型请求也可能已经计费）、4xx、用户主动取消。
bool isRetryableAiError(DioException e) {
  final status = e.response?.statusCode;
  if (status != null) return status >= 500 || status == 429;
  return e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout;
}

Future<String> _withOneRetry(Future<String> Function() call) async {
  try {
    return await call();
  } on DioException catch (e) {
    if (!isRetryableAiError(e)) rethrow;
    await Future<void>.delayed(const Duration(milliseconds: 900));
    return call();
  }
}

/// 把 DioException 映射为可直接展示给用户的中文提示。
AiAnalysisException friendlyAiError(Object error, {required String action}) {
  if (error is AiAnalysisException) return error;
  if (error is DioException) {
    final status = error.response?.statusCode;
    final serverMessage = _extractServerError(error.response?.data);
    if (status != null) {
      final hint = switch (status) {
        400 => '请求参数不被接口接受（例如模型不支持音频输入）',
        401 || 403 => 'API Key 无效或没有访问该模型的权限',
        404 => '接口地址或模型名称不存在',
        413 => '音频文件过大，接口拒绝处理',
        429 => '调用频率或额度受限，请稍后再试',
        500 || 502 || 503 || 504 => '模型服务暂时不可用',
        _ => '接口返回错误',
      };
      final detail = serverMessage == null || serverMessage.isEmpty
          ? ''
          : '：$serverMessage';
      return AiAnalysisException(
        '$action失败（HTTP $status）：$hint$detail',
        detail: '$error',
      );
    }
    final typeHint = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => '请求超时，请检查网络或适当增大超时时间',
      DioExceptionType.connectionError => '网络连接失败，请检查网络连接、接口 Base URL 与代理设置',
      DioExceptionType.cancel => '请求已取消',
      _ => '网络请求异常',
    };
    return AiAnalysisException('$action失败：$typeHint', detail: error.message);
  }
  return AiAnalysisException('$action失败：$error');
}

String? _extractServerError(Object? data) {
  try {
    Object? payload = data;
    if (payload is String) {
      final text = payload;
      try {
        payload = jsonDecode(text);
      } catch (_) {
        return _short(text);
      }
    }
    if (payload is Map) {
      final error = payload['error'];
      if (error is Map) {
        final message = error['message'];
        if (message != null) return _short(message.toString());
      }
      if (error is String) return _short(error);
      final message = payload['message'] ?? payload['msg'] ?? payload['detail'];
      if (message != null) return _short(message.toString());
    }
  } catch (_) {}
  return null;
}

String _short(String value) =>
    value.length > 200 ? '${value.substring(0, 200)}…' : value;

/// 从 OpenAI 兼容的 chat/completions 响应中取出文本内容。
String extractOpenAiText(Object? data) {
  if (data is Map) {
    final choices = data['choices'];
    if (choices is List && choices.isNotEmpty) {
      final first = choices.first;
      if (first is Map) {
        final message = first['message'];
        if (message is Map) {
          final content = message['content'];
          if (content is String) return content;
          if (content is List) {
            final buffer = StringBuffer();
            for (final part in content) {
              if (part is Map && part['text'] != null) {
                buffer.write(part['text']);
              }
              if (part is String) buffer.write(part);
            }
            return buffer.toString();
          }
        }
        if (first['text'] is String) return first['text'] as String;
      }
    }
  }
  throw const AiAnalysisException('模型响应格式异常：未找到 choices[0].message.content');
}

/// OpenAI 兼容多模态音频输入只接受 wav / mp3。
String? openAiAudioFormat(String mime, String ext) {
  final e = ext.toLowerCase().replaceFirst('.', '');
  final m = mime.toLowerCase();
  if (e == 'wav' || m.contains('wav')) return 'wav';
  if (e == 'mp3' || m.contains('mpeg') || m.contains('mp3')) return 'mp3';
  return null;
}

String _formatHint(String mime, String ext) {
  final e = ext.trim().isEmpty ? mime : ext;
  return e.trim().isEmpty ? '未知格式' : e;
}

// -----------------------------------------------------------------------------
// OpenAI 兼容接口：多模态直连 + 两段式 ASR/LLM
// -----------------------------------------------------------------------------

class OpenAiCompatibleAnalyzer implements AiAnalyzer {
  OpenAiCompatibleAnalyzer(
    this._config, {
    Dio? dio,
    this.twoStage = false,
    this.cancelToken,
  }) : _dio = dio ?? buildAiDio();

  final AiConfig _config;
  final Dio _dio;
  final bool twoStage;

  /// 用户取消分析时触发；传入后本次请求的转写与对话调用都会随之中止。
  final CancelToken? cancelToken;

  @override
  String get provider {
    final base = _config.baseUrl.toLowerCase();
    if (base.contains('api.openai.com')) return 'openai';
    return 'custom';
  }

  @override
  String get modelName =>
      twoStage ? _config.effectiveTextModel : _config.model.trim();

  String _chatUrl(String baseUrl) {
    final base = _trimTrailingSlash(baseUrl);
    if (base.endsWith('/chat/completions')) return base;
    return '$base/chat/completions';
  }

  String _transcriptionUrl(String baseUrl) {
    final base = _trimTrailingSlash(baseUrl);
    if (base.endsWith('/chat/completions')) {
      return base.replaceFirst(
        RegExp(r'/chat/completions$'),
        '/audio/transcriptions',
      );
    }
    if (base.endsWith('/audio/transcriptions')) return base;
    return '$base/audio/transcriptions';
  }

  Map<String, String> _headers(String apiKey) => {
    'Authorization': 'Bearer ${apiKey.trim()}',
    'Content-Type': 'application/json',
  };

  @override
  Future<AiAnalysisOutput> analyze(AnalyzeRequest request) async {
    final sw = Stopwatch()..start();
    if (!twoStage) {
      final output = await _analyzeDirect(request, sw);
      return output;
    }
    final output = await _analyzeTwoStage(request, sw);
    return output;
  }

  // ---- 多模态直连 ----------------------------------------------------------

  Future<AiAnalysisOutput> _analyzeDirect(
    AnalyzeRequest request,
    Stopwatch sw,
  ) async {
    final format = openAiAudioFormat(request.audioMime, request.audioExt);
    if (format == null) {
      throw AiAnalysisException(
        '当前音频格式（${_formatHint(request.audioMime, request.audioExt)}）不被 OpenAI 兼容的多模态接口支持（仅支持 wav / mp3）。'
        '请改用“两段式 ASR + LLM”通道，或把音频转为 mp3 / wav 后上传。',
      );
    }
    final model = modelName;
    final body = <String, dynamic>{
      'model': model,
      'temperature': _config.temperature,
      'messages': [
        {'role': 'system', 'content': request.finalPrompt},
        {
          'role': 'user',
          'content': [
            {
              'type': 'text',
              'text': '请先完整转写这段音频，再严格按照系统消息中的 JSON 契约输出唯一一个 JSON 对象。',
            },
            {
              'type': 'input_audio',
              'input_audio': {
                'data': base64Encode(request.audioBytes),
                'format': format,
              },
            },
          ],
        },
      ],
    };

    final raw = await _chatWithJsonRepair(
      url: _chatUrl(_config.baseUrl),
      headers: _headers(_config.apiKey),
      body: body,
      model: model,
      temperature: _config.temperature,
    );
    sw.stop();
    final parsed = AnalysisParser.parse(raw);
    return AiAnalysisOutput(
      result: parsed,
      rawResponse: raw,
      provider: provider,
      modelName: model,
      latencyMs: sw.elapsedMilliseconds,
    );
  }

  // ---- 两段式 ASR + LLM ----------------------------------------------------

  Future<AiAnalysisOutput> _analyzeTwoStage(
    AnalyzeRequest request,
    Stopwatch sw,
  ) async {
    final transcript = _config.asrSource == AsrSource.builtIn
        ? await _transcribeBuiltIn(request)
        : await _transcribe(request);
    if (transcript.trim().isEmpty) {
      throw const AiAnalysisException('语音转写结果为空：音频可能没有人声或过短，请重新录制后再试。');
    }
    final summary = buildAcousticSummary(
      transcript: transcript,
      durationSec: request.durationSec,
    );
    final textModel = _config.effectiveTextModel;
    final userMessage = [
      '【本次音频的自动转写稿】',
      transcript.trim(),
      '',
      '【声学摘要】',
      summary,
      '（说明：以上为 ASR 自动转写，可能存在同音字或标点误差，请结合语境理解与校对。）',
      '',
      '请严格按系统消息要求输出唯一一个 JSON 对象；transcript 字段请使用并校对以上转写稿。',
    ].join('\n');

    final body = <String, dynamic>{
      'model': textModel,
      'temperature': _config.temperature,
      'messages': [
        {'role': 'system', 'content': request.finalPrompt},
        {'role': 'user', 'content': userMessage},
      ],
    };
    final raw = await _chatWithJsonRepair(
      url: _chatUrl(_config.baseUrl),
      headers: _headers(_config.apiKey),
      body: body,
      model: textModel,
      temperature: _config.temperature,
    );
    sw.stop();
    final parsed = AnalysisParser.parse(raw);
    return AiAnalysisOutput(
      result: parsed,
      rawResponse: raw,
      provider: provider,
      modelName: textModel,
      latencyMs: sw.elapsedMilliseconds,
    );
  }

  /// 两段式第一段（内置模型）：在 App 内直接加载 VoxNexus 权重并转写。
  Future<String> _transcribeBuiltIn(AnalyzeRequest request) async {
    try {
      return await VoxNexusLocalAsr.instance.transcribe(
        request.audioBytes,
        mime: request.audioMime,
        ext: request.audioExt,
      );
    } on LocalAsrException catch (e) {
      throw AiAnalysisException('内置语音转写失败：${e.message}', detail: e.toString());
    } catch (e) {
      throw AiAnalysisException('内置语音转写失败：$e');
    }
  }

  Future<String> _transcribe(AnalyzeRequest request) async {
    final ext = request.audioExt.trim().isEmpty
        ? 'm4a'
        : request.audioExt.trim();
    final mime = request.audioMime.trim().isEmpty
        ? 'application/octet-stream'
        : request.audioMime.trim();
    final url = _transcriptionUrl(_config.effectiveAsrBaseUrl);
    try {
      final text = await _withOneRetry(() async {
        final form = FormData.fromMap({
          'file': MultipartFile.fromBytes(
            request.audioBytes,
            filename: 'audio.$ext',
            contentType: _parseMediaType(mime),
          ),
          'model': _config.asrModel.trim(),
          'language': 'zh',
          'response_format': 'json',
        });
        final response = await _dio.post<dynamic>(
          url,
          data: form,
          cancelToken: cancelToken,
          options: Options(
            headers: {
              'Authorization': 'Bearer ${_config.effectiveAsrKey}',
              'Accept': 'application/json',
            },
          ),
        );
        final data = response.data;
        if (data is Map && data['text'] != null) return data['text'].toString();
        if (data is String) {
          try {
            final decoded = jsonDecode(data);
            if (decoded is Map && decoded['text'] != null) {
              return decoded['text'].toString();
            }
          } catch (_) {}
        }
        throw const AiAnalysisException('语音转写响应格式异常：未找到 text 字段');
      });
      return text;
    } catch (e) {
      throw friendlyAiError(e, action: '语音转写');
    }
  }

  Future<String> _chatWithJsonRepair({
    required String url,
    required Map<String, String> headers,
    required Map<String, dynamic> body,
    required String model,
    required double temperature,
  }) async {
    final raw = await _chat(url: url, headers: headers, body: body);
    try {
      AnalysisParser.parse(raw);
      return raw;
    } on AnalysisParseException catch (firstError) {
      // 非严格 JSON：做一次“只输出修正后的 JSON”的修复重试。
      try {
        final repairBody = <String, dynamic>{
          'model': model,
          'temperature': 0,
          'messages': [
            {
              'role': 'system',
              'content':
                  '你是 JSON 修复器。请把用户给出的内容整理为符合下列契约的合法 JSON 对象，只输出 JSON 本身，不要代码块或解释：'
                  'overallScore, summary, dimensionScores[{name,score,comment}], transcript, strengths[], '
                  'issues[{category,severity,quote,problem,suggestion}], rewrittenSample, actionItems[]。',
            },
            {'role': 'user', 'content': raw},
          ],
        };
        final repaired = await _chat(
          url: url,
          headers: headers,
          body: repairBody,
        );
        AnalysisParser.parse(repaired);
        return repaired;
      } catch (_) {
        throw AiAnalysisException(
          'AI 返回内容无法解析为约定 JSON：${firstError.message}',
          detail: raw,
        );
      }
    }
  }

  Future<String> _chat({
    required String url,
    required Map<String, String> headers,
    required Map<String, dynamic> body,
  }) async {
    try {
      return await _withOneRetry(() async {
        final response = await _dio.post<dynamic>(
          url,
          data: jsonEncode(body),
          cancelToken: cancelToken,
          options: Options(
            headers: headers,
            contentType: Headers.jsonContentType,
          ),
        );
        final data = response.data is String
            ? jsonDecode(response.data as String)
            : response.data;
        return extractOpenAiText(data);
      });
    } catch (e) {
      throw friendlyAiError(e, action: 'AI 分析');
    }
  }
}

/// 两段式的声学摘要（仅依赖时长与转写文本，不引入重型音频分析）。
String buildAcousticSummary({
  required String transcript,
  required int durationSec,
}) {
  final chars = transcript.replaceAll(RegExp(r'\s+'), '').length;
  final buffer = StringBuffer()
    ..writeln('- 音频时长：${durationSec > 0 ? durationSec : '未知'} 秒')
    ..writeln('- 转写字数：$chars 字');
  if (durationSec > 0 && chars > 0) {
    final speed = (chars / durationSec * 60).round();
    final pace = speed < 170
        ? '偏慢、停顿较多'
        : speed > 300
        ? '偏快、略显急促'
        : '适中';
    buffer.writeln('- 估算语速：约 $speed 字/分钟（$pace）');
  }
  buffer.writeln('- 说明：无法从转写稿可靠判断音色、音量与停顿位置，请勿凭空编造。');
  return buffer.toString().trim();
}

DioMediaType? _parseMediaType(String mime) {
  try {
    return DioMediaType.parse(mime);
  } catch (_) {
    return null;
  }
}

// -----------------------------------------------------------------------------
// Gemini 多模态直连
// -----------------------------------------------------------------------------

class GeminiAnalyzer implements AiAnalyzer {
  GeminiAnalyzer(this._config, {Dio? dio, this.cancelToken})
    : _dio = dio ?? buildAiDio();

  final AiConfig _config;
  final Dio _dio;

  /// 用户取消分析时触发；传入后本次请求随之中止。
  final CancelToken? cancelToken;

  @override
  String get provider => 'gemini';

  @override
  String get modelName => _config.model.trim();

  String _endpoint() {
    final base = _trimTrailingSlash(_config.baseUrl);
    if (base.contains(':generateContent')) return base;
    return '$base/models/${_config.model.trim()}:generateContent';
  }

  @override
  Future<AiAnalysisOutput> analyze(AnalyzeRequest request) async {
    final sw = Stopwatch()..start();
    final model = modelName;
    final body = <String, dynamic>{
      'contents': [
        {
          'role': 'user',
          'parts': [
            {
              'text':
                  '${request.finalPrompt}\n\n请先完整转写这段音频，再严格按上文的 JSON 契约输出唯一一个 JSON 对象。',
            },
            {
              'inline_data': {
                'mime_type': request.audioMime.trim().isEmpty
                    ? 'audio/mp4'
                    : request.audioMime.trim(),
                'data': base64Encode(request.audioBytes),
              },
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': _config.temperature,
        'responseMimeType': 'application/json',
      },
    };

    final url = _endpoint();
    final headers = <String, String>{
      'x-goog-api-key': _config.apiKey.trim(),
      'Content-Type': 'application/json',
    };

    try {
      final raw = await _generateWithRepair(url, headers, body, model);
      sw.stop();
      final parsed = AnalysisParser.parse(raw);
      return AiAnalysisOutput(
        result: parsed,
        rawResponse: raw,
        provider: provider,
        modelName: model,
        latencyMs: sw.elapsedMilliseconds,
      );
    } catch (e) {
      throw friendlyAiError(e, action: 'Gemini 分析');
    }
  }

  Future<String> _generateWithRepair(
    String url,
    Map<String, String> headers,
    Map<String, dynamic> body,
    String model,
  ) async {
    final raw = await _generate(url, headers, body);
    try {
      AnalysisParser.parse(raw);
      return raw;
    } on AnalysisParseException catch (firstError) {
      try {
        final repairBody = <String, dynamic>{
          'contents': [
            {
              'parts': [
                {
                  'text':
                      '你是 JSON 修复器。请把下面的内容整理为符合契约的合法 JSON 对象（overallScore, summary, '
                      'dimensionScores[{name,score,comment}], transcript, strengths[], '
                      'issues[{category,severity,quote,problem,suggestion}], rewrittenSample, actionItems[]），'
                      '只输出 JSON 本身：\n$raw',
                },
              ],
            },
          ],
          'generationConfig': {
            'temperature': 0,
            'responseMimeType': 'application/json',
          },
        };
        final repaired = await _generate(url, headers, repairBody);
        AnalysisParser.parse(repaired);
        return repaired;
      } catch (_) {
        throw AiAnalysisException(
          'AI 返回内容无法解析为约定 JSON：${firstError.message}',
          detail: raw,
        );
      }
    }
  }

  Future<String> _generate(
    String url,
    Map<String, String> headers,
    Map<String, dynamic> body,
  ) async {
    final text = await _withOneRetry(() async {
      final response = await _dio.post<dynamic>(
        url,
        data: jsonEncode(body),
        cancelToken: cancelToken,
        options: Options(
          headers: headers,
          contentType: Headers.jsonContentType,
        ),
      );
      final data = response.data is String
          ? jsonDecode(response.data as String)
          : response.data;
      return extractGeminiText(data);
    });
    return text;
  }
}

/// 从 Gemini generateContent 响应中取出文本（多段 parts 直接拼接）。
String extractGeminiText(Object? data) {
  if (data is Map) {
    final candidates = data['candidates'];
    if (candidates is List && candidates.isNotEmpty) {
      final content = (candidates.first as Map?)?['content'];
      final parts = (content as Map?)?['parts'];
      if (parts is List) {
        final buffer = StringBuffer();
        for (final part in parts) {
          if (part is Map && part['text'] != null) buffer.write(part['text']);
        }
        if (buffer.isNotEmpty) return buffer.toString();
      }
      final finishReason = (candidates.first as Map?)?['finishReason'];
      if (finishReason == 'SAFETY' || finishReason == 'PROHIBITED_CONTENT') {
        throw const AiAnalysisException('Gemini 因安全策略拒绝生成内容，请检查音频或补充说明后重试');
      }
    }
    // 有些兼容网关会把 blockReason 放在 promptFeedback 里。
    final feedback = data['promptFeedback'];
    if (feedback is Map && feedback['blockReason'] != null) {
      throw AiAnalysisException('Gemini 拒绝了请求：${feedback['blockReason']}');
    }
  }
  throw const AiAnalysisException(
    'Gemini 响应格式异常：未找到 candidates[0].content.parts',
  );
}

// -----------------------------------------------------------------------------
// 工厂：根据设置选择分析通道
// -----------------------------------------------------------------------------

AiAnalyzer buildAnalyzer(
  AiConfig config, {
  Dio? dio,
  CancelToken? cancelToken,
}) {
  switch (config.channel) {
    case AnalysisChannel.mock:
      return const MockAiAnalyzer();
    case AnalysisChannel.twoStage:
      return OpenAiCompatibleAnalyzer(
        config,
        dio: dio,
        twoStage: true,
        cancelToken: cancelToken,
      );
    case AnalysisChannel.direct:
      if (config.provider == AiProvider.gemini) {
        return GeminiAnalyzer(config, dio: dio, cancelToken: cancelToken);
      }
      return OpenAiCompatibleAnalyzer(
        config,
        dio: dio,
        cancelToken: cancelToken,
      );
  }
}
