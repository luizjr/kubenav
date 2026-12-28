import 'package:flutter_test/flutter_test.dart';
import 'package:kubenav/models/kubernetes/schema.models.swagger.dart';
import 'package:kubenav/widgets/resources/resources/resources.dart';
import 'package:kubenav/widgets/resources/resources/resources_pods.dart';

void main() {
  group('formatToleration', () {
    const values = <String, Map<String, dynamic>>{
      'node.kubernetes.io/not-ready:NoExecute op=Exists for 300s': {
        'key': 'node.kubernetes.io/not-ready',
        'operator': 'Exists',
        'effect': 'NoExecute',
        'tolerationSeconds': 300,
      },
      'dedicated=gpu:NoSchedule op=Equal': {
        'key': 'dedicated',
        'value': 'gpu',
        'effect': 'NoSchedule',
      },
      'op=Exists': {'operator': 'Exists'},
    };

    for (final MapEntry(key: expected, value: toleration) in values.entries) {
      test('formats "$expected"', () {
        expect(
          formatToleration(IoK8sApiCoreV1Toleration.fromJson(toleration)),
          expected,
        );
      });
    }
  });

  group('resourcePod.getStatus', () {
    (String, ResourceStatus) getStatus(Map<String, dynamic> status) {
      return resourcePod.getStatus!(
        IoK8sApiCoreV1Pod.fromJson({
          'metadata': {'name': 'nginx'},
          'spec': {
            'containers': [
              {'name': 'nginx'},
            ],
          },
          'status': status,
        }),
      );
    }

    Map<String, dynamic> containerStatus(Map<String, dynamic> state) {
      return {
        'name': 'nginx',
        'image': 'nginx',
        'imageID': 'nginx',
        'ready': state.containsKey('running'),
        'restartCount': 0,
        'state': state,
      };
    }

    test('returns success for a running Pod', () {
      expect(
        getStatus({
          'phase': 'Running',
          'containerStatuses': [
            containerStatus({'running': <String, dynamic>{}}),
          ],
        }),
        ('Running', ResourceStatus.success),
      );
    });

    test('returns the reason for a waiting container', () {
      expect(
        getStatus({
          'phase': 'Running',
          'containerStatuses': [
            containerStatus({
              'waiting': {'reason': 'CrashLoopBackOff'},
            }),
          ],
        }),
        ('CrashLoopBackOff', ResourceStatus.danger),
      );
    });
  });
}
