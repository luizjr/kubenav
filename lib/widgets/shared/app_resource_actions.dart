import 'package:kubenav/utils/constants.dart';
import 'package:kubenav/utils/helpers.dart';
import 'package:kubenav/utils/themes.dart';
import 'package:kubenav/widgets/shared/app_actions_widget.dart';
import 'package:material_ui/material_ui.dart';

/// The [AppResourceActionsMode] enum defines all the modes which are supported
/// by the [AppResourceActions] widget.
enum AppResourceActionsMode { header, actions }

/// [AppResourceActionsModel] is the class to define an action for the
/// [AppResourceActions] widget. Each action must have a [title], a [icon]
/// and a [onTap] function which is executed when a user clicks on the action.
///
/// If an action [isSecondary] it is moved to a menu on tablets, when there are
/// too many actions to show all of them as buttons.
class AppResourceActionsModel {
  String title;
  IconData icon;
  void Function() onTap;
  bool isSecondary;

  AppResourceActionsModel({
    required this.title,
    required this.icon,
    required this.onTap,
    this.isSecondary = false,
  });
}

/// The [AppResourceActions] widget can be used to render a list of actions for
/// a resource, like viewing logs of a container, scaling deployments, etc. The
/// actions which should be shown are defined via the [actions] parameter. The
/// widget can also be used via different [mode]s, so that we can reuse the same
/// actions in different places of the UI. The following modes are supported:
///
/// - `header`: The widget can be used as a header on a page. On tablets the
///   actions are rendered as a row of buttons. If there are more than
///   [_maxTabletActions] actions the secondary ones are moved to a menu.
/// - `actions`: The actions will be shown via an [AppActionsWidget]. When this
///   mode is selected we will call `Navigator.pop(context)` before the defined
///   `onTap` function of an action to close the actions menu.
class AppResourceActions extends StatelessWidget {
  const AppResourceActions({
    super.key,
    required this.mode,
    required this.actions,
  });

  final AppResourceActionsMode mode;
  final List<AppResourceActionsModel> actions;

  static const _maxTabletActions = 6;

  /// [_buildTabletButton] builds a single button for the row of actions, which
  /// is shown on tablets.
  Widget _buildTabletButton(
    BuildContext context,
    String title,
    IconData icon,
    void Function() onPressed,
  ) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(title),
      style: OutlinedButton.styleFrom(
        foregroundColor: Theme.of(context)
            .extension<CustomColors>()!
            .textPrimary,
        iconColor: Theme.of(context).colorScheme.primary,
        minimumSize: const Size(0, 48),
        side: BorderSide(
          color: Theme.of(context)
              .extension<CustomColors>()!
              .textSecondary
              .withValues(alpha: Constants.opacityIcon),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Constants.sizeBorderRadius),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (mode == AppResourceActionsMode.header && isTablet(context)) {
      final hasMenu = actions.length > _maxTabletActions;
      final buttons = actions.where((e) => !hasMenu || !e.isSecondary);
      final menuItems = actions.where((e) => hasMenu && e.isSecondary);

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Constants.spacingMiddle),
        child: Wrap(
          spacing: Constants.spacingSmall,
          runSpacing: Constants.spacingSmall,
          children: [
            for (final action in buttons)
              _buildTabletButton(
                context,
                action.title,
                action.icon,
                action.onTap,
              ),
            if (menuItems.isNotEmpty)
              MenuAnchor(
                menuChildren: [
                  for (final action in menuItems)
                    MenuItemButton(
                      onPressed: action.onTap,
                      leadingIcon: Icon(
                        action.icon,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      child: Text(action.title),
                    ),
                ],
                builder: (context, controller, child) => _buildTabletButton(
                  context,
                  'More',
                  Icons.more_horiz,
                  () => controller.isOpen
                      ? controller.close()
                      : controller.open(),
                ),
              ),
          ],
        ),
      );
    }

    if (mode == AppResourceActionsMode.header) {
      return Container(
        height: actions.length <= 3
            ? 90
            : actions.length <= 6
            ? 180
            : actions.length <= 9
            ? 270
            : 360,
        width: MediaQuery.of(context).size.width,
        margin: const EdgeInsets.only(bottom: Constants.spacingExtraLarge),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.vertical(
            bottom: Radius.elliptical(MediaQuery.of(context).size.width, 80.0),
          ),
        ),
        child: Container(
          margin: const EdgeInsets.only(
            right: Constants.spacingMiddle,
            left: Constants.spacingMiddle,
          ),
          transform: Matrix4.translationValues(0, 16.0, 0),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).extension<CustomColors>()!.shadow,
                blurRadius: Constants.sizeBorderBlurRadius,
                spreadRadius: Constants.sizeBorderSpreadRadius,
                offset: const Offset(0.0, 0.0),
              ),
            ],
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.all(
              Radius.circular(Constants.sizeBorderRadius),
            ),
          ),
          child: Wrap(
            alignment: WrapAlignment.center,
            direction: Axis.horizontal,
            spacing: Constants.spacingSmall,
            children: actions.map((action) {
              return Container(
                constraints: BoxConstraints(
                  minWidth: MediaQuery.of(context).size.width * 0.25,
                ),
                padding: const EdgeInsets.only(
                  top: Constants.spacingMiddle,
                  bottom: Constants.spacingMiddle,
                ),
                child: Column(
                  children: [
                    InkWell(
                      onTap: action.onTap,
                      child: Column(
                        children: [
                          Icon(
                            action.icon,
                            color: Theme.of(context).colorScheme.primary,
                            size: 28,
                          ),
                          const SizedBox(height: Constants.spacingSmall),
                          Text(
                            action.title,
                            style: primaryTextStyle(context, size: 12),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      );
    }

    if (mode == AppResourceActionsMode.actions) {
      return AppActionsWidget(
        actions: actions.map((e) {
          return AppActionsWidgetAction(
            title: e.title,
            color: Theme.of(context).colorScheme.primary,
            onTap: () {
              Navigator.pop(context);
              e.onTap();
            },
          );
        }).toList(),
      );
    }

    return Container();
  }
}
