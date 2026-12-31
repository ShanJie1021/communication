import 'package:communication/core/theme/app_theme.dart';
import 'package:communication/core/ui/segmented_tabs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('SegmentedTabs 展示全部选项，点击后回调新索引', (tester) async {
    var index = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SegmentedTabs(
              items: const [
                SegmentItem(label: 'Mock 演示'),
                SegmentItem(label: '多模态直连'),
                SegmentItem(label: '两段式'),
              ],
              selectedIndex: index,
              onChanged: (i) => setState(() => index = i),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Mock 演示'), findsOneWidget);
    expect(find.text('多模态直连'), findsOneWidget);
    expect(find.text('两段式'), findsOneWidget);

    await tester.tap(find.text('两段式'));
    await tester.pumpAndSettle();
    expect(index, 2);

    await tester.tap(find.text('多模态直连'));
    await tester.pumpAndSettle();
    expect(index, 1);
  });
}
