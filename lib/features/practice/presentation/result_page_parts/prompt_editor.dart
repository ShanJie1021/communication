part of '../result_page.dart';

// 音频回放、报告元信息与「调整 Prompt 并重析」编辑器。

extension _ResultPromptEditor on _ResultPageState {
  Widget _buildAudioCard(PracticeSessionRow session) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '原音频',
            icon: LucideIcons.volume2,
            subtitle: '回放本次复盘或预训练的录音 / 上传文件',
          ),
          const AppGap(12),
          _SessionAudioCard(
            audioRef: session.audioRef,
            mimeType: session.audioMime,
            durationMs: session.durationMs,
          ),
        ],
      ),
    );
  }

  Widget _buildMetaCard(
    PracticeSessionRow session,
    ScenarioRow? scenario,
    AnalysisResultRow selected,
  ) {
    final snapshot = selected.promptSnapshot.trim();
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '本次分析信息',
            icon: LucideIcons.info,
            subtitle: '便于复现与对比的元数据',
          ),
          const AppGap(12),
          _metaRow(
            '用途',
            SessionPurpose.parse(session.purpose) == SessionPurpose.review
                ? '复盘 · 回看已发生的沟通'
                : '预训练 · 为重要沟通预演',
          ),
          _metaRow('使用场景', scenario?.name ?? '未知场景'),
          _metaRow(
            '本次题目',
            session.title.trim().isEmpty ? '自由表达' : session.title.trim(),
          ),
          _metaRow(
            '补充备注',
            session.customNote.trim().isEmpty ? '无' : session.customNote.trim(),
          ),
          _metaRow(
            '音频来源',
            '${AudioSourceType.parse(session.sourceType).label} · ${formatDurationMs(session.durationMs)} · ${formatBytes(session.fileSizeBytes)}',
          ),
          _metaRow(
            '分析通道',
            '${selected.provider}${selected.modelName.trim().isEmpty ? '' : ' / ${selected.modelName}'}',
          ),
          _metaRow(
            '模型耗时',
            selected.latencyMs > 0
                ? '${(selected.latencyMs / 1000).toStringAsFixed(1)} 秒'
                : '—',
          ),
          _metaRow('Prompt 版本', 'v${selected.promptVersionUsed}'),
          _metaRow('分析时间', formatFullDateTime(selected.createdAt)),
          const Divider(height: 22, color: AppPalette.line),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () =>
                _setState(() => _showPromptSnapshot = !_showPromptSnapshot),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(
                    LucideIcons.fileText,
                    size: 16,
                    color: AppPalette.inkSoft,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('查看本版本使用的 Prompt 快照', style: AppText.bodySoft),
                  ),
                  Icon(
                    _showPromptSnapshot
                        ? LucideIcons.chevronUp
                        : LucideIcons.chevronDown,
                    size: 18,
                    color: AppPalette.inkFaint,
                  ),
                ],
              ),
            ),
          ),
          if (_showPromptSnapshot) ...[
            const AppGap(10),
            GlassWell(
              padding: const EdgeInsets.all(13),
              child: SelectableText(
                snapshot.isEmpty ? '（该版本没有保存 Prompt 快照）' : snapshot,
                style: AppText.bodySoft.copyWith(
                  fontSize: 12.5,
                  height: 1.65,
                  color: AppPalette.ink,
                ),
              ),
            ),
            const AppGap(6),
            const Text(
              '以上为渲染占位符后的可编辑层；请求时还会自动追加只读的系统锁定层。',
              style: AppText.caption,
            ),
          ],
        ],
      ),
    );
  }

  Widget _metaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 78, child: Text(label, style: AppText.caption)),
          Expanded(
            child: Text(
              value,
              style: AppText.bodySoft.copyWith(fontSize: 13.5, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromptEditor(ScenarioRow? scenario) {
    final template = _promptController.text;
    final unknown = PromptComposer.unknownPlaceholders(template);
    final rubricCount = RubricCodec.decode(scenario?.rubricJson).length;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: '调整 Prompt 并重析',
            icon: LucideIcons.wandSparkles,
            subtitle: '仅对本次重析生效，不会改动场景保存的 Prompt；系统锁定层保持不变',
            trailing: IconButton(
              tooltip: '收起',
              onPressed: _reanalyzing
                  ? null
                  : () => _setState(() {
                      _showPromptEditor = false;
                      _reanalyzeError = null;
                    }),
              icon: const Icon(
                LucideIcons.x,
                size: 18,
                color: AppPalette.inkFaint,
              ),
            ),
          ),
          const AppGap(12),
          const FieldLabel(label: '插入占位符', hint: '点击插入到光标处'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final v in kPromptVariables)
                Tooltip(
                  message: v.description,
                  child: ChoicePill(
                    label: v.token,
                    icon: LucideIcons.plus,
                    selected: false,
                    onTap: _reanalyzing ? () {} : () => _insertVariable(v),
                  ),
                ),
            ],
          ),
          const AppGap(12),
          AppTextField(
            controller: _promptController,
            hint: '可编辑层 Prompt 模板…',
            maxLines: 12,
            minLines: 8,
            enabled: !_reanalyzing,
            onChanged: (_) => _setState(() {}),
          ),
          const AppGap(8),
          Text(
            '将沿用场景当前的 ${rubricCount > 0 ? rubricCount : '全部'} 个考核维度；重析时会先按模板渲染占位符，再追加只读的系统锁定层。',
            style: AppText.caption,
          ),
          if (unknown.isNotEmpty) ...[
            const AppGap(10),
            GlassWell(
              padding: const EdgeInsets.all(11),
              radius: 14,
              tint: AppPalette.danger,
              borderColor: AppPalette.danger.withValues(alpha: 0.25),
              child: Text(
                '不支持的占位符：${unknown.map((e) => '{{$e}}').join('、')}。它们不会被替换，请修正或删除后再重析。',
                style: AppText.caption.copyWith(color: AppPalette.danger),
              ),
            ),
          ],
          if (_reanalyzeError != null) ...[
            const AppGap(10),
            GlassWell(
              padding: const EdgeInsets.all(12),
              tint: AppPalette.danger,
              borderColor: AppPalette.danger.withValues(alpha: 0.25),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    LucideIcons.circleAlert,
                    size: 16,
                    color: AppPalette.danger,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '重析没有完成：$_reanalyzeError',
                      style: AppText.caption.copyWith(
                        color: AppPalette.ink,
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const AppGap(16),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: '取消',
                  expand: true,
                  enabled: !_reanalyzing,
                  onTap: () => _setState(() {
                    _showPromptEditor = false;
                    _reanalyzeError = null;
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  label: _reanalyzing ? '正在重析…' : '用此 Prompt 重析',
                  icon: LucideIcons.refreshCw,
                  loading: _reanalyzing,
                  onTap: () => _runAnalyze(override: true),
                ),
              ),
            ],
          ),
          if (_reanalyzing) ...[
            const AppGap(8),
            Center(
              child: LinkButton(
                label: '取消本次重析',
                icon: LucideIcons.x,
                color: AppPalette.danger,
                onTap: _cancelReanalyze,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
