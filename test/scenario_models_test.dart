import 'package:communication/features/scenarios/domain/scenario_models.dart';
import 'package:flutter_test/flutter_test.dart';

ScenarioDraft _draft({
  String name = '产品路演',
  List<RubricDimension> rubric = const [
    RubricDimension(name: '逻辑结构', weight: 60, hint: '主线清晰'),
    RubricDimension(name: '语言表达', weight: 40),
  ],
  String promptTemplate = '场景：{{scenario_name}}',
  List<String> samplePrompts = const ['请用一分钟介绍你的项目'],
}) {
  return ScenarioDraft(
    name: name,
    description: '向投资人介绍产品',
    iconKey: 'briefcase',
    accentColor: '#4F6BFF',
    rubric: rubric,
    promptTemplate: promptTemplate,
    samplePrompts: samplePrompts,
    realtimeSystemPrompt: '你是投资人',
  );
}

void main() {
  group('ScenarioDraft.validate', () {
    test('合法草稿通过校验', () {
      expect(_draft().validate(), isNull);
    });

    test('名称不能为空、不能超过 24 个字、会先做 trim', () {
      expect(_draft(name: '   ').validate(), contains('场景名称'));
      expect(_draft(name: 'a' * 25).validate(), contains('24'));
      expect(_draft(name: 'a' * 24).validate(), isNull);
      expect(_draft(name: '  路演  ').validate(), isNull);
    });

    test('考核维度数量 1–8，权重 1–100，名称不可为空或重复', () {
      expect(_draft(rubric: const []).validate(), contains('至少保留 1 个'));
      expect(
        _draft(rubric: List.generate(9, (i) => RubricDimension(name: '维度$i', weight: 10))).validate(),
        contains('最多 8 个'),
      );
      expect(_draft(rubric: const [RubricDimension(name: '  ', weight: 10)]).validate(), contains('名称不能为空'));
      expect(_draft(rubric: const [RubricDimension(name: '逻辑', weight: 0)]).validate(), contains('权重'));
      expect(_draft(rubric: const [RubricDimension(name: '逻辑', weight: 101)]).validate(), contains('权重'));
      expect(
        _draft(rubric: const [RubricDimension(name: '逻辑', weight: 50), RubricDimension(name: ' 逻辑 ', weight: 50)]).validate(),
        contains('不能重复'),
      );
    });

    test('Prompt 模板不能为空，单条引导题目不超过 120 字', () {
      expect(_draft(promptTemplate: '   ').validate(), contains('Prompt'));
      expect(_draft(samplePrompts: ['a' * 121]).validate(), contains('120'));
      expect(_draft(samplePrompts: ['a' * 120]).validate(), isNull);
    });
  });

  group('RubricCodec', () {
    test('encode / decode 往返并忽略非法数据', () {
      const rubric = [
        RubricDimension(name: '逻辑结构', weight: 60, hint: '主线清晰'),
        RubricDimension(name: '语言表达', weight: 40),
      ];
      final decoded = RubricCodec.decode(RubricCodec.encode(rubric));
      expect(decoded.length, 2);
      expect(decoded[0].name, '逻辑结构');
      expect(decoded[0].weight, 60);
      expect(decoded[0].hint, '主线清晰');
      expect(decoded[1].hint, isEmpty);
      expect(decoded[1].toJson().containsKey('hint'), isFalse);
      expect(RubricCodec.decode(null), isEmpty);
      expect(RubricCodec.decode('not-json'), isEmpty);
      expect(RubricCodec.decode('{"a":1}'), isEmpty);
      expect(RubricCodec.decode('[{"weight": 200}, {"name": "  ", "weight": 10}]'), isEmpty);
    });

    test('fromJson 对权重做默认值与边界处理', () {
      expect(RubricDimension.fromJson({'name': '表达'}).weight, 20);
      expect(RubricDimension.fromJson({'name': '表达', 'weight': '35'}).weight, 35);
      expect(RubricDimension.fromJson({'name': '表达', 'weight': 999}).weight, 100);
      expect(RubricDimension.fromJson({'name': '表达', 'weight': -5}).weight, 1);
      expect(RubricDimension.fromJson({'name': '表达', 'description': '旧字段说明'}).hint, '旧字段说明');
    });

    test('normalizedPercents 总和恒为 100', () {
      expect(RubricCodec.normalizedPercents(const []), isEmpty);
      expect(RubricCodec.normalizedPercents(const [RubricDimension(name: 'a', weight: 5)]), [100]);
      final third = RubricCodec.normalizedPercents(const [
        RubricDimension(name: 'a', weight: 1),
        RubricDimension(name: 'b', weight: 1),
        RubricDimension(name: 'c', weight: 1),
      ]);
      expect(third.reduce((a, b) => a + b), 100);
      expect(third, [34, 33, 33]);
      expect(
        RubricCodec.normalizedPercents(const [
          RubricDimension(name: 'a', weight: 30),
          RubricDimension(name: 'b', weight: 25),
          RubricDimension(name: 'c', weight: 25),
          RubricDimension(name: 'd', weight: 20),
        ]),
        [30, 25, 25, 20],
      );
      final zero = RubricCodec.normalizedPercents(const [
        RubricDimension(name: 'a', weight: 0),
        RubricDimension(name: 'b', weight: 0),
        RubricDimension(name: 'c', weight: 0),
      ]);
      expect(zero.reduce((a, b) => a + b), 100);
    });

    test('renderList 包含名称、归一化占比与说明', () {
      final text = RubricCodec.renderList(const [
        RubricDimension(name: '逻辑结构', weight: 60, hint: '主线清晰'),
        RubricDimension(name: '语言表达', weight: 40),
      ]);
      expect(text, '- 逻辑结构（占比 60%）：主线清晰\n- 语言表达（占比 40%）');
      expect(RubricCodec.renderList(const []), isEmpty);
    });
  });

  group('其他工具', () {
    test('decodeStringList / encodeStringList 过滤空值并往返', () {
      final encoded = encodeStringList(['  第一题 ', '', '  ', '第二题']);
      expect(decodeStringList(encoded), ['第一题', '第二题']);
      expect(decodeStringList(null), isEmpty);
      expect(decodeStringList('bad'), isEmpty);
      expect(decodeStringList('{"a": 1}'), isEmpty);
      // 兼容对象形态条目（旧数据 / 模型偶发返回 {"text": ...}）。
      expect(decodeStringList('[{"text":"对象条目"},{"content":"内容字段"},"纯字符串",{"other":1}]'), ['对象条目', '内容字段', '纯字符串']);
    });

    test('hexToArgb 解析 6 位色值并回退', () {
      expect(hexToArgb('#4F6BFF'), 0xFF4F6BFF);
      expect(hexToArgb('4f6bff'), 0xFF4F6BFF);
      expect(hexToArgb('bad', fallback: 0xFF112233), 0xFF112233);
      final copy = _draft().copyWith(name: '新名称', samplePrompts: const []);
      expect(copy.name, '新名称');
      expect(copy.samplePrompts, isEmpty);
      expect(copy.rubric.length, 2);
      expect(copy.realtimeSystemPrompt, '你是投资人');
    });
  });
}
