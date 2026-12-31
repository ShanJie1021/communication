part of '../scenario_editor_page.dart';

// 右栏：分析 Prompt 编辑、占位符提示、修订历史与保存按钮。

extension _ScenarioEditorRightColumn on _ScenarioEditorPageState {
  Widget _buildRightColumn(
    AsyncValue<List<PromptRevisionRow>>? revisionsAsync,
  ) {
    final unknown = PromptComposer.unknownPlaceholders(_prompt.text);
    final knownCount = PromptComposer.countKnownPlaceholders(_prompt.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CardHeader(
                title: '分析 Prompt',
                icon: LucideIcons.wandSparkles,
                subtitle: '可编辑层：角色、考核标准与诊断重点',
              ),
              const AppGap(16),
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
                        onTap: () => _insertVariable(v),
                      ),
                    ),
                ],
              ),
              const AppGap(16),
              AppTextField(
                controller: _prompt,
                hint: '在这里编写场景专属的分析 Prompt……',
                maxLines: 14,
                minLines: 12,
                onChanged: (_) => _setState(() {}),
              ),
              const AppGap(8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '已使用 $knownCount / ${kPromptVariables.length} 种占位符 · ${_prompt.text.characters.length} 字',
                      style: AppText.caption,
                    ),
                  ),
                  if (unknown.isNotEmpty)
                    TagPill(
                      label: '${unknown.length} 个未知占位符',
                      icon: LucideIcons.circleAlert,
                      color: AppPalette.danger,
                      dense: true,
                    ),
                ],
              ),
              if (unknown.isNotEmpty) ...[
                const AppGap(10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppPalette.danger.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppPalette.danger.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        LucideIcons.triangleAlert,
                        size: 16,
                        color: AppPalette.danger,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '不支持的占位符：${unknown.map((e) => '{{$e}}').join('、')}。它们不会被替换，保存前请修正或删除。',
                          style: AppText.caption.copyWith(
                            color: AppPalette.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const AppGap(10),
              Text(
                '系统会在可编辑层之后自动追加只读的“输出契约锁定层”，无需手动编写 JSON 格式要求。',
                style: AppText.caption,
              ),
            ],
          ),
        ),
        const AppGap(16),
        SectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: () => _setState(() => _showPreview = !_showPreview),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppPalette.ink.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          LucideIcons.fileText,
                          size: 18,
                          color: AppPalette.inkSoft,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('最终 Prompt 预览', style: AppText.h2),
                            SizedBox(height: 2),
                            Text(
                              '渲染占位符后的可编辑层 + 客户端锁定层（只读）',
                              style: AppText.caption,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        _showPreview
                            ? LucideIcons.chevronUp
                            : LucideIcons.chevronDown,
                        size: 20,
                        color: AppPalette.inkFaint,
                      ),
                    ],
                  ),
                ),
              ),
              if (_showPreview) ...[
                const Divider(height: 1, color: AppPalette.line),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: GlassWell(
                    padding: const EdgeInsets.all(14),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 380),
                      child: SingleChildScrollView(
                        child: SelectableText(
                          _previewText(),
                          style: AppText.bodySoft.copyWith(
                            fontSize: 12.5,
                            height: 1.65,
                            color: AppPalette.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (revisionsAsync != null) ...[
          const AppGap(16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CardHeader(
                  title: '修订历史',
                  icon: LucideIcons.history,
                  subtitle: '最多保留最近 20 条 Prompt / 考核维度修订，可随时回滚',
                ),
                const AppGap(12),
                revisionsAsync.when(
                  loading: () => const LoadingView(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    message: '加载修订记录…',
                  ),
                  error: (e, _) => Text('修订记录加载失败：$e', style: AppText.caption),
                  data: (revisions) {
                    if (revisions.isEmpty) {
                      return const Text('暂无修订记录。', style: AppText.caption);
                    }
                    final currentVersion = _original?.promptVersion ?? -1;
                    return Column(
                      children: [
                        for (var i = 0; i < revisions.length; i++) ...[
                          if (i > 0)
                            const Divider(height: 1, color: AppPalette.line),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TagPill(
                                  label: 'v${revisions[i].version}',
                                  dense: true,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        revisions[i].changeNote.trim().isEmpty
                                            ? '更新 Prompt / 考核维度'
                                            : revisions[i].changeNote.trim(),
                                        style: AppText.body.copyWith(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          height: 1.4,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${formatDateTime(revisions[i].createdAt)} · ${RubricCodec.decode(revisions[i].rubricJson).length} 个维度 · ${revisions[i].promptTemplate.length} 字',
                                        style: AppText.caption,
                                      ),
                                    ],
                                  ),
                                ),
                                if (revisions[i].version == currentVersion)
                                  const Padding(
                                    padding: EdgeInsets.only(left: 6, top: 4),
                                    child: TagPill(label: '当前', dense: true),
                                  )
                                else
                                  LinkButton(
                                    label: '回滚',
                                    icon: LucideIcons.undo2,
                                    fontSize: 12.5,
                                    onTap: () => _rollback(revisions[i]),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
        const AppGap(20),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: '取消',
                expand: true,
                enabled: !_saving,
                onTap: () => context.pop(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: PrimaryButton(
                label: _isEditing ? '保存修改' : '创建场景',
                icon: LucideIcons.save,
                loading: _saving,
                onTap: _save,
              ),
            ),
          ],
        ),
        const AppGap(8),
        const Text(
          '保存后即可用该场景开始复盘或预训练。',
          style: AppText.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
