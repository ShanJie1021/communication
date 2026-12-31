part of '../result_page.dart';

// 总分卡与报告后的「继续和 AI 聊」入口。

extension _ResultScoreView on _ResultPageState {
  Widget _buildScoreCard(
    PracticeSessionRow session,
    ScenarioRow? scenario,
    AnalysisResultRow selected,
    AnalysisResult parsed,
    List<AnalysisResultRow> results,
    int index,
    int? delta,
  ) {
    final score = parsed.overallScore;
    final color = scoreColor(score);
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TagPill(
              label: scoreLabel(score),
              icon: LucideIcons.star,
              color: color,
            ),
            if (delta != null)
              TagPill(
                label: delta == 0
                    ? '与上一版持平'
                    : (delta > 0 ? '较上一版 +$delta 分' : '较上一版 $delta 分'),
                icon: delta > 0
                    ? LucideIcons.chevronUp
                    : (delta < 0 ? LucideIcons.chevronDown : LucideIcons.x),
                color: delta > 0
                    ? AppPalette.success
                    : (delta < 0 ? AppPalette.danger : AppPalette.inkSoft),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          parsed.summary.trim().isEmpty
              ? '本次分析没有返回一句话总结。'
              : parsed.summary.trim(),
          style: AppText.body.copyWith(
            fontSize: 15.5,
            fontWeight: FontWeight.w600,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${scenario?.name ?? '未知场景'} · Prompt v${selected.promptVersionUsed} · ${formatDateTime(selected.createdAt)}',
          style: AppText.caption,
        ),
      ],
    );

    return SectionCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 340) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ScoreRing(score: score, size: 104, stroke: 9),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TagPill(
                            label: '综合表现 · ${scoreLabel(score)}',
                            icon: LucideIcons.star,
                            color: color,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '本次分析共 ${parsed.issues.length} 处待改进',
                            style: AppText.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                info,
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ScoreRing(score: score, size: 128, stroke: 10),
              const SizedBox(width: 18),
              Expanded(child: info),
            ],
          );
        },
      ),
    );
  }

  /// 报告页的 AI 追问入口：跳到绑定当前分析版本的对话页；点建议问题会直接作为首条追问发送。
  Widget _buildFollowUpEntry(
    PracticeSessionRow session,
    AnalysisResultRow selected,
    AnalysisResult parsed,
  ) {
    final suggestions = followUpSuggestions(parsed);

    void open([String? ask]) {
      final base = '/sessions/${session.id}/chat?resultId=${selected.id}';
      context.push(
        ask == null
            ? base
            : '$base&ask=${Uri.encodeQueryComponent(ask)}',
      );
    }

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '还想追问？和 AI 接着聊',
            icon: LucideIcons.messageCircleMore,
            subtitle: 'AI 已读完这份报告和转写稿，可以继续追问、改写话术或模拟练习。',
          ),
          const AppGap(12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in suggestions)
                ChoicePill(
                  label: s,
                  selected: false,
                  icon: LucideIcons.sparkles,
                  onTap: () => open(s),
                ),
            ],
          ),
          const AppGap(16),
          PrimaryButton(
            label: '继续和 AI 聊',
            icon: LucideIcons.messageCircleMore,
            onTap: () => open(),
          ),
        ],
      ),
    );
  }
}
