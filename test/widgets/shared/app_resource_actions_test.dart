import 'package:flutter_test/flutter_test.dart';
import 'package:kubenav/utils/themes.dart';
import 'package:kubenav/widgets/shared/app_resource_actions.dart';
import 'package:material_ui/material_ui.dart';

const _phone = Size(400, 860);
const _tablet = Size(1280, 800);

Future<List<String>> _pump(WidgetTester tester, Size size, int count) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);

  final tapped = <String>[];

  await tester.pumpWidget(
    MaterialApp(
      theme: lightTheme,
      home: Scaffold(
        body: AppResourceActions(
          mode: AppResourceActionsMode.header,
          actions: [
            AppResourceActionsModel(
              title: 'Delete',
              icon: Icons.delete,
              isSecondary: true,
              onTap: () => tapped.add('Delete'),
            ),
            for (var i = 1; i < count; i++)
              AppResourceActionsModel(
                title: 'Action $i',
                icon: Icons.edit,
                onTap: () => tapped.add('Action $i'),
              ),
          ],
        ),
      ),
    ),
  );

  return tapped;
}

void main() {
  testWidgets('shows all actions on phones', (WidgetTester tester) async {
    await _pump(tester, _phone, 7);

    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('More'), findsNothing);
  });

  testWidgets('shows all actions on tablets, when there are only a few', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _tablet, 6);

    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('More'), findsNothing);
  });

  testWidgets('moves secondary actions to a menu on tablets', (
    WidgetTester tester,
  ) async {
    final tapped = await _pump(tester, _tablet, 7);

    expect(find.text('Action 6'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(tapped, ['Delete']);
    expect(find.text('Delete'), findsNothing);
  });
}
