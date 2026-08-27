import 'metric_value.dart';

final class NetworkRates {
  const NetworkRates({
    required this.uploadBytesPerSecond,
    required this.downloadBytesPerSecond,
  });

  final double uploadBytesPerSecond;
  final double downloadBytesPerSecond;
}

final class SystemSample {
  const SystemSample({
    required this.protocolVersion,
    required this.timestamp,
    required this.cpuPercent,
    required this.memoryUsedBytes,
    required this.diskBytesPerSecond,
    required this.energyRate,
    required this.networkRates,
  });

  final int protocolVersion;
  final DateTime timestamp;
  final MetricValue<double> cpuPercent;
  final MetricValue<int> memoryUsedBytes;
  final MetricValue<double> diskBytesPerSecond;
  final MetricValue<double> energyRate;
  final MetricValue<NetworkRates> networkRates;
}
