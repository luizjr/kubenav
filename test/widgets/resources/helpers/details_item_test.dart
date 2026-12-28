import 'package:flutter_test/flutter_test.dart';
import 'package:kubenav/utils/themes.dart';
import 'package:kubenav/widgets/resources/helpers/details_item.dart';
import 'package:kubenav/widgets/resources/helpers/details_item_tags.dart';
import 'package:material_ui/material_ui.dart';

const _phone = Size(400, 860);
const _tablet = Size(1280, 800);

Future<void> _pump(WidgetTester tester, Size size, Widget child) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: lightTheme,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  group('DetailsItem', () {
    testWidgets('renders a card on phones', (WidgetTester tester) async {
      await _pump(
        tester,
        _phone,
        const DetailsItem(
          title: 'Metadata',
          details: [
            DetailsItemModel(name: 'Name', values: 'nginx'),
            DetailsItemModel(name: 'Labels', values: ['app: nginx']),
          ],
        ),
      );

      expect(find.text('Metadata'), findsOneWidget);
      expect(find.text('Name:'), findsOneWidget);
      expect(find.byType(ActionChip), findsOneWidget);
      expect(find.byType(DetailsItemTag), findsNothing);
    });

    testWidgets('renders rows on tablets', (WidgetTester tester) async {
      await _pump(
        tester,
        _tablet,
        const DetailsItem(
          title: null,
          details: [
            DetailsItemModel(name: 'Name', values: 'nginx'),
            DetailsItemModel(name: 'Labels', values: ['app: nginx']),
            DetailsItemModel(name: 'Usage', values: Text('custom widget')),
            DetailsItemModel(name: 'Annotations', values: null),
          ],
        ),
      );

      expect(find.text('Name'), findsOneWidget);
      expect(find.text('nginx'), findsOneWidget);
      expect(find.byType(DetailsItemTag), findsOneWidget);
      expect(find.text('custom widget'), findsOneWidget);
      expect(find.text('Annotations'), findsNothing);
    });

    testWidgets('renders values with an action as links on tablets', (
      WidgetTester tester,
    ) async {
      final tapped = <int>[];

      await _pump(
        tester,
        _tablet,
        DetailsItem(
          title: 'Configuration',
          details: [
            DetailsItemModel(name: 'Node', values: 'worker', onTap: tapped.add),
            DetailsItemModel(
              name: 'Ports',
              values: const ['http', 'metrics'],
              onTap: tapped.add,
            ),
          ],
        ),
      );

      await tester.tap(find.text('worker'));
      await tester.tap(find.text('metrics'));

      expect(find.byType(DetailsItemLink), findsNWidgets(3));
      expect(tapped, [-1, 1]);
    });
  });

  group('DetailsItemTags', () {
    testWidgets('hides tags until the list is expanded', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        _tablet,
        DetailsItemTags(
          tags: List.generate(5, (index) => DetailsItemTag(text: 'tag-$index')),
        ),
      );

      expect(find.byType(DetailsItemTag), findsNWidgets(3));

      await tester.tap(find.text('+2'));
      await tester.pump();
      expect(find.byType(DetailsItemTag), findsNWidgets(5));

      await tester.tap(find.text('Show less'));
      await tester.pump();
      expect(find.byType(DetailsItemTag), findsNWidgets(3));
    });
  });

  group('DetailsItemHiddenTag', () {
    testWidgets('only shows the value after a tap', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        _tablet,
        const DetailsItemHiddenTag(name: 'PASSWORD', value: 'secret'),
      );

      expect(find.textContaining('PASSWORD'), findsOneWidget);
      expect(find.textContaining('secret'), findsNothing);

      await tester.tap(find.byType(DetailsItemHiddenTag));
      await tester.pump();
      expect(find.text('PASSWORD = secret'), findsOneWidget);

      await tester.tap(find.byType(DetailsItemHiddenTag));
      await tester.pump();
      expect(find.textContaining('secret'), findsNothing);
    });
  });
}
