import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

/// 登录 / 注册页共用的品牌头部：应用标识 + 名称 + 一句话定位。
class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppPalette.brandDeep,
          ),
          child: const Icon(
            LucideIcons.messageCircleMore,
            size: 30,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          '沟通复盘',
          style: AppText.display.copyWith(fontSize: 24, letterSpacing: -0.3),
        ),
        const SizedBox(height: 6),
        const Text(
          '复盘每一次关键沟通 · 预训练下一场重要对话',
          style: AppText.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// 协议勾选行：点击整行即可勾选 / 取消。
class AgreementRow extends StatelessWidget {
  const AgreementRow({
    super.key,
    required this.agreed,
    required this.onChanged,
  });

  final bool agreed;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      checked: agreed,
      label: '我已阅读并同意用户协议与隐私政策',
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => onChanged(!agreed),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 20,
                height: 20,
                margin: const EdgeInsets.only(top: 1),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: agreed ? AppPalette.brandDeep : Colors.transparent,
                  border: Border.all(
                    color: agreed
                        ? AppPalette.brandDeep
                        : AppPalette.lineStrong,
                    width: 1.5,
                  ),
                ),
                child: agreed
                    ? const Icon(
                        LucideIcons.check,
                        size: 13,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: AppText.caption.copyWith(
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                    children: const [
                      TextSpan(text: '我已阅读并同意 '),
                      TextSpan(
                        text: '《用户协议》',
                        style: TextStyle(
                          color: AppPalette.brandDeep,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextSpan(text: ' 与 '),
                      TextSpan(
                        text: '《隐私政策》',
                        style: TextStyle(
                          color: AppPalette.brandDeep,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 密码输入框右侧的显隐切换按钮。
class PasswordVisibilityButton extends StatelessWidget {
  const PasswordVisibilityButton({
    super.key,
    required this.obscure,
    required this.onToggle,
  });

  final bool obscure;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: obscure ? '显示密码' : '隐藏密码',
      onPressed: onToggle,
      icon: Icon(
        obscure ? LucideIcons.eye : LucideIcons.eyeOff,
        size: 18,
        color: AppPalette.inkFaint,
      ),
    );
  }
}
