import 'package:flutter_test/flutter_test.dart';
import 'package:rythra/core/contracts/metric_value.dart';

void main() {
  test('available values retain their exact value', () {
    const value = MetricValue<double>.available(42.5);

    expect(value.availability, MetricAvailability.available);
    expect(value.value, 42.5);
    expect(value.reason, isNull);
  });

  test('unavailable values preserve a reason without inventing zero', () {
    const value = MetricValue<double>.unavailable(
      'Per-app Network is not available on macOS',
    );

    expect(value.availability, MetricAvailability.unavailable);
    expect(value.value, isNull);
    expect(value.reason, contains('Network'));
  });

  test('gap values remain distinct from unknown values', () {
    const gap = MetricValue<int>.gap('Mac asleep');
    const unknown = MetricValue<int>.unknown();

    expect(gap.availability, MetricAvailability.gap);
    expect(unknown.availability, MetricAvailability.unknown);
  });
}
