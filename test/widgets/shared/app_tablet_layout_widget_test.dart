import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kubenav/main.dart';
import 'package:kubenav/models/cluster.dart';
import 'package:kubenav/models/cluster_provider.dart';
import 'package:kubenav/repositories/clusters_repository.dart';
import 'package:kubenav/utils/navigate.dart';
import 'package:kubenav/widgets/resources/resources_list.dart';
import 'package:kubenav/widgets/settings/settings.dart';
import 'package:kubenav/widgets/shared/app_clusters_widget.dart';
import 'package:kubenav/widgets/shared/app_sidebar_widget.dart';
import 'package:kubenav/widgets/shared/app_tablet_layout_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

const _tablet = Size(1280, 800);
const _smallTablet = Size(640, 1000);
const _phone = Size(400, 860);
const _phoneLandscape = Size(860, 400);

/// [_settle] waits until the requests are finished. We can not use
/// `pumpAndSettle`, because of the loading indicators.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void _setSize(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
}

Future<void> _pumpApp(WidgetTester tester, Size size) async {
  _setSize(tester, size);
  addTearDown(tester.view.reset);

  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('kubenav.io'),
    (call) async => '{"metadata": {}, "items": []}',
  );
  messenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/quick_actions'),
    (call) async => null,
  );

  await tester.pumpWidget(const App());
  await _settle(tester);

  final clustersRepository = Provider.of<ClustersRepository>(
    navigatorKey.currentContext!,
    listen: false,
  );
  await tester.runAsync(() async {
    await clustersRepository.addCluster(
      Cluster(
        id: 'test',
        name: 'test-cluster',
        clusterProviderType: ClusterProviderType.manual,
        clusterProviderId: '',
        clusterServer: 'https://example.com',
      ),
    );
    await clustersRepository.setActiveCluster('test');
  });
  await _settle(tester);
}

Finder _sidebarItem(String title) => find.widgetWithText(AppSidebarItem, title);

bool _isSelected(WidgetTester tester, String title) =>
    tester.widget<AppSidebarItem>(_sidebarItem(title)).isSelected;

void main() {
  group('AppTabletLayoutWidget', () {
    for (final (name, size) in [
      ('portrait', _phone),
      ('landscape', _phoneLandscape),
    ]) {
      testWidgets('shows the bottom navigation bar on phones in $name mode', (
        WidgetTester tester,
      ) async {
        await _pumpApp(tester, size);

        expect(find.byType(BottomNavigationBar), findsOneWidget);
        expect(find.byType(AppSidebarWidget), findsNothing);
      });
    }

    testWidgets('shows the sidebar with all resources on tablets', (
      WidgetTester tester,
    ) async {
      await _pumpApp(tester, _tablet);

      expect(find.byType(BottomNavigationBar), findsNothing);
      expect(find.byType(AppSidebarWidget), findsOneWidget);
      expect(_sidebarItem('Pods'), findsOneWidget);
      expect(_isSelected(tester, 'Home'), isTrue);
    });

    testWidgets('has a background behind the sidebar and the content', (
      WidgetTester tester,
    ) async {
      await _pumpApp(tester, _tablet);

      final background = tester.widget<ColoredBox>(
        find
            .descendant(
              of: find.byType(AppTabletLayoutWidget),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(background.color.a, 1.0);
    });

    testWidgets('shows only the main pages on small tablets', (
      WidgetTester tester,
    ) async {
      await _pumpApp(tester, _smallTablet);

      expect(_sidebarItem('Settings'), findsOneWidget);
      expect(_sidebarItem('Pods'), findsNothing);
    });

    testWidgets('navigates to resources and pages via the sidebar', (
      WidgetTester tester,
    ) async {
      await _pumpApp(tester, _tablet);

      await tester.tap(_sidebarItem('Pods'));
      await _settle(tester);
      expect(_isSelected(tester, 'Pods'), isTrue);
      expect(_isSelected(tester, 'Resources'), isFalse);

      await tester.tap(_sidebarItem('Deployments'));
      await _settle(tester);
      expect(
        tester
            .widget<ResourcesList>(find.byType(ResourcesList))
            .resource
            .plural,
        'Deployments',
      );
      expect(navigatorKey.currentState!.canPop(), isFalse);

      await tester.tap(_sidebarItem('Settings'));
      await _settle(tester);
      expect(find.byType(Settings), findsOneWidget);
      expect(_isSelected(tester, 'Settings'), isTrue);
      expect(_isSelected(tester, 'Deployments'), isFalse);
    });

    testWidgets('opens the clusters next to the sidebar', (
      WidgetTester tester,
    ) async {
      await _pumpApp(tester, _tablet);

      await tester.tap(
        find.descendant(
          of: find.byType(AppSidebarWidget),
          matching: find.text('test-cluster'),
        ),
      );
      await _settle(tester);

      expect(find.byType(AppClustersWidget), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(AppClustersWidget)).dx,
        greaterThanOrEqualTo(
          tester.getTopRight(find.byType(AppSidebarWidget)).dx,
        ),
      );
    });

    testWidgets('keeps the current page when the size changes', (
      WidgetTester tester,
    ) async {
      await _pumpApp(tester, _tablet);
      await tester.tap(_sidebarItem('Settings'));
      await _settle(tester);

      _setSize(tester, _phone);
      await _settle(tester);
      expect(find.byType(AppSidebarWidget), findsNothing);
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.byType(Settings), findsOneWidget);

      _setSize(tester, _tablet);
      await _settle(tester);
      expect(find.byType(Settings), findsOneWidget);
      expect(_isSelected(tester, 'Settings'), isTrue);
    });
  });
}
