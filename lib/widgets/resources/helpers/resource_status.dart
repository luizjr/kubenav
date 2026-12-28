import 'package:kubenav/utils/constants.dart';
import 'package:kubenav/utils/helpers.dart';
import 'package:kubenav/utils/themes.dart';
import 'package:kubenav/widgets/resources/resources/resources.dart';
import 'package:material_ui/material_ui.dart';

/// [getResourceStatusColor] returns the color which should be used for the
/// provided [status].
Color getResourceStatusColor(BuildContext context, ResourceStatus status) {
  final customColors = Theme.of(context).extension<CustomColors>()!;

  return switch (status) {
    ResourceStatus.success => customColors.success,
    ResourceStatus.warning => customColors.warning,
    ResourceStatus.danger => customColors.error,
    ResourceStatus.undefined => customColors.textSecondary,
  };
}

/// The [ResourceStatusChip] widget shows the status of a resource next to the
/// name of the resource, e.g. in the app bar.
class ResourceStatusChip extends StatelessWidget {
  const ResourceStatusChip({
    super.key,
    required this.text,
    required this.status,
  });

  final String text;
  final ResourceStatus status;

  @override
  Widget build(BuildContext context) {
    final color = getResourceStatusColor(context, status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Constants.spacingListItemContent,
        vertical: Constants.spacingExtraSmall,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: Constants.opacityTag),
        borderRadius: BorderRadius.circular(Constants.sizeBorderRadius),
      ),
      child: Text(
        text,
        semanticsLabel: 'Status: $text',
        style: secondaryTextStyle(context, color: color),
      ),
    );
  }
}
