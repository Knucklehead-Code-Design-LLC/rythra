import '../../../core/contracts/metric_value.dart';
import '../../../core/contracts/resource_kind.dart';

enum PressureLevel { low, moderate, high }

final class OverviewMetric {
  const OverviewMetric({
    required this.resource,
    required this.value,
    required this.exactValue,
    required this.status,
    required this.detail,
    required this.isLeading,
  });

  final ResourceKind resource;
  final MetricValue<num> value;
  final String exactValue;
  final PressureLevel? status;
  final String detail;
  final bool isLeading;

  bool get canAttributeApplication => resource != ResourceKind.network;
}

final class OverviewSnapshot {
  const OverviewSnapshot({
    required this.capturedAt,
    required this.overallPressure,
    required this.pressureExplanation,
    required this.metrics,
    required this.heaviestApplication,
  });

  final DateTime capturedAt;
  final PressureLevel overallPressure;
  final String pressureExplanation;
  final List<OverviewMetric> metrics;
  final String heaviestApplication;
}
