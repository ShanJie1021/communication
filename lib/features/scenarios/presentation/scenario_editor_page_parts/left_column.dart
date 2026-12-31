part of '../scenario_editor_page.dart';

// 左栏：预置提示、基本信息、考核维度、引导题目与实时语音提示词。

extension _ScenarioEditorLeftColumn on _ScenarioEditorPageState {
  Widget _buildLeftColumn(bool hasRow) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_original != null && _original!.isPreset == 1) ...[
          SectionCard(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Row(
              children: [
                const Icon(
                  LucideIcons.lock,
                  size: 16,
                  color: AppPalette.inkSoft,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '预置场景：可自由编辑，随时可恢复官方默认。',
                    style: AppText.caption.copyWith(color: AppPalette.inkSoft),
                  ),
                ),
                LinkButton(
                  label: '恢复默认',
                  icon: LucideIcons.rotateCcw,
                  onTap: _restoreDefault,
                ),
              ],
            ),
          ),
          const AppGap(16),
        ],
        _buildBasicCard(),
        const AppGap(16),
        _buildRubricCard(),
        const AppGap(16),
        _buildSamplesCard(),
        const AppGap(16),
        _buildRealtimeCard(),
      ],
    );
  }

  Widget _buildBasicCard() {
    final accent = scenarioColor(_accentColor);
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '基本信息',
            icon: LucideIcons.panelTop,
            subtitle: '名称、描述与视觉标识',
          ),
          const AppGap(16),
          const FieldLabel(label: '场景名称', hint: '不超过 24 字'),
          AppTextField(
            controller: _name,
            hint: '例如：产品需求评审汇报',
            maxLength: 24,
            textInputAction: TextInputAction.next,
            onChanged: (_) => _setState(() {}),
          ),
          const AppGap(6),
          const FieldLabel(label: '场景描述', hint: '选填，一句话说明适用情境'),
          AppTextField(
            controller: _desc,
            hint: '例如：在跨部门评审会上清晰陈述方案、依据与风险',
            maxLines: 2,
            maxLength: 80,
          ),
          const AppGap(16),
          const FieldLabel(label: '图标'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < kScenarioIconKeys.length; i++)
                Tooltip(
                  message: kScenarioIconLabels[i],
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () =>
                        _setState(() => _iconKey = kScenarioIconKeys[i]),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _iconKey == kScenarioIconKeys[i]
                            ? accent
                            : AppPalette.surfaceWarm,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _iconKey == kScenarioIconKeys[i]
                              ? accent
                              : AppPalette.line,
                          width: 1.2,
                        ),
                      ),
                      child: Icon(
                        scenarioIcon(kScenarioIconKeys[i]),
                        size: 20,
                        color: _iconKey == kScenarioIconKeys[i]
                            ? Colors.white
                            : AppPalette.inkSoft,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const AppGap(16),
          const FieldLabel(label: '主题色'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final hex in kScenarioAccentColors)
                InkWell(
                  borderRadius: BorderRadius.circular(99),
                  onTap: () => _setState(() => _accentColor = hex),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: scenarioColor(hex),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _accentColor == hex
                            ? AppPalette.ink
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: _accentColor == hex
                        ? const Icon(
                            LucideIcons.check,
                            size: 16,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRubricCard() {
    final weights = [
      for (final r in _rubric)
        (int.tryParse(r.weight.text.trim()) ?? 1).clamp(1, 100),
    ];
    final percents = _rubric.isEmpty
        ? const <int>[]
        : RubricCodec.normalizedPercents([
            for (var i = 0; i < _rubric.length; i++)
              RubricDimension(name: _rubric[i].name.text, weight: weights[i]),
          ]);

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: '考核维度',
            icon: LucideIcons.target,
            subtitle: '1–8 个维度；权重为 1–100 的相对值，右侧自动换算占比',
            trailing: _rubric.length < 8
                ? LinkButton(
                    label: '添加',
                    icon: LucideIcons.plus,
                    onTap: () => _setState(() {
                      _rubric.add(
                        _RubricDraft(name: '', weight: '20', hint: ''),
                      );
                    }),
                  )
                : const TagPill(label: '已达上限 8 个', dense: true),
          ),
          const AppGap(16),
          if (_rubric.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppPalette.surfaceWarm,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                '还没有考核维度，至少添加 1 个维度后才能保存。',
                style: AppText.caption,
              ),
            ),
          for (var i = 0; i < _rubric.length; i++) ...[
            if (i > 0) const AppGap(10),
            _RubricEditor(
              key: ObjectKey(_rubric[i]),
              index: i,
              draft: _rubric[i],
              accent: scenarioColor(_accentColor),
              percent: i < percents.length ? percents[i] : 0,
              canRemove: _rubric.length > 1 || _rubric.length == 1,
              onChanged: () => _setState(() {}),
              onRemove: () => _setState(() {
                final removed = _rubric.removeAt(i);
                removed.dispose();
              }),
            ),
          ],
          const AppGap(10),
          Text(
            '提示：最终占比 = 当前维度权重 ÷ 全部权重之和。修改权重后，占比会实时更新。',
            style: AppText.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildSamplesCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: '引导题目',
            icon: LucideIcons.listChecks,
            subtitle: '选填，复盘或预训练时可从这些题目中选一个，也可自由表达；单条不超过 120 字',
            trailing: _samples.length < 8
                ? LinkButton(
                    label: '添加',
                    icon: LucideIcons.plus,
                    onTap: () =>
                        _setState(() => _samples.add(TextEditingController())),
                  )
                : const TagPill(label: '已达上限', dense: true),
          ),
          const AppGap(16),
          if (_samples.isEmpty)
            const GlassWell(
              padding: EdgeInsets.all(14),
              child: Text(
                '暂无引导题目。复盘或预训练时将以“自由表达”作为本次题目。',
                style: AppText.caption,
              ),
            ),
          for (var i = 0; i < _samples.length; i++) ...[
            if (i > 0) const AppGap(8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppPalette.ink.withValues(alpha: 0.06),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.inkSoft,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppTextField(
                    key: ObjectKey(_samples[i]),
                    controller: _samples[i],
                    hint: '例如：请用 1 分钟说明你的方案',
                    inputFormatters: [LengthLimitingTextInputFormatter(120)],
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: '删除题目',
                  onPressed: () => _setState(() {
                    final removed = _samples.removeAt(i);
                    removed.dispose();
                  }),
                  icon: const Icon(
                    LucideIcons.trash2,
                    size: 17,
                    color: AppPalette.inkFaint,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRealtimeCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '实时语音预训练提示词',
            icon: LucideIcons.audioLines,
            subtitle: '预留能力：作为实时预训练引擎的系统提示词，当前版本暂未接入',
          ),
          const AppGap(12),
          AppTextField(
            controller: _realtime,
            hint: '选填。例如：你扮演面试官，围绕候选人的回答连续追问……',
            maxLines: 3,
            maxLength: 500,
          ),
        ],
      ),
    );
  }
}
