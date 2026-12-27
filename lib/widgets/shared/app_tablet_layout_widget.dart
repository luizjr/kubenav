import 'package:kubenav/repositories/app_repository.dart';
import 'package:kubenav/repositories/clusters_repository.dart';
import 'package:kubenav/utils/constants.dart';
import 'package:kubenav/utils/helpers.dart';
import 'package:kubenav/utils/themes.dart';
import 'package:kubenav/widgets/shared/app_sidebar_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// The [AppTabletLayoutWidget] wraps the navigator of the app, which is passed
/// in as [child]. On tablets it renders the [AppSidebarWidget] next to the
/// navigator, so that the sidebar stays visible while the user navigates
/// through the app. On phones the [child] is rendered without any changes.
///
/// The sidebar is not shown until the user is authenticated and as long as the
/// user has to select a cluster on the start of the app.
class AppTabletLayoutWidget extends StatelessWidget {
  const AppTabletLayoutWidget({super.key, required this.child});

  final Widget child;

  /// [_buildTheme] adjusts the app bar for tablets. Since the sidebar is always
  /// visible the app bar uses the same color as the content, instead of the
  /// primary color which is used on phones.
  ThemeData _buildTheme(BuildContext context) {
    final theme = Theme.of(context);

    return theme.copyWith(
      appBarTheme: theme.appBarTheme.copyWith(
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.extension<CustomColors>()!.textPrimary,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppRepository appRepository = Provider.of<AppRepository>(
      context,
      listen: true,
    );
    ClustersRepository clustersRepository = Provider.of<ClustersRepository>(
      context,
      listen: true,
    );

    final useTabletLayout = isTablet(context);
    final showSidebar =
        useTabletLayout &&
        appRepository.isAuthenticated &&
        !(appRepository.showClusters && clustersRepository.clusters.isNotEmpty);

    /// Depending on the pixel ratio the sidebar can end within a pixel, so that
    /// we need a background. Otherwise there would be a black line between the
    /// sidebar and the content.
    return ColoredBox(
      color: useTabletLayout
          ? Theme.of(context).colorScheme.surface
          : Colors.transparent,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showSidebar)
            AppSidebarWidget(
              isExpanded:
                  MediaQuery.sizeOf(context).width >=
                  Constants.sizeSidebarExpandedBreakpoint,
            ),
          Expanded(
            /// The key ensures that the state of the navigator is preserved, when
            /// the sidebar is added or removed, e.g. when the size of the window
            /// changes.
            key: const ValueKey('app-tablet-layout-content'),

            /// The page transitions are using the whole width and are drawing a
            /// shadow next to the page, so that we have to clip the content.
            /// Otherwise it would be drawn above the sidebar.
            child: ClipRect(
              clipBehavior: showSidebar ? Clip.hardEdge : Clip.none,
              child: MediaQuery.removePadding(
                context: context,
                removeLeft: showSidebar,
                child: Theme(
                  data: useTabletLayout
                      ? _buildTheme(context)
                      : Theme.of(context),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
