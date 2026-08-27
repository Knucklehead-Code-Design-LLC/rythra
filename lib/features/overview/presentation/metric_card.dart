import 'package:flutter/material.dart';

import '../../../core/contracts/resource_kind.dart';
import '../../../core/presentation/rythra_tokens.g.dart';
import '../domain/overview_snapshot.dart';

final class OverviewMetricCard extends StatelessWidget {
  const OverviewMetricCard({required this.metric, super.key});

  final OverviewMetric metric;

  @override
  Widget build(BuildContext context) {
    final unavailable = !metric.value.isAvailable;
    final statusLabel = unavailable
        ? 'Unavailable'
        : _statusLabel(metric.status);
    final resourceLabel = _resourceLabel(metric.resource);
    return Semantics(
      label:
          '$resourceLabel, $statusLabel, ${metric.exactValue}, ${metric.detail}',
      button: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: 216, minHeight: 172),
        padding: const EdgeInsets.all(RythraTokens.spaceLg),
        decoration: BoxDecoration(
          color: metric.isLeading
              ? RythraTokens.backgroundSelected
              : RythraTokens.backgroundSurface,
          borderRadius: BorderRadius.circular(RythraTokens.radiusLg),
          border: Border.all(
            color: metric.isLeading
                ? _resourceColor(metric.resource)
                : RythraTokens.borderSubtle,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    resourceLabel,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                _StatusPill(label: statusLabel, level: metric.status),
              ],
            ),
            const SizedBox(height: RythraTokens.spaceSm),
            Text(
              metric.exactValue,
              style: TextStyle(
                color: unavailable
                    ? RythraTokens.textTertiary
                    : _resourceColor(metric.resource),
                fontFamily: 'monospace',
                fontSize: 24,
                fontWeight: FontWeight.w500,
                height: 32 / 24,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: RythraTokens.spaceSm),
            Text(metric.detail, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  static String _resourceLabel(ResourceKind resource) => switch (resource) {
    ResourceKind.cpu => 'CPU',
    ResourceKind.memory => 'Memory',
    ResourceKind.energy => 'Energy',
    ResourceKind.disk => 'Disk',
    ResourceKind.network => 'Network',
  };

  static String _statusLabel(PressureLevel? level) => switch (level) {
    PressureLevel.low => 'Low',
    PressureLevel.moderate => 'Moderate',
    PressureLevel.high => 'High',
    null => 'Unavailable',
  };

  static Color _resourceColor(ResourceKind resource) => switch (resource) {
    ResourceKind.cpu => RythraTokens.cpu,
    ResourceKind.memory => RythraTokens.memory,
    ResourceKind.energy => RythraTokens.statusModerateForeground,
    ResourceKind.disk => RythraTokens.disk,
    ResourceKind.network => RythraTokens.network,
  };
}

final class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.level});

  final String label;
  final PressureLevel? level;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (level) {
      PressureLevel.low => (
        RythraTokens.statusLowBackground,
        RythraTokens.statusLowForeground,
      ),
      PressureLevel.moderate => (
        RythraTokens.statusModerateBackground,
        RythraTokens.statusModerateForeground,
      ),
      PressureLevel.high || null => (
        RythraTokens.statusHighBackground,
        RythraTokens.statusHighForeground,
      ),
    };
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: RythraTokens.spaceXs),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: foreground),
      ),
    );
  }
}
