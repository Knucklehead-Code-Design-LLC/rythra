import '../../../core/contracts/metric_value.dart';
import '../../../core/contracts/resource_kind.dart';
import '../domain/overview_snapshot.dart';
import 'overview_repository.dart';

final class FixtureOverviewRepository implements OverviewRepository {
  const FixtureOverviewRepository();

  @override
  Future<OverviewSnapshot> loadSnapshot() async => OverviewSnapshot(
    capturedAt: DateTime.utc(2026, 8, 27, 14, 32),
    overallPressure: PressureLevel.moderate,
    pressureExplanation: 'Safari is driving current CPU use.',
    heaviestApplication: 'Safari',
    metrics: const <OverviewMetric>[
      OverviewMetric(
        resource: ResourceKind.cpu,
        value: MetricValue<num>.available(82),
        exactValue: '82%',
        status: PressureLevel.high,
        detail: 'Safari · leading',
        isLeading: true,
      ),
      OverviewMetric(
        resource: ResourceKind.memory,
        value: MetricValue<num>.available(7.8),
        exactValue: '7.8 GB',
        status: PressureLevel.moderate,
        detail: 'Xcode · leading',
        isLeading: false,
      ),
      OverviewMetric(
        resource: ResourceKind.energy,
        value: MetricValue<num>.unavailable('Unavailable on this Mac'),
        exactValue: '—',
        status: null,
        detail: 'Unavailable on this Mac',
        isLeading: false,
      ),
      OverviewMetric(
        resource: ResourceKind.disk,
        value: MetricValue<num>.available(42),
        exactValue: '42 MB/s',
        status: PressureLevel.low,
        detail: 'Xcode · leading',
        isLeading: false,
      ),
      OverviewMetric(
        resource: ResourceKind.network,
        value: MetricValue<num>.available(12.4),
        exactValue: '12.4 MB/s',
        status: PressureLevel.low,
        detail: 'System total · no app attribution',
        isLeading: false,
      ),
    ],
  );
}
