part of '../result_page.dart';

// 报告页骨架：空态 / 尚未分析 / 报告主列表。

extension _ResultReportView on _ResultPageState {
  Widget _buildNoResult(PracticeSessionRow session) {
    final err = _friendlyError(session.errorMessage);
    final hasError = session.errorMessage.trim().isNotEmpty;
    final purpose = SessionPurpose.parse(session.purpose);
    return PageScroll(
      maxWidth: 640,
      bottomPadding: 56,
      child: SectionCard(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: (hasError ? AppPalette.danger : AppPalette.brandDeep)
                    .withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasError ? LucideIcons.circleAlert : LucideIcons.sparkles,
                size: 26,
                color: hasError ? AppPalette.danger : AppPalette.brandDeep,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hasError ? '这次分析没有完成' : '还没有生成${purpose.reportTitle}',
              style: AppText.h2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              hasError
                  ? '音频与本次会话已保留，你可以直接重试，不会重复创建记录。'
                  : '音频已保存，但还没有生成${purpose.reportTitle}。',
              style: AppText.caption,
              textAlign: TextAlign.center,
            ),
            if (hasError) ...[
              const SizedBox(height: 14),
              GlassWell(
                tint: AppPalette.danger,
                borderColor: AppPalette.danger.withValues(alpha: 0.22),
                child: Text(
                  err,
                  style: AppText.bodySoft.copyWith(
                    fontSize: 13.5,
                    height: 1.6,
                    color: AppPalette.ink,
                  ),
                ),
              ),
            ],
            const AppGap(18),
            PrimaryButton(
              label: _reanalyzing
                  ? '正在分析…'
                  : (hasError ? purpose.retryLabel : purpose.actionLabel),
              icon: hasError ? LucideIcons.refreshCw : LucideIcons.sparkles,
              loading: _reanalyzing,
              onTap: () => _runAnalyze(override: false),
            ),
            if (_reanalyzing) ...[
              const AppGap(10),
              SecondaryButton(
                label: '取消分析',
                icon: LucideIcons.x,
                expand: true,
                compact: true,
                foreground: AppPalette.danger,
                onTap: _cancelReanalyze,
              ),
            ],
            const AppGap(12),
            SecondaryButton(
              label: '返回',
              icon: LucideIcons.arrowLeft,
              expand: true,
              enabled: !_reanalyzing,
              onTap: () => context.go('/history'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReport(
    PracticeSessionRow session,
    ScenarioRow? scenario,
    List<AnalysisResultRow> results,
  ) {
    final index = _effectiveIndex(results);
    final selected = results[index];
    final parsed = AnalysisResult.fromRow(selected);
    final previous = index + 1 < results.length ? results[index + 1] : null;
    final delta = previous == null
        ? null
        : selected.overallScore - previous.overallScore;
    final seed = (scenario?.promptTemplate.trim().isNotEmpty ?? false)
        ? scenario!.promptTemplate
        : (selected.promptSnapshot.trim().isNotEmpty
              ? selected.promptSnapshot
              : PromptComposer.lockedLayer);
    final latestError = _friendlyError(session.errorMessage);
    final hasLatestError = session.errorMessage.trim().isNotEmpty;

    return PageScroll(
      controller: _scroll,
      maxWidth: 800,
      bottomPadding: 64,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasLatestError && !_reanalyzing) ...[
            GlassWell(
              padding: const EdgeInsets.all(13),
              radius: 16,
              tint: AppPalette.warning,
              borderColor: AppPalette.warning.withValues(alpha: 0.3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    LucideIcons.triangleAlert,
                    size: 17,
                    color: AppPalette.warning,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '最近一次重析没有成功，下面仍展示上一版结果',
                          style: AppText.body.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          latestError,
                          style: AppText.caption.copyWith(
                            color: AppPalette.inkSoft,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const AppGap(16),
          ],
          if (results.length > 1) ...[
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CardHeader(
                    title: '分析版本',
                    icon: LucideIcons.history,
                    subtitle: '同一段音频的 ${results.length} 次分析，点击版本切换对比',
                    trailing: LinkButton(
                      label: '调整 Prompt 重析',
                      icon: LucideIcons.wandSparkles,
                      fontSize: 12.5,
                      onTap: _reanalyzing
                          ? null
                          : () => _openEditorFromTop(seed),
                    ),
                  ),
                  const AppGap(12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < results.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoicePill(
                              label:
                                  'v${results.length - i} · ${results[i].overallScore} 分',
                              icon: results[i].isLatest == 1
                                  ? LucideIcons.star
                                  : null,
                              selected: i == index,
                              onTap: () => _setState(
                                () => _selectedResultId = results[i].id,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const AppGap(8),
                  Text(
                    'v${results.length - index} · ${formatDateTime(selected.createdAt)} · ${selected.provider}${selected.modelName.trim().isEmpty ? '' : ' / ${selected.modelName}'}',
                    style: AppText.caption,
                  ),
                ],
              ),
            ),
            const AppGap(16),
          ],
          _buildScoreCard(
            session,
            scenario,
            selected,
            parsed,
            results,
            index,
            delta,
          ),
          const AppGap(16),
          _buildFollowUpEntry(session, selected, parsed),
          const AppGap(16),
          _buildDimensionCard(parsed),
          const AppGap(16),
          _buildTranscriptCard(parsed),
          const AppGap(16),
          _buildIssuesCard(parsed),
          const AppGap(16),
          _buildStrengthsCard(parsed),
          const AppGap(16),
          _buildRewrittenCard(parsed),
          const AppGap(16),
          _buildActionsCard(parsed),
          const AppGap(16),
          _buildAudioCard(session),
          const AppGap(16),
          _buildMetaCard(session, scenario, selected),
          const AppGap(16),
          if (_showPromptEditor) ...[
            _buildPromptEditor(scenario),
            const AppGap(16),
          ],
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppPalette.ink.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        LucideIcons.wandSparkles,
                        size: 18,
                        color: AppPalette.inkSoft,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('对结果不满意？', style: AppText.h2),
                          const SizedBox(height: 2),
                          Text(
                            '基于同一段音频重析，新结果会作为新版本保存，旧版本仍可对比。',
                            style: AppText.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const AppGap(16),
                PrimaryButton(
                  label: _showPromptEditor ? '收起 Prompt 编辑' : '调整 Prompt 并重析',
                  icon: _showPromptEditor
                      ? LucideIcons.chevronDown
                      : LucideIcons.wandSparkles,
                  enabled: !_reanalyzing,
                  onTap: () => _toggleEditorFromBottom(seed),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
