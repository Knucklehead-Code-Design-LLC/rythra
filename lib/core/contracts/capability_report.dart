final class CapabilityReport {
  const CapabilityReport({
    required this.protocolVersion,
    required this.systemCpu,
    required this.systemMemory,
    required this.systemNetwork,
    required this.applicationCpu,
    required this.applicationMemory,
    required this.applicationDisk,
    required this.applicationEnergy,
    required this.betaProcessDetail,
  });

  final int protocolVersion;
  final bool systemCpu;
  final bool systemMemory;
  final bool systemNetwork;
  final bool applicationCpu;
  final bool applicationMemory;
  final bool applicationDisk;
  final bool applicationEnergy;
  final bool betaProcessDetail;

  bool get applicationNetwork => false;
}
