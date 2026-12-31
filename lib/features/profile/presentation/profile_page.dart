import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/home_shell.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_tab_bar.dart';
import '../../../core/ui/buttons.dart';
import '../../../core/ui/feedback.dart';
import '../../../core/ui/page.dart';
import '../../../core/ui/page_header.dart';
import '../../../core/ui/pills.dart';
import '../../../core/ui/section_card.dart';

/// 「我的」页：未登录个人信息占位 + 登录 / 注册入口 + 常用功能列表。
///
/// 当前仅页面展示，不包含账号体系与真实用户数据：头像、昵称、登录状态均为固定占位。
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final switchTab =
        TabSwitchScope.maybeOf(context)?.onSelect ??
        (int index) {
          if (index == 1) {
            context.go('/history');
          } else {
            context.go('/scenarios');
          }
        };

    return LargeTitleScaffold(
      title: '我的',
      subtitle: '账号、偏好与本地数据',
      bottomBar: buildAppTabBar(context, 2, switchTab),
      children: [
        _buildProfileHeader(context),
        const AppGap(22),
        const Padding(
          padding: EdgeInsets.only(left: 6, bottom: 8),
          child: Text('常用功能', style: AppText.overline),
        ),
        _buildFeatureCard(context, switchTab),
        const AppGap(24),
        const Center(child: Text('沟通复盘 · v1.0.0', style: AppText.caption)),
        const AppGap(6),
        const Center(
          child: Text(
            '所有数据默认只保存在本机，无需注册账号即可使用核心功能。',
            style: AppText.caption,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppPalette.brand.withValues(alpha: 0.10),
                  border: Border.all(
                    color: AppPalette.brand.withValues(alpha: 0.18),
                  ),
                ),
                child: const Icon(
                  LucideIcons.user,
                  size: 30,
                  color: AppPalette.brandDeep,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Text('未登录', style: AppText.h2),
                        SizedBox(width: 8),
                        TagPill(label: '游客模式', dense: true),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '登录后可同步你的复盘与预训练记录',
                      style: AppText.bodySoft.copyWith(fontSize: 13.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const AppGap(18),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: '登录',
                  icon: LucideIcons.logIn,
                  compact: true,
                  onTap: () => context.push('/login'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SecondaryButton(
                  label: '注册',
                  icon: LucideIcons.userPlus,
                  compact: true,
                  expand: true,
                  onTap: () => context.push('/register'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(BuildContext context, ValueChanged<int> switchTab) {
    return SectionCard(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: Column(
        children: [
          _ProfileTile(
            icon: LucideIcons.history,
            title: '复盘记录',
            subtitle: '查看历史复盘与预训练报告',
            onTap: () => switchTab(1),
          ),
          const Divider(height: 1, color: AppPalette.line),
          _ProfileTile(
            icon: LucideIcons.settings,
            title: '设置',
            subtitle: 'AI 分析通道、场景包、数据与隐私',
            onTap: () => context.push('/settings'),
          ),
          const Divider(height: 1, color: AppPalette.line),
          _ProfileTile(
            icon: LucideIcons.circleHelp,
            title: '帮助与反馈',
            subtitle: '常见问题与使用帮助',
            onTap: () => showMessageDialog(
              context,
              title: '帮助与反馈',
              message: '帮助中心与意见反馈正在准备中，敬请期待。',
            ),
          ),
          const Divider(height: 1, color: AppPalette.line),
          _ProfileTile(
            icon: LucideIcons.info,
            title: '关于沟通复盘',
            subtitle: '应用介绍与版本信息',
            onTap: () => showMessageDialog(
              context,
              title: '关于沟通复盘',
              message: '沟通复盘是一款「复盘 · 预训练」工具：回放真实发生过的沟通，或为重要沟通提前预演。\n\n所有数据默认只保存在本机，无需注册账号。',
            ),
          ),
        ],
      ),
    );
  }
}

/// 「我的」页功能列表行：图标 + 标题 + 副标题 + 右箭头。
class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppPalette.ink.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 19, color: AppPalette.inkSoft),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.body.copyWith(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppText.caption.copyWith(fontSize: 12.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              LucideIcons.chevronRight,
              size: 18,
              color: AppPalette.inkFaint,
            ),
          ],
        ),
      ),
    );
  }
}
