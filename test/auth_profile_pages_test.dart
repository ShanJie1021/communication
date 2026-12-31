import 'package:communication/features/auth/presentation/login_page.dart';
import 'package:communication/features/auth/presentation/register_page.dart';
import 'package:communication/features/profile/presentation/profile_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpPage(WidgetTester tester, Widget page) async {
  await tester.pumpWidget(
    LiquidGlassWidgets.wrap(
      theme: const GlassThemeData.ios26(),
      child: MaterialApp(
        home: Material(type: MaterialType.transparency, child: page),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await LiquidGlassWidgets.initialize();
  });

  testWidgets('登录页展示账号、密码与注册入口', (tester) async {
    await _pumpPage(tester, const LoginPage());
    expect(tester.takeException(), isNull);
    expect(find.text('登录'), findsWidgets);
    expect(find.text('账号'), findsOneWidget);
    expect(find.text('密码'), findsOneWidget);
    expect(find.text('忘记密码？'), findsOneWidget);
    expect(find.text('还没有账号？'), findsOneWidget);
    expect(find.text('立即注册'), findsOneWidget);
  });

  testWidgets('注册页展示手机号、验证码与登录入口', (tester) async {
    await _pumpPage(tester, const RegisterPage());
    expect(tester.takeException(), isNull);
    expect(find.text('注册'), findsWidgets);
    expect(find.text('手机号'), findsOneWidget);
    expect(find.text('验证码'), findsOneWidget);
    expect(find.text('获取验证码'), findsOneWidget);
    expect(find.textContaining('设置密码'), findsOneWidget);
    expect(find.text('已有账号？'), findsOneWidget);
    expect(find.text('去登录'), findsOneWidget);
  });

  testWidgets('我的页展示未登录占位、登录注册入口与常用功能', (tester) async {
    await _pumpPage(tester, const ProfilePage());
    expect(tester.takeException(), isNull);
    expect(find.text('我的'), findsWidgets);
    expect(find.text('未登录'), findsOneWidget);
    expect(find.text('游客模式'), findsOneWidget);
    expect(find.text('登录'), findsOneWidget);
    expect(find.text('注册'), findsOneWidget);
    expect(find.text('常用功能'), findsOneWidget);
    expect(find.text('复盘记录'), findsOneWidget);
    expect(find.text('设置'), findsOneWidget);
    expect(find.text('帮助与反馈'), findsOneWidget);
    expect(find.text('关于沟通复盘'), findsOneWidget);
  });
}
