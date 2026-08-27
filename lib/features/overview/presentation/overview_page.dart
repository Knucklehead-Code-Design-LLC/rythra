import 'package:flutter/material.dart';

import '../../../core/presentation/rythra_tokens.g.dart';
import '../application/overview_controller.dart';
import '../domain/overview_snapshot.dart';
import 'metric_card.dart';

final class OverviewPage extends StatelessWidget {
  const OverviewPage({required this.controller, super.key});

  final OverviewController controller;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, child) => switch (controller.state) {
      OverviewLoadState.idle || OverviewLoadState.loading => const Center(
        child: CircularProgressIndicator.adaptive(
          semanticsLabel: 'Loading local system sample',
        ),
      ),
      OverviewLoadState.failed => _LoadFailure(onRetry: controller.load),
      OverviewLoadState.ready => _OverviewContent(
        snapshot: controller.snapshot!,
      ),
    },
  );
}

final class _OverviewContent extends StatelessWidget {
  const _OverviewContent({required this.snapshot});

  final OverviewSnapshot snapshot;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 1080
          ? 5
          : constraints.maxWidth >= 760
          ? 3
          : 2;
      final availableWidth = constraints.maxWidth - 56;
      final cardWidth =
          (availableWidth - ((columns - 1) * RythraTokens.spaceMd)) / columns;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Overview', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: RythraTokens.spaceSm),
            Text(
              'A live summary of overall pressure, system activity, and supported app attribution.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            _PressureBanner(snapshot: snapshot),
            const SizedBox(height: 14),
            Wrap(
              spacing: RythraTokens.spaceMd,
              runSpacing: RythraTokens.spaceMd,
              children: snapshot.metrics
                  .map(
                    (metric) => SizedBox(
                      width: cardWidth,
                      child: OverviewMetricCard(metric: metric),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
        ),
      );
    },
  );
}

final class _PressureBanner extends StatelessWidget {
  const _PressureBanner({required this.snapshot});

  final OverviewSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final label = switch (snapshot.overallPressure) {
      PressureLevel.low => 'Low',
      PressureLevel.moderate => 'Moderate',
      PressureLevel.high => 'High',
    };
    return Semantics(
      label: '$label overall pressure. ${snapshot.pressureExplanation}',
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 66),
        padding: const EdgeInsets.symmetric(horizontal: RythraTokens.spaceLg),
        decoration: BoxDecoration(
          color: RythraTokens.statusModerateBackground,
          borderRadius: BorderRadius.circular(RythraTokens.radiusMd),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                '$label overall pressure · ${snapshot.pressureExplanation}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: RythraTokens.textPrimary,
                ),
              ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: RythraTokens.statusModerateForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _LoadFailure extends StatelessWidget {
  const _LoadFailure({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Text('Rythra could not load the latest local sample.'),
        const SizedBox(height: RythraTokens.spaceMd),
        FilledButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}
