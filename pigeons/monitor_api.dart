import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/core/contracts/monitor_api.g.dart',
    dartOptions: DartOptions(ignoreLints: false),
    swiftOut: 'macos/Runner/MonitorApi.g.swift',
    swiftOptions: SwiftOptions(),
    dartPackageName: 'rythra',
  ),
)
enum AgentLifecycleMessage {
  unavailable,
  starting,
  active,
  paused,
  resuming,
  failed,
}

enum MetricAvailabilityMessage { available, unavailable, unknown, gap }

enum MetricCapabilityMessage {
  supported,
  unavailable,
  intentionallyUnsupported,
}

enum ThermalStateMessage { nominal, fair, serious, critical }

class ProtocolRequest {
  ProtocolRequest({required this.protocolVersion});
  int protocolVersion;
}

class MonitoringCommand {
  MonitoringCommand({required this.protocolVersion, required this.active});
  int protocolVersion;
  bool active;
}

class AgentStatusMessage {
  AgentStatusMessage({
    required this.protocolVersion,
    required this.lifecycle,
    this.lastSampleEpochMilliseconds,
    this.detail,
  });
  int protocolVersion;
  AgentLifecycleMessage lifecycle;
  int? lastSampleEpochMilliseconds;
  String? detail;
}

class CapabilityReportMessage {
  CapabilityReportMessage({
    required this.protocolVersion,
    required this.systemCpu,
    required this.systemMemory,
    required this.systemNetwork,
    required this.systemThermal,
    required this.systemDiskIo,
    required this.applicationCpu,
    required this.applicationMemory,
    required this.applicationDisk,
    required this.applicationEnergy,
    required this.applicationNetwork,
    required this.betaProcessDetail,
  });
  int protocolVersion;
  MetricCapabilityMessage systemCpu;
  MetricCapabilityMessage systemMemory;
  MetricCapabilityMessage systemNetwork;
  MetricCapabilityMessage systemThermal;
  MetricCapabilityMessage systemDiskIo;
  MetricCapabilityMessage applicationCpu;
  MetricCapabilityMessage applicationMemory;
  MetricCapabilityMessage applicationDisk;
  MetricCapabilityMessage applicationEnergy;
  MetricCapabilityMessage applicationNetwork;
  MetricCapabilityMessage betaProcessDetail;
}

class MetricDoubleMessage {
  MetricDoubleMessage({required this.availability, this.value, this.reason});
  MetricAvailabilityMessage availability;
  double? value;
  String? reason;
}

class MetricIntMessage {
  MetricIntMessage({required this.availability, this.value, this.reason});
  MetricAvailabilityMessage availability;
  int? value;
  String? reason;
}

class MetricBoolMessage {
  MetricBoolMessage({required this.availability, this.value, this.reason});
  MetricAvailabilityMessage availability;
  bool? value;
  String? reason;
}

class MetricThermalStateMessage {
  MetricThermalStateMessage({
    required this.availability,
    this.value,
    this.reason,
  });
  MetricAvailabilityMessage availability;
  ThermalStateMessage? value;
  String? reason;
}

class SystemSampleMessage {
  SystemSampleMessage({
    required this.protocolVersion,
    required this.timestampEpochMilliseconds,
    required this.cpuPercent,
    required this.memoryUsedBytes,
    required this.diskBytesPerSecond,
    required this.energyMilliJoulesPerSecond,
    required this.networkUploadBytesPerSecond,
    required this.networkDownloadBytesPerSecond,
    required this.thermalState,
    required this.lowPowerModeEnabled,
  });
  int protocolVersion;
  int timestampEpochMilliseconds;
  MetricDoubleMessage cpuPercent;
  MetricIntMessage memoryUsedBytes;
  MetricDoubleMessage diskBytesPerSecond;
  MetricDoubleMessage energyMilliJoulesPerSecond;
  MetricDoubleMessage networkUploadBytesPerSecond;
  MetricDoubleMessage networkDownloadBytesPerSecond;
  MetricThermalStateMessage thermalState;
  MetricBoolMessage lowPowerModeEnabled;
}

@HostApi()
abstract class MonitoringHostApi {
  @async
  AgentStatusMessage status(ProtocolRequest request);

  @async
  CapabilityReportMessage capabilities(ProtocolRequest request);

  @async
  SystemSampleMessage currentSystemSample(ProtocolRequest request);

  @async
  void setMonitoringState(MonitoringCommand command);
}

@EventChannelApi()
abstract class MonitoringEventApi {
  SystemSampleMessage liveSamples();
  AgentStatusMessage lifecycleEvents();
}
