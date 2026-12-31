part of '../settings_page.dart';

// 场景包、实时语音预听入口、数据与隐私、关于卡片。

extension _SettingsOtherCards on _SettingsPageState {
  Widget _buildPackCard() {
    final exporting = _busy == 'export';
    final importing = _busy == 'import';
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '场景包',
            subtitle: '把全部场景备份为 JSON，或导入他人分享的场景包',
            icon: LucideIcons.package,
          ),
          const AppGap(16),
          Text(
            '导出内容包含场景的基本信息、考核维度、Prompt 模板、引导题目与实时语音提示词，不包含复盘记录与密钥。导入时：同名预置场景会作为自定义副本导入，不会覆盖官方内容；自定义场景按 code 更新。',
            style: AppText.bodySoft.copyWith(fontSize: 13.5),
          ),
          const AppGap(16),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: exporting ? '导出中…' : '导出场景包',
                  icon: LucideIcons.download,
                  expand: true,
                  onTap: _busy == null ? _exportPack : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SecondaryButton(
                  label: importing ? '导入中…' : '导入场景包',
                  icon: LucideIcons.fileUp,
                  expand: true,
                  onTap: _busy == null ? _importPack : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRealtimeCard() {
    return SectionCard(
      onTap: () => context.push('/realtime'),
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppPalette.ink.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              LucideIcons.audioLines,
              size: 18,
              color: AppPalette.inkSoft,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('实时语音预训练', style: AppText.h3),
                    const SizedBox(width: 8),
                    const TagPill(label: '预留能力', dense: true),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '界面与接口骨架已就绪，当前版本尚未接入实时语音引擎，点击查看说明。',
                  style: AppText.caption.copyWith(height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            LucideIcons.chevronRight,
            size: 18,
            color: AppPalette.inkFaint,
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyCard() {
    final clearingAudio = _busy == 'audio';
    final clearingAll = _busy == 'all';
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(
            title: '数据与隐私',
            subtitle: '所有场景、复盘与预训练记录、音频默认只保存在本机',
            icon: LucideIcons.shieldCheck,
          ),
          const AppGap(16),
          Text(
            '“仅清理音频”会删除原始录音与上传文件，释放存储空间，文字报告、转写稿和历史记录保持可用，只是无法再回放原音频。',
            style: AppText.bodySoft.copyWith(fontSize: 13.5),
          ),
          const AppGap(12),
          SecondaryButton(
            label: clearingAudio ? '正在清理音频…' : '仅清理音频（保留文字报告）',
            icon: LucideIcons.eraser,
            expand: true,
            compact: true,
            onTap: _busy == null ? _clearAudio : null,
          ),
          const AppGap(10),
          SecondaryButton(
            label: clearingAll ? '正在清空全部数据…' : '清空全部数据',
            icon: LucideIcons.trash2,
            expand: true,
            compact: true,
            foreground: AppPalette.danger,
            iconColor: AppPalette.danger,
            onTap: _busy == null ? _clearAll : null,
          ),
          const AppGap(12),
          Text(
            '“清空全部数据”会删除自定义场景、全部记录、分析版本、音频与 AI 配置，并把 5 个官方预置场景恢复到初始状态。',
            style: AppText.caption.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardHeader(title: '关于', icon: LucideIcons.info),
          const AppGap(16),
          _aboutRow('应用名称', '沟通复盘'),
          const Divider(height: 22, color: AppPalette.line),
          _aboutRow('产品定位', '复盘 · 预训练'),
          const Divider(height: 22, color: AppPalette.line),
          _aboutRow('版本', 'v1.0.0'),
          const Divider(height: 22, color: AppPalette.line),
          _aboutRow('数据存储', '仅保存在本机，可一键清空'),
          const Divider(height: 22, color: AppPalette.line),
          _aboutRow('内置语音转写', 'Powered by VoxNexus'),
          const AppGap(12),
          const Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              TagPill(label: 'Apple 液态玻璃', icon: LucideIcons.sparkles),
              TagPill(label: 'Android / iOS', icon: LucideIcons.badgeCheck),
              TagPill(label: '本地优先存储', icon: LucideIcons.hardDrive),
              TagPill(label: '真实 AI 接口', icon: LucideIcons.sparkles),
              TagPill(label: '离线语音转写', icon: LucideIcons.mic),
            ],
          ),
          const AppGap(12),
          Text(
            '沟通复盘是一款“复盘 · 预训练”工具：回放真实发生过的沟通，或为重要沟通提前预演，按场景考核维度获得结构化反馈。实时语音预训练为预留能力，将在后续版本接入。',
            style: AppText.caption.copyWith(height: 1.55),
          ),
        ],
      ),
    );
  }

  Widget _aboutRow(String label, String value) {
    return Row(
      children: [
        Text(label, style: AppText.caption),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppText.body.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}
