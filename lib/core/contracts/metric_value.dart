enum MetricAvailability { available, unavailable, unknown, gap }

final class MetricValue<T extends Object> {
  const MetricValue.available(this.value)
    : availability = MetricAvailability.available,
      reason = null;

  const MetricValue.unavailable(this.reason)
    : availability = MetricAvailability.unavailable,
      value = null;

  const MetricValue.unknown([this.reason])
    : availability = MetricAvailability.unknown,
      value = null;

  const MetricValue.gap(this.reason)
    : availability = MetricAvailability.gap,
      value = null;

  final MetricAvailability availability;
  final T? value;
  final String? reason;

  bool get isAvailable => availability == MetricAvailability.available;

  R fold<R>({
    required R Function(T value) available,
    required R Function(MetricAvailability state, String? reason) missing,
  }) {
    final currentValue = value;
    if (currentValue != null && isAvailable) {
      return available(currentValue);
    }
    return missing(availability, reason);
  }
}
