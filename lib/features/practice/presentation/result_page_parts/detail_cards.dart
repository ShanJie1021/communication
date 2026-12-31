part of '../result_page.dart';

// 报告详情卡片：考核维度、转写稿、问题诊断、亮点、改写示范与行动清单。

extension _ResultDetailCards on _ResultPageState {
  Widget _buildDimensionCard(AnalysisResult parsed) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: '维度得分',
            icon: LucideIcons.barChart3,
            subtitle: '按场景考核维度逐项评分（0–100）',
          ),
          const AppGap(16),
          if (parsed.dimensionScores.isEmpty)
            const Text('本次分析没有返回维度得分。', style: AppText.caption)
          else
            for (var i = 0; i < parsed.dimensionScores.length; i++) ...[
              if (i > 0) const AppGap(16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      parsed.dimensionScores[i].name,
                      style: AppText.body.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${parsed.dimensionScores[i].score}',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.ink,
                      height: 1.1,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Text('分', style: AppText.caption),
                ],
              ),
              const SizedBox(height: 8),
              ScoreBar(score: parsed.dimensionScores[i].score),
              if (parsed.dimensionScores[i].comment.trim().isNotEmpty) ...[
                const SizedBox(height: 7),
                Text(
                  parsed.dimensionScores[i].comment.trim(),
                  style: AppText.bodySoft.copyWith(
                    fontSize: 13.5,
                    height: 1.55,
                  ),
                ),
              ],
            ],
        ],
      ),
    );
  }

  Widget _buildTranscriptCard(AnalysisResult parsed) {
    final transcript = parsed.transcript.trim();
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '转写稿',
            icon: LucideIcons.fileText,
            subtitle: '高亮部分为下方“问题诊断”引用的原句',
          ),
          const AppGap(12),
          if (transcript.isEmpty)
            const Text('本次分析没有返回转写稿。', style: AppText.caption)
          else
            GlassWell(
              padding: const EdgeInsets.all(14),
              child: SelectableText.rich(
                TextSpan(
                  style: AppText.body.copyWith(height: 1.8),
                  children: _highlightSpans(transcript, parsed.issues),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<InlineSpan> _highlightSpans(String transcript, List<IssueItem> issues) {
    final quotes =
        issues
            .map((e) => e.quote.trim())
            .where((q) => q.isNotEmpty)
            .toSet()
            .toList()
          ..sort((a, b) => b.length.compareTo(a.length));
    final spans = <InlineSpan>[];
    if (quotes.isEmpty) {
      spans.add(TextSpan(text: transcript));
      return spans;
    }
    var cursor = 0;
    var guard = 0;
    while (cursor < transcript.length && guard < 200) {
      guard += 1;
      var bestIndex = -1;
      String? bestQuote;
      for (final q in quotes) {
        final idx = transcript.indexOf(q, cursor);
        if (idx < 0) continue;
        if (bestIndex < 0 ||
            idx < bestIndex ||
            (idx == bestIndex && q.length > (bestQuote?.length ?? 0))) {
          bestIndex = idx;
          bestQuote = q;
        }
      }
      if (bestIndex < 0 || bestQuote == null) {
        spans.add(TextSpan(text: transcript.substring(cursor)));
        break;
      }
      if (bestIndex > cursor) {
        spans.add(TextSpan(text: transcript.substring(cursor, bestIndex)));
      }
      spans.add(
        TextSpan(
          text: bestQuote,
          style: const TextStyle(
            backgroundColor: Color(0xFFFFE7C2),
            fontWeight: FontWeight.w600,
            color: AppPalette.ink,
          ),
        ),
      );
      cursor = bestIndex + bestQuote.length;
    }
    return spans;
  }

  Widget _buildIssuesCard(AnalysisResult parsed) {
    final issues = parsed.issues;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: '问题诊断',
            icon: LucideIcons.circleAlert,
            subtitle: issues.isEmpty
                ? '本次分析没有列出具体问题'
                : '共 ${issues.length} 处，按严重程度标注',
          ),
          const AppGap(16),
          for (var i = 0; i < issues.length; i++) ...[
            if (i > 0) const AppGap(12),
            _IssueTile(index: i, issue: issues[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildStrengthsCard(AnalysisResult parsed) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '做得好的地方',
            icon: LucideIcons.sparkles,
            subtitle: '继续保持这些表达习惯',
          ),
          const AppGap(12),
          if (parsed.strengths.isEmpty)
            const Text('本次分析没有列出亮点。', style: AppText.caption)
          else
            for (var i = 0; i < parsed.strengths.length; i++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: i == parsed.strengths.length - 1 ? 0 : 10,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        LucideIcons.circleCheck,
                        size: 18,
                        color: AppPalette.success,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        parsed.strengths[i],
                        style: AppText.body.copyWith(height: 1.6),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildRewrittenCard(AnalysisResult parsed) {
    final sample = parsed.rewrittenSample.trim();
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: '改写示范',
            icon: LucideIcons.quote,
            subtitle: '结合本场景风格优化后的表达，可直接背下来复用',
            trailing: sample.isEmpty
                ? null
                : LinkButton(
                    label: '复制',
                    icon: LucideIcons.copy,
                    fontSize: 12.5,
                    onTap: () => _copy(sample),
                  ),
          ),
          const AppGap(12),
          if (sample.isEmpty)
            const Text('本次分析没有返回改写示范。', style: AppText.caption)
          else
            GlassWell(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              radius: 16,
              child: SelectableText(
                sample,
                style: AppText.body.copyWith(
                  height: 1.8,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionsCard(AnalysisResult parsed) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '下次开口行动清单',
            icon: LucideIcons.listChecks,
            subtitle: '下一次开口前，先记住这几件事',
          ),
          const AppGap(12),
          if (parsed.actionItems.isEmpty)
            const Text('本次分析没有返回行动建议。', style: AppText.caption)
          else
            for (var i = 0; i < parsed.actionItems.length; i++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: i == parsed.actionItems.length - 1 ? 0 : 12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppPalette.brandDeep.withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppPalette.brandDeep,
                          height: 1.0,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        parsed.actionItems[i],
                        style: AppText.body.copyWith(height: 1.6),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
