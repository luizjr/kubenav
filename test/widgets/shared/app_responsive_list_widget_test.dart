import 'package:flutter_test/flutter_test.dart';
import 'package:kubenav/widgets/shared/app_responsive_list_widget.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpList(WidgetTester tester, Size size, int itemCount) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: AppResponsiveListWidget(
            itemCount: itemCount,
            itemBuilder: (context, index) => Text('Item $index'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('AppResponsiveListWidget', () {
    testWidgets('renders one column on phones in landscape mode', (
      WidgetTester tester,
    ) async {
      await _pumpList(tester, const Size(900, 400), 3);

      final first = tester.getTopLeft(find.text('Item 0'));
      final second = tester.getTopLeft(find.text('Item 1'));
      expect(second.dx, first.dx);
      expect(second.dy, greaterThan(first.dy));
    });

    testWidgets('renders all items in two columns on tablets', (
      WidgetTester tester,
    ) async {
      await _pumpList(tester, const Size(1280, 800), 3);

      final first = tester.getTopLeft(find.text('Item 0'));
      final second = tester.getTopLeft(find.text('Item 1'));
      final third = tester.getTopLeft(find.text('Item 2'));
      expect(second.dx, greaterThan(first.dx));
      expect(second.dy, first.dy);
      expect(third.dx, first.dx);
      expect(third.dy, greaterThan(first.dy));
    });

    testWidgets('renders one column on tablets with less space', (
      WidgetTester tester,
    ) async {
      await _pumpList(tester, const Size(640, 1000), 2);

      expect(
        tester.getTopLeft(find.text('Item 1')).dx,
        tester.getTopLeft(find.text('Item 0')).dx,
      );
    });

    testWidgets('renders an empty list', (WidgetTester tester) async {
      await _pumpList(tester, const Size(1280, 800), 0);

      expect(tester.takeException(), isNull);
      expect(find.textContaining('Item'), findsNothing);
    });
  });
}
