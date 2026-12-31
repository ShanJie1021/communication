import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_back_button.dart';
import '../../../core/ui/app_background.dart';
import '../../../core/ui/buttons.dart';
import '../../../core/ui/feedback.dart';
import '../../../core/ui/inputs.dart';
import '../../../core/ui/page.dart';
import '../../../core/ui/section_card.dart';
import 'auth_widgets.dart';

/// 登录页：账号 + 密码 + 协议勾选。
///
/// 当前仅页面展示，不包含账号体系、网络请求或真实数据；点击登录只做本地提示。
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _account = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _obscure = true;
  bool _agreed = false;

  @override
  void dispose() {
    _account.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final account = _account.text.trim();
    if (account.isEmpty) {
      showAppToast(context, '请输入手机号或邮箱', warning: true);
      return;
    }
    if (_password.text.isEmpty) {
      showAppToast(context, '请输入密码', warning: true);
      return;
    }
    if (!_agreed) {
      showAppToast(context, '请先阅读并同意《用户协议》与《隐私政策》', warning: true);
      return;
    }
    showAppToast(context, '登录功能尚未接入，当前仅展示页面', info: true);
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      background: const AppBackground(),
      appBar: GlassAppBar(
        surfaceStyle: GlassAppBarSurfaceStyle.fullBlur,
        leading: const AppBackButton(fallback: '/profile'),
        title: const Text('登录', style: AppText.navTitle),
      ),
      body: PageScroll(
        maxWidth: 440,
        bottomPadding: 48,
        top: 12,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppGap(8),
            const AuthBrandHeader(),
            const AppGap(24),
            SectionCard(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const FieldLabel(label: '账号'),
                  AppTextField(
                    controller: _account,
                    hint: '手机号或邮箱',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: LucideIcons.user,
                    textInputAction: TextInputAction.next,
                  ),
                  const AppGap(16),
                  const FieldLabel(label: '密码'),
                  AppTextField(
                    controller: _password,
                    hint: '请输入密码',
                    obscureText: _obscure,
                    prefixIcon: LucideIcons.lock,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    suffix: PasswordVisibilityButton(
                      obscure: _obscure,
                      onToggle: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  const AppGap(2),
                  Align(
                    alignment: Alignment.centerRight,
                    child: LinkButton(
                      label: '忘记密码？',
                      fontSize: 13,
                      onTap: () => showMessageDialog(
                        context,
                        title: '忘记密码',
                        message: '找回密码功能尚未接入，敬请期待。',
                      ),
                    ),
                  ),
                  const AppGap(6),
                  AgreementRow(
                    agreed: _agreed,
                    onChanged: (v) => setState(() => _agreed = v),
                  ),
                  const AppGap(16),
                  PrimaryButton(
                    label: '登录',
                    icon: LucideIcons.logIn,
                    onTap: _submit,
                  ),
                ],
              ),
            ),
            const AppGap(18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('还没有账号？', style: AppText.caption),
                LinkButton(
                  label: '立即注册',
                  fontSize: 13.5,
                  onTap: () => context.pushReplacement('/register'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
