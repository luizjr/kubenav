import 'dart:math';

import 'package:kubenav/utils/constants.dart';
import 'package:kubenav/utils/helpers.dart';
import 'package:material_ui/material_ui.dart';

/// The [AppResponsiveListWidget] renders a list of items. On phones the items
/// are always rendered below each other. On tablets the items are rendered in
/// multiple columns, when there is enough space.
///
/// The number of columns depends on the available width: Each column must have
/// at least a width of [minColumnWidth] and there are never more columns than
/// [maxColumns].
///
/// The list doesn't scroll and must be used within another scroll view.
class AppResponsiveListWidget extends StatelessWidget {
  const AppResponsiveListWidget({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.minColumnWidth = 400,
    this.maxColumns = 2,
  });

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final double minColumnWidth;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final columns = isTablet(context)
            ? (constraints.maxWidth / minColumnWidth).floor().clamp(
                1,
                maxColumns,
              )
            : 1;

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: Constants.spacingMiddle,
          ),
          separatorBuilder: (context, index) =>
              const SizedBox(height: Constants.spacingMiddle),
          itemCount: (itemCount / columns).ceil(),
          itemBuilder: (context, row) {
            if (columns == 1) {
              return itemBuilder(context, row);
            }

            final start = row * columns;
            final end = min(start + columns, itemCount);

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Constants.spacingMiddle,
              children: [
                for (var index = start; index < end; index++)
                  Expanded(child: itemBuilder(context, index)),

                /// Fill the last row with empty columns, so that all items have
                /// the same width.
                for (var index = end; index < start + columns; index++)
                  const Expanded(child: SizedBox.shrink()),
              ],
            );
          },
        );
      },
    );
  }
}
