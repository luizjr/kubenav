import 'package:flutter_svg/svg.dart';
import 'package:kubenav/repositories/app_repository.dart';
import 'package:kubenav/repositories/clusters_repository.dart';
import 'package:kubenav/utils/constants.dart';
import 'package:kubenav/utils/custom_icons.dart';
import 'package:kubenav/utils/helpers.dart';
import 'package:kubenav/utils/navigate.dart';
import 'package:kubenav/utils/showmodal.dart';
import 'package:kubenav/utils/themes.dart';
import 'package:kubenav/widgets/home/home.dart';
import 'package:kubenav/widgets/plugins/plugins.dart';
import 'package:kubenav/widgets/resources/resources.dart';
import 'package:kubenav/widgets/resources/resources/resources.dart';
import 'package:kubenav/widgets/resources/resources_list.dart';
import 'package:kubenav/widgets/settings/settings.dart';
import 'package:kubenav/widgets/shared/app_clusters_widget.dart';
import 'package:kubenav/widgets/shared/app_namespaces_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// The [AppSidebarWidget] is the navigation for tablets and replaces the
/// `AppBottomNavigationBarWidget` which is used on phones. It provides access
/// to the main pages of the app and to all resources grouped by their category.
///
/// When [isExpanded] is `false` only the main pages are shown as icons, so that
/// there is enough space left for the content on smaller tablets.
///
/// The sidebar is rendered outside of the navigator, so that we have to use the
/// [navigatorKey] to navigate to another page or to show a modal.
class AppSidebarWidget extends StatefulWidget {
  const AppSidebarWidget({super.key, required this.isExpanded});

  final bool isExpanded;

  @override
  State<AppSidebarWidget> createState() => _AppSidebarWidgetState();
}

class _AppSidebarWidgetState extends State<AppSidebarWidget> {
  final Set<String> _expandedCategories = {ResourceCategories.workload};
  Resource? _selectedResource;

  /// [_goTo] navigates to the provided [page] and removes all previous pages.
  /// If the [page] is already shown nothing happens.
  void _goTo(int pageIndex, Widget page, {Resource? resource}) {
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      return;
    }

    AppRepository appRepository = Provider.of<AppRepository>(
      context,
      listen: false,
    );

    if (!navigator.canPop() &&
        appRepository.currentPageIndex == pageIndex &&
        _selectedResource == resource) {
      return;
    }

    setState(() {
      _selectedResource = resource;
    });
    navigate(navigator.context, page, pageIndex);
  }

  /// [_showModal] shows the provided [widget] in a modal above the content.
  void _showModal(Widget widget) {
    final navigator = navigatorKey.currentState;
    if (navigator != null) {
      showModal(navigator.context, widget);
    }
  }

  /// [_buildHeader] builds the header of the sidebar, which shows the active
  /// cluster and namespace and allows a user to change them.
  Widget _buildHeader(BuildContext context) {
    ClustersRepository clustersRepository = Provider.of<ClustersRepository>(
      context,
      listen: true,
    );
    final activeCluster = clustersRepository.getCluster(
      clustersRepository.activeClusterId,
    );
    final name = activeCluster?.name ?? 'No Active Cluster';

    final avatar = Container(
      height: 40,
      width: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: const BorderRadius.all(
          Radius.circular(Constants.sizeBorderRadius),
        ),
      ),
      child: Icon(
        CustomIcons.clusters,
        size: 24,
        color: Theme.of(context).colorScheme.onPrimary,
      ),
    );

    if (!widget.isExpanded) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: Constants.spacingMiddle),
        child: InkWell(
          onTap: () => _showModal(const AppClustersWidget()),
          child: Semantics(label: name, button: true, child: avatar),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(Constants.spacingSmall),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(Constants.sizeBorderRadius),
              onTap: () => _showModal(const AppClustersWidget()),
              child: Padding(
                padding: const EdgeInsets.all(Constants.spacingSmall),
                child: Row(
                  children: [
                    avatar,
                    const SizedBox(width: Constants.spacingListItemContent),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: primaryTextStyle(context, size: 18),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (activeCluster != null)
                            Text(
                              activeCluster.namespace == ''
                                  ? 'All Namespaces'
                                  : activeCluster.namespace,
                              style: secondaryTextStyle(context),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (activeCluster != null)
            IconButton(
              icon: const Icon(CustomIcons.namespaces),
              color: Theme.of(context).extension<CustomColors>()!.textSecondary,
              onPressed: () => _showModal(const AppNamespacesWidget()),
            ),
        ],
      ),
    );
  }

  /// [_buildPages] builds the items for the main pages of the app. These are
  /// the same pages as in the bottom navigation bar on phones.
  List<Widget> _buildPages(int currentPageIndex, Resource? selectedResource) {
    Widget buildPage(String title, IconData icon, int pageIndex, Widget page) {
      return AppSidebarItem(
        title: title,
        icon: Icon(icon, size: 24),
        isExpanded: widget.isExpanded,
        isSelected: currentPageIndex == pageIndex && selectedResource == null,
        onTap: () => _goTo(pageIndex, page),
      );
    }

    return [
      buildPage('Home', Icons.home, Constants.pageIndexHome, const Home()),
      buildPage(
        'Resources',
        CustomIcons.kubernetes,
        Constants.pageIndexResources,
        const Resources(),
      ),
      buildPage(
        'Plugins',
        Icons.extension,
        Constants.pageIndexPlugins,
        const Plugins(),
      ),
      buildPage(
        'Settings',
        Icons.settings,
        Constants.pageIndexSettings,
        const Settings(),
      ),
    ];
  }

  /// [_buildCategory] builds the title of a resource [category] and, when the
  /// category is expanded, the items for all resources of this category.
  List<Widget> _buildCategory(
    BuildContext context,
    String category,
    Resource? selectedResource,
  ) {
    final isCategoryExpanded = _expandedCategories.contains(category);

    return [
      InkWell(
        onTap: () {
          setState(() {
            if (!_expandedCategories.remove(category)) {
              _expandedCategories.add(category);
            }
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Constants.spacingLarge,
            vertical: Constants.spacingListItemContent,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  category,
                  style: secondaryTextStyle(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                isCategoryExpanded
                    ? Icons.keyboard_arrow_down
                    : Icons.keyboard_arrow_right,
                size: 20,
                color: Theme.of(context)
                    .extension<CustomColors>()!
                    .textSecondary,
              ),
            ],
          ),
        ),
      ),
      if (isCategoryExpanded)
        ...resources
            .where((resource) => resource.category == category)
            .map(
              (resource) => AppSidebarItem(
                title: resource.plural,
                icon: Container(
                  height: 28,
                  width: 28,
                  padding: const EdgeInsets.all(Constants.spacingExtraSmall),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(Constants.spacingSmall),
                  ),
                  child: SvgPicture.asset(
                    'assets/resources/${resource.icon}.svg',
                  ),
                ),
                isExpanded: true,
                isSelected: selectedResource == resource,
                onTap: () => _goTo(
                  Constants.pageIndexResources,
                  ResourcesList(
                    /// The key is required, so that a new state is created when
                    /// the user switches between two resources.
                    key: ValueKey('${resource.path}/${resource.resource}'),
                    resource: resource,
                    namespace: null,
                    selector: null,
                  ),
                  resource: resource,
                ),
              ),
            ),
    ];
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

    /// The current page can also be changed from outside of the sidebar, so that
    /// we only highlight the selected resource on the resources page.
    final selectedResource =
        appRepository.currentPageIndex == Constants.pageIndexResources
        ? _selectedResource
        : null;

    return Material(
      color: Color.alphaBlend(
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
        Theme.of(context).colorScheme.surface,
      ),
      child: SafeArea(
        right: false,
        bottom: false,
        child: SizedBox(
          width: widget.isExpanded
              ? Constants.sizeSidebarExpanded
              : Constants.sizeSidebarCollapsed,
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.only(
                    bottom:
                        MediaQuery.paddingOf(context).bottom +
                        Constants.spacingMiddle,
                  ),
                  children: [
                    ..._buildPages(
                      appRepository.currentPageIndex,
                      selectedResource,
                    ),
                    if (widget.isExpanded &&
                        clustersRepository.clusters.isNotEmpty) ...[
                      const SizedBox(height: Constants.spacingSmall),
                      for (final category in resourceCategories)
                        ..._buildCategory(context, category, selectedResource),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The [AppSidebarItem] widget renders a single item in the [AppSidebarWidget].
/// If [isExpanded] is `false` the [title] is shown below the [icon].
class AppSidebarItem extends StatelessWidget {
  const AppSidebarItem({
    super.key,
    required this.title,
    required this.icon,
    required this.isExpanded,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final Widget icon;
  final bool isExpanded;
  final bool isSelected;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final iconColor = isSelected
        ? primaryColor
        : Theme.of(context).extension<CustomColors>()!.textSecondary;

    return Semantics(
      selected: isSelected,
      button: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Constants.spacingSmall,
          vertical: 2,
        ),
        child: Material(
          color: isSelected
              ? primaryColor.withValues(alpha: 0.20)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(Constants.spacingLarge),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: IconTheme.merge(
              data: IconThemeData(color: iconColor),
              child: isExpanded
                  ? Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(
                        horizontal: Constants.spacingMiddle,
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 28, child: Center(child: icon)),
                          const SizedBox(
                            width: Constants.spacingListItemContent,
                          ),
                          Expanded(
                            child: Text(
                              title,
                              style: normalTextStyle(context),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: Constants.spacingSmall,
                      ),
                      child: Column(
                        children: [
                          icon,
                          const SizedBox(height: Constants.spacingExtraSmall),
                          Text(
                            title,
                            style: secondaryTextStyle(context, size: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
