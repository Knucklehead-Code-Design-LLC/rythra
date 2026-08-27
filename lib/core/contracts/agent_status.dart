enum AgentLifecycle { unavailable, starting, active, paused, resuming, failed }

final class AgentStatus {
  const AgentStatus({
    required this.protocolVersion,
    required this.lifecycle,
    required this.lastSampleAt,
    this.detail,
  });

  final int protocolVersion;
  final AgentLifecycle lifecycle;
  final DateTime? lastSampleAt;
  final String? detail;
}
