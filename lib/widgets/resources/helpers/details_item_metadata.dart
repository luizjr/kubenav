import 'package:kubenav/models/kubernetes/schema.models.swagger.dart';
import 'package:kubenav/utils/helpers.dart';
import 'package:kubenav/utils/navigate.dart';
import 'package:kubenav/utils/resources.dart';
import 'package:kubenav/widgets/resources/helpers/details_item.dart';
import 'package:kubenav/widgets/resources/resources/resources_namespaces.dart';
import 'package:kubenav/widgets/resources/resources_details.dart';
import 'package:material_ui/material_ui.dart';

/// The [DetailsItemMetadata] widget is used to show the metadata of a
/// Kubernetes resource.
class DetailsItemMetadata extends StatelessWidget {
  const DetailsItemMetadata({
    super.key,
    required this.kind,
    required this.metadata,
  });

  final String? kind;
  final IoK8sApimachineryPkgApisMetaV1ObjectMeta? metadata;

  /// [_buildTablet] shows the metadata on tablets. The title and the kind are
  /// not needed there, because the kind is already shown in the app bar.
  Widget _buildTablet(BuildContext context) {
    final namespace = metadata?.namespace;

    return DetailsItem(
      title: null,
      details: [
        DetailsItemModel(name: 'Name', values: metadata?.name),
        DetailsItemModel(
          name: 'Namespace',
          values: namespace,
          onTap: (index) {
            navigate(
              context,
              ResourcesDetails(
                name: namespace ?? '',
                namespace: null,
                resource: resourceNamespace,
              ),
            );
          },
        ),
        DetailsItemModel(
          name: 'Created',
          values: metadata?.creationTimestamp != null
              ? '${formatTime(metadata!.creationTimestamp!.toUtc())} UTC (${getAge(metadata!.creationTimestamp)})'
              : null,
        ),
        DetailsItemModel(
          name: 'Labels',
          values: metadata?.labels?.entries
              .map((e) => '${e.key} = ${e.value}')
              .toList(),
        ),
        DetailsItemModel(
          name: 'Annotations',
          values: metadata?.annotations?.entries
              .map((e) => '${e.key} = ${e.value}')
              .toList(),
        ),
        DetailsItemModel(
          name: 'Owner References',
          values: metadata?.ownerReferences
              ?.map((e) => '${e.kind} / ${e.name}')
              .toList(),
          onTap: (index) {
            goToReference(
              context,
              metadata?.ownerReferences?[index],
              metadata?.namespace,
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isTablet(context)) {
      return _buildTablet(context);
    }

    final ownerReferences = metadata?.ownerReferences
        ?.map(
          (ownerReference) => '${ownerReference.kind} (${ownerReference.name})',
        )
        .toList();

    return DetailsItem(
      title: 'Metadata',
      details: [
        DetailsItemModel(name: 'Kind', values: kind),
        DetailsItemModel(name: 'Name', values: metadata?.name),
        DetailsItemModel(name: 'Namespace', values: metadata?.namespace),
        DetailsItemModel(
          name: 'Age',
          values: getAge(metadata?.creationTimestamp),
        ),
        DetailsItemModel(
          name: 'Labels',
          values: metadata?.labels?.entries
              .map((e) => '${e.key}: ${e.value}')
              .toList(),
        ),
        DetailsItemModel(
          name: 'Annotations',
          values: metadata?.annotations?.entries
              .map((e) => '${e.key}: ${e.value}')
              .toList(),
        ),
        DetailsItemModel(
          name: 'Owner References',
          values: ownerReferences,
          onTap: (int index) {
            goToReference(
              context,
              metadata?.ownerReferences?[index],
              metadata?.namespace,
            );
          },
        ),
      ],
    );
  }
}
