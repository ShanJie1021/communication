import '../../../core/database/app_database.dart';
import '../../analysis/domain/analysis_models.dart';

/// 追问对话的角色常量（与 follow_up_messages.role 对应）。
class FollowUpRole {
  FollowUpRole._();

  static const String user = 'user';
  static const String assistant = 'assistant';
}

/// 一次追问的模型回复。
class FollowUpReply {
  const FollowUpReply({
    required this.text,
    required this.modelName,
    required this.provider,
  });

  final String text;
  final String modelName;
  final String provider;
}

/// 发送给大模型的历史条数上限（system 消息之外），避免上下文无限增长。
const int kFollowUpHistoryLimit = 16;

/// 单条历史消息 / 报告片段的字符上限。
const int kFollowUpMessageMaxChars = 4000;

/// 单条用户追问的字符上限。
const int kFollowUpQuestionMaxChars = 2000;

/// 截断过长文本，保留开头并标注已截断。
String clipPromptText(String text, int maxChars) {
  final trimmed = text.trim();
  if (maxChars <= 0 || trimmed.length <= maxChars) return trimmed;
  return '${trimmed.substring(0, maxChars)}…（已截断）';
}

/// 把持久化的追问记录裁剪为最近若干条有效对话，供各模型通道复用。
List<Map<String, String>> recentFollowUpTurns(
  List<FollowUpMessageRow> history, {
  int limit = kFollowUpHistoryLimit,
}) {
  final valid = history
      .where(
        (m) =>
            (m.role == FollowUpRole.user || m.role == FollowUpRole.assistant) &&
            m.content.trim().isNotEmpty,
      )
      .toList();
  final sliced = limit > 0 && valid.length > limit
      ? valid.sublist(valid.length - limit)
      : valid;
  return [
    for (final m in sliced)
      {
        'role': m.role,
        'content': clipPromptText(m.content, kFollowUpMessageMaxChars),
      },
  ];
}

/// Gemini 的 contents：role 为 user / model；首条必须是 user，连续同角色合并。
List<Map<String, dynamic>> geminiFollowUpContents(
  List<Map<String, String>> turns,
) {
  final roles = <String>[];
  final texts = <String>[];
  for (final turn in turns) {
    final role = turn['role'] == FollowUpRole.assistant ? 'model' : 'user';
    final text = (turn['content'] ?? '').trim();
    if (text.isEmpty) continue;
    if (roles.isEmpty && role != 'user') continue;
    if (roles.isNotEmpty && roles.last == role) {
      texts[texts.length - 1] = '${texts.last}\n\n$text';
    } else {
      roles.add(role);
      texts.add(text);
    }
  }
  return [
    for (var i = 0; i < roles.length; i++)
      {
        'role': roles[i],
        'parts': [
          {'text': texts[i]},
        ],
      },
  ];
}

/// 构建追问对话的 system 提示：把本次复盘报告与转写稿交给模型作为事实依据。
String buildFollowUpSystemPrompt({
  required String scenarioName,
  required String purposeLabel,
  required String questionText,
  required String customNote,
  required AnalysisResult report,
}) {
  final buffer = StringBuffer()
    ..writeln('你是一位专业、耐心的沟通教练，刚刚完成了用户这次练习的复盘。现在用户在报告页继续向你追问，请结合下面的复盘报告和转写稿回答。')
    ..writeln()
    ..writeln('【场景】$scenarioName（$purposeLabel）')
    ..writeln(
      '【题目】${questionText.trim().isEmpty ? '自由表达' : questionText.trim()}',
    )
    ..writeln(
      '【补充备注】${customNote.trim().isEmpty ? '无' : clipPromptText(customNote, 600)}',
    )
    ..writeln('【综合得分】${report.overallScore} 分')
    ..writeln(
      '【一句话总结】${report.summary.trim().isEmpty ? '（无）' : clipPromptText(report.summary, 800)}',
    );

  if (report.dimensionScores.isNotEmpty) {
    buffer.writeln('【维度得分】');
    for (final d in report.dimensionScores) {
      final comment = clipPromptText(d.comment, 300);
      buffer.writeln('- ${d.name}：${d.score} 分${comment.isEmpty ? '' : '；$comment'}');
    }
  }

  buffer
    ..writeln('【转写稿】')
    ..writeln(
      report.transcript.trim().isEmpty
          ? '（无）'
          : clipPromptText(report.transcript, 4000),
    );

  if (report.issues.isNotEmpty) {
    buffer.writeln('【问题诊断】');
    for (var i = 0; i < report.issues.length; i++) {
      final issue = report.issues[i];
      buffer.writeln(
        '${i + 1}. [${issue.severity.label}/${issue.category.trim().isEmpty ? '综合' : issue.category.trim()}] '
        '原句：“${clipPromptText(issue.quote, 400)}” '
        '问题：${clipPromptText(issue.problem, 600)} '
        '建议：${clipPromptText(issue.suggestion, 600)}',
      );
    }
  }

  if (report.strengths.isNotEmpty) {
    buffer.writeln('【做得好的地方】');
    for (final s in report.strengths) {
      buffer.writeln('- ${clipPromptText(s, 400)}');
    }
  }

  if (report.rewrittenSample.trim().isNotEmpty) {
    buffer
      ..writeln('【改写示范】')
      ..writeln(clipPromptText(report.rewrittenSample, 2500));
  }

  if (report.actionItems.isNotEmpty) {
    buffer.writeln('【行动清单】');
    for (var i = 0; i < report.actionItems.length; i++) {
      buffer.writeln('${i + 1}. ${clipPromptText(report.actionItems[i], 400)}');
    }
  }

  buffer
    ..writeln()
    ..writeln('回答要求：')
    ..writeln('- 用简体中文直接回答，先给结论或可照着说的句子，再解释原因；一般控制在 300 字以内，除非用户要求写稿或详细展开。')
    ..writeln('- 只依据上面的报告、转写稿和对话作答；报告里没有的信息（例如音色、音量、停顿）不要编造，可以请用户补充。')
    ..writeln('- 用户要求改写、给话术或模拟练习时，给出可以直接照着说的完整句子，并说明关键改动。')
    ..writeln('- 不要重复整份报告，不要输出 JSON，也不要用代码块包裹整段回答。');
  return buffer.toString().trim();
}

/// 报告页 / 对话页的空状态建议追问：按本次报告内容生成，点击即可直接发送。
List<String> followUpSuggestions(AnalysisResult report) {
  final suggestions = <String>[];
  if (report.issues.isNotEmpty) {
    final category = report.issues.first.category.trim();
    suggestions.add(
      category.isEmpty ? '第一处问题具体该怎么改？' : '「$category」这处问题具体该怎么改？',
    );
  }
  if (report.rewrittenSample.trim().isNotEmpty) {
    suggestions.add('把改写示范改得更口语、更好背一些');
  }
  suggestions.add('下一场沟通前，我该重点练什么？');
  if (suggestions.length < 2) {
    suggestions.add('这份复盘里，我最该先改哪一点？');
  }
  return suggestions;
}
