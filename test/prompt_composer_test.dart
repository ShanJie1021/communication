import 'package:communication/core/prompt/prompt_composer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const context = PromptContext(
    scenarioName: '考研复试',
    rubricList: '- 逻辑结构（占比 60%）\n- 语言表达（占比 40%）',
    questionText: '请做一段自我介绍',
    durationSec: 75,
    customNote: '语速放慢',
  );

  group('PromptComposer', () {
    test('extractPlaceholders 去重并保持出现顺序', () {
      const tpl = '{{question_text}} / {{ scenario_name }} / {{question_text}} / {{rubric_list}}';
      expect(PromptComposer.extractPlaceholders(tpl), ['question_text', 'scenario_name', 'rubric_list']);
    });

    test('unknownPlaceholders 只返回不支持的占位符', () {
      const tpl = '{{scenario_name}} {{foo}} {{ rubric_list }} {{bar_baz}} {{foo}}';
      expect(PromptComposer.unknownPlaceholders(tpl), ['foo', 'bar_baz']);
      expect(PromptComposer.countKnownPlaceholders(tpl), 2);
    });

    test('renderTemplate 替换全部已知占位符', () {
      const tpl = '场景：{{scenario_name}}\n维度：{{rubric_list}}\n题目：{{question_text}}\n时长：{{ duration_sec }} 秒\n备注：{{custom_note}}';
      final out = PromptComposer.renderTemplate(tpl, context);
      expect(out, contains('场景：考研复试'));
      expect(out, contains('题目：请做一段自我介绍'));
      expect(out, contains('时长：75 秒'));
      expect(out, contains('备注：语速放慢'));
      expect(out, contains('逻辑结构'));
      expect(out, isNot(contains('{{')));
    });

    test('renderTemplate 对空值使用兜底文案，未知占位符原样保留', () {
      const empty = PromptContext(scenarioName: '  ', rubricList: '', questionText: '', durationSec: 0, customNote: '');
      final out = PromptComposer.renderTemplate(
        '{{scenario_name}}|{{rubric_list}}|{{question_text}}|{{duration_sec}}|{{custom_note}}|{{mystery}}',
        empty,
      );
      expect(out, '未命名场景|（未配置考核维度，请按整体沟通表现评估）|自由表达|0|无|{{mystery}}');
    });

    test('buildFinalPrompt 拼接可编辑层与系统锁定层', () {
      final finalPrompt = PromptComposer.buildFinalPrompt('可编辑层内容  \n');
      expect(finalPrompt.startsWith('可编辑层内容\n\n'), isTrue);
      expect(finalPrompt.endsWith(PromptComposer.lockedLayer), isTrue);
      expect(finalPrompt, contains('"overallScore"'));
      expect(PromptComposer.preview('{{question_text}}', context), contains('请做一段自我介绍'));
      expect(PromptComposer.preview('{{question_text}}', context), contains(PromptComposer.lockedLayer));
    });
  });
}
