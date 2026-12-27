import 'package:kubenav/utils/constants.dart';
import 'package:kubenav/utils/helpers.dart';
import 'package:kubenav/utils/resources.dart';
import 'package:kubenav/utils/themes.dart';
import 'package:kubenav/widgets/resources/resources/resources.dart';
import 'package:material_ui/material_ui.dart';

/// [ListItemUsageModel] represents the usage of a single metric (e.g. CPU or
/// memory) of a resource. The [value] is `null` when there are no metrics for
/// the resource, the [request] and [limit] are `null` when they are not set.
class ListItemUsageModel {
  const ListItemUsageModel({
    required this.title,
    required this.value,
    required this.limit,
    required this.format,
    this.request,
  });

  final String title;
  final double? value;
  final double? request;
  final double? limit;
  final String Function(double value) format;
}

/// [ListItemSummaryModel] contains the most important information of a
/// resource, so that it can be shown in a compact way via the
/// [ListItemSummary] widget.
class ListItemSummaryModel {
  const ListItemSummaryModel({
    required this.statusText,
    required this.age,
    required this.usage,
    this.ready,
    this.restarts,
    this.version,
  });

  final String statusText;
  final String age;
  final List<ListItemUsageModel> usage;
  final String? ready;
  final String? restarts;
  final String? version;
}

/// The [ListItemSummary] widget shows the [summary] of a resource. It is used
/// on tablets instead of the list of details, for resources with metrics.
class ListItemSummary extends StatelessWidget {
  const ListItemSummary({
    super.key,
    required this.name,
    required this.namespace,
    required this.status,
    required this.summary,
    required this.onMorePressed,
  });

  final String name;
  final String? namespace;
  final ResourceStatus status;
  final ListItemSummaryModel summary;
  final void Function() onMorePressed;

  /// [_buildInfo] builds a small [icon] followed by a [text].
  Widget _buildInfo(
    BuildContext context,
    IconData icon,
    String text,
    String semanticsLabel, {
    Color? color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color:
              color ??
              Theme.of(context).extension<CustomColors>()!.textSecondary,
        ),
        const SizedBox(width: Constants.spacingExtraSmall),
        Text(
          text,
          semanticsLabel: '$semanticsLabel: $text',
          style: secondaryTextStyle(context, color: color),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<CustomColors>()!;
    final statusColor = switch (status) {
      ResourceStatus.success => customColors.success,
      ResourceStatus.warning => customColors.warning,
      ResourceStatus.danger => customColors.error,
      ResourceStatus.undefined => customColors.textSecondary,
    };
    final hasRestarts = (int.tryParse(summary.restarts ?? '') ?? 0) > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                Characters(name)
                    .replaceAll(Characters(''), Characters('\u{200B}'))
                    .toString(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: primaryTextStyle(context),
              ),
            ),
            const SizedBox(width: Constants.spacingSmall),
            Text(
              summary.age,
              semanticsLabel: 'Age: ${summary.age}',
              style: secondaryTextStyle(context),
            ),
          ],
        ),
        const SizedBox(height: Constants.spacingExtraSmall),
        Row(
          spacing: Constants.spacingMiddle,
          children: [
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 10, color: statusColor),
                  const SizedBox(width: Constants.spacingSmall),
                  Flexible(
                    child: Text(
                      summary.statusText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: secondaryTextStyle(context, color: statusColor),
                    ),
                  ),
                ],
              ),
            ),
            if (summary.ready != null)
              _buildInfo(
                context,
                Icons.check_circle_outline,
                summary.ready!,
                'Ready',
              ),
            if (summary.restarts != null)
              _buildInfo(
                context,
                Icons.restart_alt,
                summary.restarts!,
                'Restarts',
                color: hasRestarts ? customColors.warning : null,
              ),
            if (summary.version != null)
              _buildInfo(
                context,
                Icons.info_outline,
                summary.version!,
                'Version',
              ),
          ],
        ),
        const SizedBox(height: Constants.spacingListItemContent),
        Row(
          spacing: Constants.spacingMiddle,
          children: [
            for (final (index, usage) in summary.usage.indexed)
              Expanded(
                child: ListItemUsage(
                  usage: usage,
                  color: index.isEven
                      ? Theme.of(context).colorScheme.primary
                      : customColors.success,
                ),
              ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                namespace ?? '',
                semanticsLabel: namespace != null
                    ? 'Namespace: $namespace'
                    : null,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: secondaryTextStyle(context),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.more_horiz),
              color: customColors.textSecondary,
              style: IconButton.styleFrom(
                minimumSize: const Size(48, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: onMorePressed,
            ),
          ],
        ),
      ],
    );
  }
}

/// The [ListItemUsage] widget shows the [usage] of a metric as bar in relation
/// to the limit. The request is shown as a small marker in the bar. If there is
/// no limit we can not calculate the percentage, so that the bar stays empty.
class ListItemUsage extends StatelessWidget {
  const ListItemUsage({super.key, required this.usage, required this.color});

  final ListItemUsageModel usage;
  final Color color;

  /// If the usage is above the [_dangerThreshold] the resource is close to its
  /// limit and we use another color to highlight this.
  static const _dangerThreshold = 0.9;
  static const _barHeight = 6.0;

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<CustomColors>()!;
    final value = usage.value;
    final request = usage.request;
    final limit = usage.limit;

    final hasLimit = limit != null && limit > 0;
    final ratio = value != null && hasLimit ? value / limit : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${usage.title} ${value != null ? usage.format(value) : '-'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: secondaryTextStyle(context),
              ),
            ),
            if (value != null)
              Text(
                ratio != null ? '${(ratio * 100).round()}%' : 'No limit',
                style: secondaryTextStyle(context),
              ),
          ],
        ),
        const SizedBox(height: Constants.spacingExtraSmall),
        SizedBox(
          height: _barHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(_barHeight / 2),
                child: ColoredBox(
                  color: customColors.textSecondary.withValues(
                    alpha: Constants.opacityIcon,
                  ),
                  child: ratio != null
                      ? FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: ratio.clamp(0.0, 1.0),
                          child: ColoredBox(
                            color: ratio >= _dangerThreshold
                                ? customColors.error
                                : color,
                          ),
                        )
                      : null,
                ),
              ),
              if (hasLimit && request != null && request < limit)
                Align(
                  /// The x value of an alignment goes from -1.0 to 1.0.
                  alignment: Alignment(2 * request / limit - 1, 0),
                  child: Container(width: 2, color: customColors.textPrimary),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// [formatCpuUsage] formats the CPU [value] for the [ListItemUsage] widget. We
/// do not need a higher precision than one millicore and only need decimals when
/// the value is larger than one core.
String formatCpuUsage(double value) {
  if (value < 1000 * 1000) {
    return '0m';
  }

  return formatCpuMetric(value, value < 1000 * 1000 * 1000 ? 0 : 2);
}

/// [formatMemoryUsage] formats the memory [value] for the [ListItemUsage]
/// widget. We do not need a higher precision than one mebibyte and only need
/// decimals when the value is larger than one gibibyte.
String formatMemoryUsage(double value) {
  if (value < 1024) {
    return '0Mi';
  }

  return formatMemoryMetric(value, value < 1024 * 1024 ? 0 : 2);
}
