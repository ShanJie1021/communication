import '../domain/analysis_models.dart';

/// 可插拔的 AI 分析器统一接口。
///
/// 实现：MockAiAnalyzer（离线样例）、OpenAiCompatibleAnalyzer（多模态 / 两段式）、
/// GeminiAnalyzer（多模态直连）。
abstract class AiAnalyzer {
  /// 落库展示的供应商标识：mock / openai / custom / gemini。
  String get provider;

  /// 实际调用的模型名称。
  String get modelName;

  Future<AiAnalysisOutput> analyze(AnalyzeRequest request);
}
