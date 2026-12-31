/// 双层 Prompt 拼装器。
///
/// - 可编辑层：存放在场景表里的 `prompt_template`（角色、考核标准、诊断重点）。
/// - 系统锁定层：[lockedLayer]（只读，随客户端内置，保障输出 JSON 契约稳定）。
library;

/// 可编辑层支持的占位符（保存前校验，未知占位符会被高亮提示）。
class PromptVariable {
  const PromptVariable(this.name, this.label, this.description);

  final String name;
  final String label;
  final String description;

  String get token => '{{$name}}';
}

const List<PromptVariable> kPromptVariables = [
  PromptVariable('scenario_name', '场景名称', '当前场景名称'),
  PromptVariable('rubric_list', '考核维度清单', '根据考核维度与权重自动生成的清单'),
  PromptVariable('question_text', '本次题目', '本次选择的引导题目（未选时为“自由表达”）'),
  PromptVariable('duration_sec', '音频时长', '音频时长（秒）'),
  PromptVariable('custom_note', '补充备注', '分析前填写的补充说明（未填时为“无”）'),
];

/// 拼装时注入的本次练习上下文（值均为最终文本）。
class PromptContext {
  const PromptContext({
    required this.scenarioName,
    required this.rubricList,
    required this.questionText,
    required this.durationSec,
    required this.customNote,
  });

  final String scenarioName;
  final String rubricList;
  final String questionText;
  final int durationSec;
  final String customNote;
}

class PromptComposer {
  PromptComposer._();

  static final RegExp _placeholderPattern = RegExp(r'\{\{\s*([A-Za-z0-9_]+)\s*\}\}');

  static final Set<String> _knownNames = {
    for (final v in kPromptVariables) v.name,
  };

  /// 提取模板中出现的全部占位符名称（去重，保持出现顺序）。
  static List<String> extractPlaceholders(String template) {
    final seen = <String>{};
    final result = <String>[];
    for (final match in _placeholderPattern.allMatches(template)) {
      final name = match.group(1)!;
      if (seen.add(name)) result.add(name);
    }
    return result;
  }

  /// 返回模板中不被支持的占位符（保存前校验用）。
  static List<String> unknownPlaceholders(String template) {
    return extractPlaceholders(template)
        .where((name) => !_knownNames.contains(name))
        .toList();
  }

  /// 渲染可编辑层：替换所有已知占位符；未知占位符原样保留。
  static String renderTemplate(String template, PromptContext context) {
    final values = <String, String>{
      'scenario_name': context.scenarioName.trim().isEmpty
          ? '未命名场景'
          : context.scenarioName.trim(),
      'rubric_list': context.rubricList.trim().isEmpty
          ? '（未配置考核维度，请按整体沟通表现评估）'
          : context.rubricList.trim(),
      'question_text': context.questionText.trim().isEmpty
          ? '自由表达'
          : context.questionText.trim(),
      'duration_sec': context.durationSec.toString(),
      'custom_note': context.customNote.trim().isEmpty
          ? '无'
          : context.customNote.trim(),
    };
    return template.replaceAllMapped(_placeholderPattern, (match) {
      final name = match.group(1)!;
      return values[name] ?? match.group(0)!;
    });
  }

  /// 统计模板中已使用的已知占位符数量（编辑页提示用）。
  static int countKnownPlaceholders(String template) {
    return extractPlaceholders(template)
        .where(_knownNames.contains)
        .length;
  }

  /// 系统锁定层：严格 JSON 输出契约 + 防幻觉 / 兜底 / 语言约束。
  static const String lockedLayer = '''
【系统约束 · 客户端锁定层，不可编辑】
你是严谨的沟通训练评估引擎。请遵守以下规则：
1. 仅依据本次提供的音频或转写内容进行评估，不得编造未出现的信息；无法判断的内容请如实说明。
2. 你的输出必须且只能是一个合法的 JSON 对象：不要使用 Markdown 代码块，不要在 JSON 前后添加任何解释文字。
3. JSON 字段契约（键名必须完全一致）：
{
  "overallScore": 0 到 100 的整数，综合得分,
  "summary": "一句话核心诊断，不超过 60 字",
  "dimensionScores": [
    {"name": "维度名称，必须逐字来自考核维度清单", "score": 0 到 100 的整数, "comment": "一句简评"}
  ],
  "transcript": "完整的转写稿；若输入是音频，请先忠实转写再评估",
  "strengths": ["亮点 1", "亮点 2"],
  "issues": [
    {"category": "问题类别", "severity": "high 或 medium 或 low", "quote": "原句摘录", "problem": "问题说明", "suggestion": "可直接照做的改法"}
  ],
  "rewrittenSample": "结合本场景风格优化后的示范表达（可直接背下来复用）",
  "actionItems": ["下次开口立即可执行的行动建议 1", "行动建议 2"]
}
4. dimensionScores 必须逐一覆盖考核维度清单中的每一个维度，不得遗漏或新增维度。
5. issues 至少 1 条、最多 6 条；quote 必须摘自转写稿原句；suggestion 必须具体可执行。
6. 所有内容使用简体中文；分数须客观、有区分度，避免全部给出相同分数。
7. 若音频无法识别或内容为空，仍按上述结构返回，overallScore 置 0，并在 summary 中说明原因。
''';

  /// 最终请求 Prompt = 渲染后的可编辑层 + 系统锁定层。
  static String buildFinalPrompt(String renderedEditablePrompt) {
    final editable = renderedEditablePrompt.trimRight();
    return '$editable\n\n$lockedLayer';
  }

  /// 编辑页只读预览：展示最终拼接效果。
  static String preview(String template, PromptContext context) {
    return buildFinalPrompt(renderTemplate(template, context));
  }
}
