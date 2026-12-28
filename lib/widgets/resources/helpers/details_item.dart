import 'package:kubenav/utils/constants.dart';
import 'package:kubenav/utils/helpers.dart';
import 'package:kubenav/utils/showmodal.dart';
import 'package:kubenav/utils/themes.dart';
import 'package:kubenav/widgets/resources/helpers/details_item_tags.dart';
import 'package:material_ui/material_ui.dart';

/// [DetailsItemModel] is the structure of a single item in the [DetailsItem].
/// Each item requires a [name] and a [values] parameter. The [values] parameter
/// can be of type `String`, a `List<String>` or a `Widget`, when the value needs
/// a custom representation on tablets. The optional [onTap] function
/// can be used to overwrite the behaviour of what happens when the user clicks
/// on a value. It returns the `index` of the value which was clicked.
class DetailsItemModel {
  const DetailsItemModel({
    required this.name,
    required this.values,
    this.onTap,
  });

  final String name;
  final dynamic values;
  final void Function(int index)? onTap;
}

/// [DetailsItem] is a widget which can be used to render a list of  details for
/// a resource. It takes a list of [details] which are of type
/// [DetailsItemModel] and a [title]. The [smallPadding] argument can be used to
/// minimize the additional padding for the widget, so that it can be used in
/// other places, like a bottom sheet.
///
/// On tablets the details are rendered as rows, which are using the whole width.
/// There the [title] can also be omitted, when the details do not need one.
class DetailsItem extends StatelessWidget {
  const DetailsItem({
    super.key,
    required this.title,
    required this.details,
    this.goTo,
    this.goToOnTap,
  });

  final String? title;
  final List<DetailsItemModel> details;
  final String? goTo;
  final void Function()? goToOnTap;

  static const _tabletNameWidth = 200.0;

  /// [_filterDetails] filters the details list and removes all items which have
  /// no values.
  List<DetailsItemModel> _filterDetails(List<DetailsItemModel> details) {
    return details.where((e) {
      if (e.values is List<String>) {
        return e.values.isNotEmpty;
      }
      return e.values != null;
    }).toList();
  }

  /// [_buildValue] build the values field for a details item. If the value is
  /// of type `List<String>` it will render the values via the [Chip] widget. If
  /// it is of type `String` or has an unknown type it will render the value via
  /// a [Text] component.
  Widget _buildValue(
    BuildContext context,
    String name,
    dynamic values,
    void Function(int index)? onTap,
  ) {
    if (values is List<String> || values is List<String?>) {
      return Flexible(
        child: Wrap(
          children: List.generate(
            values.length,
            (index) => Container(
              margin: const EdgeInsets.all(Constants.spacingExtraSmall),
              child: ActionChip(
                onPressed: () {
                  if (onTap != null) {
                    onTap(index);
                  } else {
                    showSnackbar(context, name, values[index]);
                  }
                },
                label: Text(values[index]),
              ),
            ),
          ),
        ),
      );
    }

    if (onTap != null) {
      return Flexible(
        child: InkWell(
          onTap: () {
            onTap(-1);
          },
          child: Text(
            values.toString(),
            style: TextStyle(
              color: Theme.of(context).extension<CustomColors>()!.textPrimary,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      );
    }

    return Flexible(
      child: Text(
        values.toString(),
        style: TextStyle(
          color: Theme.of(context).extension<CustomColors>()!.textPrimary,
        ),
      ),
    );
  }

  /// [_buildGoTo] renders a link with the provided [goTo] text and [goToOnTap]
  /// function next to the title.
  Widget _buildGoTo(BuildContext context) {
    if (goTo != null && goToOnTap != null) {
      return InkWell(
        onTap: goToOnTap,
        child: Row(
          children: [
            Text(
              goTo!,
              style: secondaryTextStyle(
                context,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: Constants.spacingExtraSmall),
            Icon(
              Icons.keyboard_arrow_right,
              color: Theme.of(context).colorScheme.primary,
              size: 16,
            ),
          ],
        ),
      );
    }
    return Container();
  }

  /// [_buildTitle] renders the [title] and the link next to it.
  Widget _buildTitle(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Constants.spacingMiddle),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title ?? '',
              style: primaryTextStyle(context, size: 18),
            ),
          ),
          _buildGoTo(context),
        ],
      ),
    );
  }

  /// [_buildTabletValue] is the counterpart to [_buildValue] for tablets. Values
  /// with an [onTap] function are rendered as links and a list of values without
  /// an [onTap] function is rendered as tags.
  Widget _buildTabletValue(BuildContext context, DetailsItemModel detail) {
    final values = detail.values;
    final onTap = detail.onTap;

    if (values is Widget) {
      return values;
    }

    if (values is List<String> || values is List<String?>) {
      if (onTap != null) {
        return Wrap(
          spacing: Constants.spacingMiddle,
          children: List.generate(
            values.length,
            (index) => DetailsItemLink(
              text: values[index] ?? '-',
              onTap: () => onTap(index),
            ),
          ),
        );
      }

      return DetailsItemTags(
        tags: List.generate(values.length, (index) {
          final value = values[index] ?? '-';

          return DetailsItemTag(
            text: value,
            onTap: () => showSnackbar(context, detail.name, value),
          );
        }),
      );
    }

    if (onTap != null) {
      return DetailsItemLink(text: values.toString(), onTap: () => onTap(-1));
    }

    return Text(
      values.toString(),
      style: secondaryTextStyle(
        context,
        color: Theme.of(context).extension<CustomColors>()!.textPrimary,
      ),
    );
  }

  /// [_buildTablet] renders the [details] as rows. All names have the same
  /// width, so that the values are aligned below each other.
  Widget _buildTablet(BuildContext context, List<DetailsItemModel> details) {
    final customColors = Theme.of(context).extension<CustomColors>()!;

    return Column(
      children: [
        if (title != null) _buildTitle(context),
        for (final (index, detail) in details.indexed)
          Container(
            margin: const EdgeInsets.symmetric(
              horizontal: Constants.spacingMiddle,
            ),
            padding: const EdgeInsets.symmetric(
              vertical: Constants.spacingSmall,
            ),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  /// The last line is more visible than the other ones, because
                  /// it separates the details from the next section.
                  color: customColors.textSecondary.withValues(
                    alpha: index == details.length - 1
                        ? Constants.opacityIcon * 2
                        : Constants.opacityTag,
                  ),
                ),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Constants.spacingMiddle,
              children: [
                SizedBox(
                  width: _tabletNameWidth,
                  child: _buildTabletCell(
                    Text(
                      detail.name,
                      style: secondaryTextStyle(
                        context,
                        color: customColors.textPrimary,
                      ).copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
                Expanded(
                  child: _buildTabletCell(_buildTabletValue(context, detail)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// [_buildTabletCell] ensures that all cells of a row have the same minimum
  /// height, so that a name is always aligned with the first line of the value.
  Widget _buildTabletCell(Widget child) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 28),
      child: Align(
        alignment: Alignment.centerLeft,
        heightFactor: 1,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredDetails = _filterDetails(details);

    if (isTablet(context)) {
      return _buildTablet(context, filteredDetails);
    }

    return Wrap(
      children: [
        _buildTitle(context),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(
            left: Constants.spacingMiddle,
            right: Constants.spacingMiddle,
          ),
          padding: const EdgeInsets.all(Constants.spacingListItemContent),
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
          child: Column(
            children: List.generate(filteredDetails.length, (index) {
              return Container(
                margin: const EdgeInsets.only(
                  top: Constants.spacingSmall,
                  bottom: Constants.spacingSmall,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${filteredDetails[index].name}:',
                      style: primaryTextStyle(context, size: 14),
                      maxLines: 2,
                    ),
                    const SizedBox(width: Constants.spacingSmall),
                    _buildValue(
                      context,
                      filteredDetails[index].name,
                      filteredDetails[index].values,
                      filteredDetails[index].onTap,
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
