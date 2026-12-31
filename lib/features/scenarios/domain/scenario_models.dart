import 'dart:convert';

/// 一个考核维度：名称、相对权重（1–100 的相对值）与可选说明。
class RubricDimension {
  const RubricDimension({
    required this.name,
    required this.weight,
    this.hint = '',
  });

  final String name;
  final int weight;
  final String hint;

  RubricDimension copyWith({String? name, int? weight, String? hint}) {
    return RubricDimension(
      name: name ?? this.name,
      weight: weight ?? this.weight,
      hint: hint ?? this.hint,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'weight': weight,
        if (hint.isNotEmpty) 'hint': hint,
      };

  factory RubricDimension.fromJson(Map<String, dynamic> json) {
    return RubricDimension(
      name: (json['name'] ?? '').toString().trim(),
      weight: _toInt(json['weight'], fallback: 20).clamp(1, 100),
      hint: (json['hint'] ?? json['description'] ?? '').toString().trim(),
    );
  }

  static int _toInt(Object? value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value.trim()) ?? fallback;
    return fallback;
  }
}

/// 场景的考核维度集合解析 / 编码辅助。
class RubricCodec {
  RubricCodec._();

  static List<RubricDimension> decode(String? json) {
    if (json == null || json.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(json);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => RubricDimension.fromJson(Map<String, dynamic>.from(e)))
          .where((e) => e.name.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static String encode(List<RubricDimension> rubric) {
    return jsonEncode(rubric.map((e) => e.toJson()).toList());
  }

  /// 把维度与权重归一化为百分比（总和为 100）。
  static List<int> normalizedPercents(List<RubricDimension> rubric) {
    if (rubric.isEmpty) return const [];
    final total = rubric.fold<int>(0, (sum, d) => sum + d.weight);
    if (total <= 0) {
      final base = 100 ~/ rubric.length;
      return [for (var i = 0; i < rubric.length; i++) i == 0 ? 100 - base * (rubric.length - 1) : base];
    }
    final raw = rubric.map((d) => d.weight * 100 / total).toList();
    final floors = raw.map((e) => e.floor()).toList();
    var remaining = 100 - floors.fold<int>(0, (a, b) => a + b);
    // 余数按小数部分从大到小分配，保证合计为 100。
    final order = List<int>.generate(raw.length, (i) => i)
      ..sort((a, b) => (raw[b] - floors[b]).compareTo(raw[a] - floors[a]));
    var idx = 0;
    while (remaining > 0 && order.isNotEmpty) {
      floors[order[idx % order.length]] += 1;
      remaining -= 1;
      idx += 1;
    }
    return floors;
  }

  /// 生成注入 {{rubric_list}} 的文本清单。
  static String renderList(List<RubricDimension> rubric) {
    if (rubric.isEmpty) return '';
    final percents = normalizedPercents(rubric);
    final buffer = StringBuffer();
    for (var i = 0; i < rubric.length; i++) {
      final d = rubric[i];
      buffer.write('- ${d.name}（占比 ${percents[i]}%）');
      if (d.hint.isNotEmpty) buffer.write('：${d.hint}');
      if (i != rubric.length - 1) buffer.write('\n');
    }
    return buffer.toString();
  }
}

/// 场景编辑页的表单模型。
class ScenarioDraft {
  const ScenarioDraft({
    required this.name,
    required this.description,
    required this.iconKey,
    required this.accentColor,
    required this.rubric,
    required this.promptTemplate,
    required this.samplePrompts,
    required this.realtimeSystemPrompt,
  });

  final String name;
  final String description;
  final String iconKey;
  final String accentColor;
  final List<RubricDimension> rubric;
  final String promptTemplate;
  final List<String> samplePrompts;
  final String realtimeSystemPrompt;

  ScenarioDraft copyWith({
    String? name,
    String? description,
    String? iconKey,
    String? accentColor,
    List<RubricDimension>? rubric,
    String? promptTemplate,
    List<String>? samplePrompts,
    String? realtimeSystemPrompt,
  }) {
    return ScenarioDraft(
      name: name ?? this.name,
      description: description ?? this.description,
      iconKey: iconKey ?? this.iconKey,
      accentColor: accentColor ?? this.accentColor,
      rubric: rubric ?? this.rubric,
      promptTemplate: promptTemplate ?? this.promptTemplate,
      samplePrompts: samplePrompts ?? this.samplePrompts,
      realtimeSystemPrompt: realtimeSystemPrompt ?? this.realtimeSystemPrompt,
    );
  }

  /// 保存前校验，返回人类可读的错误信息；通过时返回 null。
  String? validate() {
    if (name.trim().isEmpty) return '请填写场景名称';
    if (name.trim().length > 24) return '场景名称建议不超过 24 个字';
    if (rubric.isEmpty) return '至少保留 1 个考核维度';
    if (rubric.length > 8) return '考核维度最多 8 个';
    for (final d in rubric) {
      if (d.name.trim().isEmpty) return '考核维度名称不能为空';
      if (d.weight < 1 || d.weight > 100) return '权重需在 1–100 之间';
    }
    final names = rubric.map((d) => d.name.trim()).toList();
    if (names.toSet().length != names.length) return '考核维度名称不能重复';
    if (promptTemplate.trim().isEmpty) return 'Prompt 内容不能为空';
    if (samplePrompts.any((e) => e.trim().length > 120)) {
      return '单条引导题目不超过 120 字';
    }
    return null;
  }
}

/// 可选场景图标（与 UI 层映射）。
const List<String> kScenarioIconKeys = [
  'graduation-cap',
  'landmark',
  'briefcase',
  'presentation',
  'handshake',
  'message-circle',
  'mic',
  'users',
];

/// 可选主题色。
const List<String> kScenarioAccentColors = [
  '#4F6BFF',
  '#C4453C',
  '#1E9E8A',
  '#D9822B',
  '#9B4FD6',
  '#2F7FD6',
  '#C2557A',
  '#5B6B7F',
];

List<String> decodeStringList(String? json) {
  if (json == null || json.trim().isEmpty) return const [];
  try {
    final decoded = jsonDecode(json);
    if (decoded is! List) return const [];
    return decoded.map(_stringItem).where((e) => e.trim().isNotEmpty).toList();
  } catch (_) {
    return const [];
  }
}

/// 把列表条目统一成字符串：兼容旧数据 / 模型偶发返回的 `{'text': ...}` 形态对象。
String _stringItem(Object? e) {
  if (e is Map) {
    for (final key in const ['text', 'content', 'value', 'title']) {
      final v = e[key];
      if (v != null) return v.toString();
    }
    return '';
  }
  return e.toString();
}

String encodeStringList(List<String> values) {
  return jsonEncode(values.map((e) => e.trim()).where((e) => e.isNotEmpty).toList());
}

int hexToArgb(String hex, {int fallback = 0xFF4F6BFF}) {
  final cleaned = hex.replaceAll('#', '').trim();
  if (cleaned.length == 6) {
    final value = int.tryParse('FF$cleaned', radix: 16);
    if (value != null) return value;
  }
  if (cleaned.length == 8) {
    final value = int.tryParse(cleaned, radix: 16);
    if (value != null) return value;
  }
  return fallback;
}
