import 'package:communication/core/ui/page_header.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await LiquidGlassWidgets.initialize();
  });

  testWidgets('大标题页：静止时只展示页面大标题，上滑后导航栏标题渐显', (tester) async {
    await tester.pumpWidget(
      LiquidGlassWidgets.wrap(
        theme: const GlassThemeData.ios26(),
        child: MaterialApp(
          home: Material(
            type: MaterialType.transparency,
            child: LargeTitleScaffold(
              title: '复盘记录',
              subtitle: '回看每一次复盘与预训练的结果',
              children: [
                for (var i = 0; i < 12; i++) ...[
                  const SizedBox(height: 120),
                  Text('条目 $i'),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.text('复盘记录'), findsNWidgets(2));
    expect(find.text('回看每一次复盘与预训练的结果'), findsOneWidget);

    double barTitleOpacity() {
      final fade = tester.widget<AnimatedOpacity>(
        find.ancestor(
          of: find.descendant(
            of: find.byType(GlassAppBar),
            matching: find.text('复盘记录'),
          ),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      return fade.opacity;
    }

    // 静止在大标题位置时导航栏标题透明，不重复显示。
    expect(barTitleOpacity(), 0);

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -300),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(barTitleOpacity(), 1);
  });
}
