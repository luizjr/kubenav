import 'package:flutter_test/flutter_test.dart';
import 'package:kubenav/utils/themes.dart';
import 'package:kubenav/widgets/resources/helpers/list_item_summary.dart';
import 'package:kubenav/widgets/resources/resources/resources.dart';
import 'package:material_ui/material_ui.dart';

const _core = 1000.0 * 1000 * 1000;

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: lightTheme,
      home: Scaffold(
        body: Center(child: SizedBox(width: 400, child: child)),
      ),
    ),
  );
}

ListItemUsage _cpuUsage({double? value, double? request, double? limit}) {
  return ListItemUsage(
    color: Colors.blue,
    usage: ListItemUsageModel(
      title: 'CPU',
      value: value,
      request: request,
      limit: limit,
      format: formatCpuUsage,
    ),
  );
}

double? _barWidthFactor(WidgetTester tester) {
  final finder = find.byType(FractionallySizedBox);
  return finder.evaluate().isEmpty
      ? null
      : tester.widget<FractionallySizedBox>(finder).widthFactor;
}

void main() {
  group('ListItemUsage', () {
    testWidgets('shows the usage in relation to the limit', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        _cpuUsage(value: 0.25 * _core, request: 0.1 * _core, limit: _core),
      );

      expect(find.text('CPU 250m'), findsOneWidget);
      expect(find.text('25%'), findsOneWidget);
      expect(_barWidthFactor(tester), 0.25);
    });

    testWidgets('does not show a percentage without a limit', (
      WidgetTester tester,
    ) async {
      await _pump(tester, _cpuUsage(value: 0.25 * _core));

      expect(find.text('CPU 250m'), findsOneWidget);
      expect(find.text('No limit'), findsOneWidget);
      expect(_barWidthFactor(tester), isNull);
    });

    testWidgets('shows a placeholder without metrics', (
      WidgetTester tester,
    ) async {
      await _pump(tester, _cpuUsage(limit: _core));

      expect(find.text('CPU -'), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);
      expect(_barWidthFactor(tester), isNull);
    });

    testWidgets('does not overflow when the usage is above the limit', (
      WidgetTester tester,
    ) async {
      await _pump(tester, _cpuUsage(value: 1.5 * _core, limit: _core));

      expect(find.text('150%'), findsOneWidget);
      expect(_barWidthFactor(tester), 1.0);
      expect(tester.takeException(), isNull);
    });
  });

  group('ListItemSummary', () {
    testWidgets('shows the status, restarts and age', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        ListItemSummary(
          name: 'payments',
          namespace: 'shop',
          status: ResourceStatus.danger,
          summary: const ListItemSummaryModel(
            statusText: 'CrashLoopBackOff',
            age: '12d',
            ready: '0/1',
            restarts: '14',
            usage: [],
          ),
          onMorePressed: () {},
        ),
      );

      for (final text in ['CrashLoopBackOff', '12d', '0/1', '14', 'shop']) {
        expect(find.text(text), findsOneWidget);
      }
      expect(
        tester.widget<Text>(find.text('14')).style?.color,
        lightTheme.extension<CustomColors>()!.warning,
      );
    });
  });

  test('formats the usage without unnecessary decimals', () {
    expect(formatCpuUsage(0), '0m');
    expect(formatCpuUsage(0.246 * _core), '246m');
    expect(formatCpuUsage(2.63 * _core), '2.63');
    expect(formatMemoryUsage(0), '0Mi');
    expect(formatMemoryUsage(134 * 1024), '134Mi');
    expect(formatMemoryUsage(1.5 * 1024 * 1024), '1.50Gi');
  });
}
