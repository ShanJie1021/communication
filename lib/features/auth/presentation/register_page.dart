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

/// 注册页：手机号 + 验证码 + 设置密码 + 协议勾选。
///
/// 当前仅页面展示，不包含账号体系、短信服务或真实数据；提交只做本地提示。
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _code = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _obscure = true;
  bool _agreed = false;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  void _sendCode() {
    FocusScope.of(context).unfocus();
    if (_phone.text.trim().isEmpty) {
      showAppToast(context, '请先输入手机号', warning: true);
      return;
    }
    showAppToast(context, '验证码发送功能尚未接入，当前仅展示页面', info: true);
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_phone.text.trim().isEmpty) {
      showAppToast(context, '请输入手机号', warning: true);
      return;
    }
    if (_code.text.trim().isEmpty) {
      showAppToast(context, '请输入验证码', warning: true);
      return;
    }
    final password = _password.text;
    if (password.isEmpty) {
      showAppToast(context, '请设置登录密码', warning: true);
      return;
    }
    if (password.length < 6 || password.length > 20) {
      showAppToast(context, '密码长度需为 6–20 位', warning: true);
      return;
    }
    if (!_agreed) {
      showAppToast(context, '请先阅读并同意《用户协议》与《隐私政策》', warning: true);
      return;
    }
    showAppToast(context, '注册功能尚未接入，当前仅展示页面', info: true);
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      background: const AppBackground(),
      appBar: GlassAppBar(
        surfaceStyle: GlassAppBarSurfaceStyle.fullBlur,
        leading: const AppBackButton(fallback: '/profile'),
        title: const Text('注册', style: AppText.navTitle),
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
                  const FieldLabel(label: '手机号'),
                  AppTextField(
                    controller: _phone,
                    hint: '请输入手机号',
                    keyboardType: TextInputType.phone,
                    prefixIcon: LucideIcons.smartphone,
                    textInputAction: TextInputAction.next,
                  ),
                  const AppGap(16),
                  const FieldLabel(label: '验证码'),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _code,
                          hint: '请输入验证码',
                          keyboardType: TextInputType.number,
                          prefixIcon: LucideIcons.shieldCheck,
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                      const SizedBox(width: 10),
                      SecondaryButton(
                        label: '获取验证码',
                        compact: true,
                        onTap: _sendCode,
                      ),
                    ],
                  ),
                  const AppGap(16),
                  const FieldLabel(label: '设置密码', hint: '6–20 位'),
                  AppTextField(
                    controller: _password,
                    hint: '请输入登录密码',
                    obscureText: _obscure,
                    prefixIcon: LucideIcons.lock,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    suffix: PasswordVisibilityButton(
                      obscure: _obscure,
                      onToggle: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  const AppGap(10),
                  AgreementRow(
                    agreed: _agreed,
                    onChanged: (v) => setState(() => _agreed = v),
                  ),
                  const AppGap(16),
                  PrimaryButton(
                    label: '注册',
                    icon: LucideIcons.userPlus,
                    onTap: _submit,
                  ),
                ],
              ),
            ),
            const AppGap(18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('已有账号？', style: AppText.caption),
                LinkButton(
                  label: '去登录',
                  fontSize: 13.5,
                  onTap: () => context.pushReplacement('/login'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
