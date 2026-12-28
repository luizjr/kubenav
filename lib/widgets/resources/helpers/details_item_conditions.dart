import 'package:kubenav/models/kubernetes/schema.models.swagger.dart';
import 'package:kubenav/utils/constants.dart';
import 'package:kubenav/utils/helpers.dart';
import 'package:kubenav/utils/resources.dart';
import 'package:kubenav/utils/showmodal.dart';
import 'package:kubenav/utils/themes.dart';
import 'package:kubenav/widgets/resources/helpers/details_item.dart';
import 'package:kubenav/widgets/shared/app_list_item.dart';
import 'package:material_ui/material_ui.dart';

/// The [DetailsItemConditions] widget is used to show the conditions of a
/// Kubernetes resource.
class DetailsItemConditions extends StatelessWidget {
  const DetailsItemConditions({super.key, required this.conditions});

  final List<IoK8sApimachineryPkgApisMetaV1Condition>? conditions;

  @override
  Widget build(BuildContext context) {
    if (conditions != null && conditions!.isNotEmpty) {
      if (isTablet(context)) {
        return DetailsItem(
          title: null,
          details: [
            DetailsItemModel(
              name: 'Conditions',
              values: DetailsItemConditionsRow(conditions: conditions!),
            ),
          ],
        );
      }

      return Column(
        children: [
          const SizedBox(height: Constants.spacingMiddle),
          Padding(
            padding: const EdgeInsets.all(Constants.spacingMiddle),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Conditions',
                    style: primaryTextStyle(context, size: 18),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 128,
            child: GridView.count(
              scrollDirection: Axis.horizontal,
              crossAxisCount: 2,
              childAspectRatio: 0.25,
              children: List.generate(conditions!.length, (index) {
                return Container(
                  margin: const EdgeInsets.only(
                    top: Constants.spacingSmall,
                    bottom: Constants.spacingSmall,
                    left: Constants.spacingMiddle,
                    right: Constants.spacingMiddle,
                  ),
                  child: AppListItem(
                    onTap: () {
                      showSnackbar(
                        context,
                        conditions![index].type,
                        'Status: ${conditions![index].status}\nLast Transition Time: ${getAge(conditions![index].lastTransitionTime)}\nReason: ${conditions![index].reason}\nMessage: ${conditions![index].message}',
                      );
                    },
                    child: Row(
                      children: [
                        Icon(
                          conditions![index].status == 'True'
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 24,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: Constants.spacingSmall),
                        Expanded(
                          flex: 1,
                          child: Text(
                            conditions![index].type,
                            style: normalTextStyle(context),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      );
    }

    return Container();
  }
}

/// The [DetailsItemConditionsRow] widget shows the [conditions] next to each
/// other. It is used on tablets as value of a [DetailsItem].
///
/// A condition with the status `True` can be good (e.g. `Ready`) or bad (e.g.
/// `MemoryPressure`), so that we only use the [getColor] function to highlight
/// a condition, when the meaning of the conditions is known.
class DetailsItemConditionsRow extends StatelessWidget {
  const DetailsItemConditionsRow({
    super.key,
    required this.conditions,
    this.getColor,
  });

  final List<IoK8sApimachineryPkgApisMetaV1Condition> conditions;
  final Color Function(IoK8sApimachineryPkgApisMetaV1Condition condition)?
  getColor;

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<CustomColors>()!;

    return Wrap(
      spacing: Constants.spacingMiddle,
      children: conditions.map((condition) {
        final isTrue = condition.status == 'True';
        final color =
            getColor?.call(condition) ??
            (isTrue ? customColors.textPrimary : customColors.textSecondary);

        return InkWell(
          onTap: () {
            showSnackbar(
              context,
              condition.type,
              'Status: ${condition.status}\nLast Transition Time: ${getAge(condition.lastTransitionTime)}\nReason: ${condition.reason}\nMessage: ${condition.message}',
            );
          },
          borderRadius: BorderRadius.circular(Constants.spacingExtraSmall),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: Constants.spacingExtraSmall,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Constants.spacingExtraSmall,
              children: [
                Icon(
                  switch ((getColor != null, isTrue)) {
                    (true, true) => Icons.check_circle_outline,
                    (true, false) => Icons.cancel_outlined,
                    (false, true) => Icons.radio_button_checked,
                    (false, false) => Icons.radio_button_unchecked,
                  },
                  size: 16,
                  color: color,
                ),
                Flexible(
                  child: Text(
                    condition.type,
                    semanticsLabel: '${condition.type}: ${condition.status}',
                    overflow: TextOverflow.ellipsis,
                    style: secondaryTextStyle(context, color: color),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
