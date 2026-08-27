import 'package:flutter/material.dart';

import '../core/presentation/rythra_tokens.g.dart';
import '../features/overview/presentation/overview_page.dart';
import 'rythra_controller.dart';
import 'workspace_section.dart';

final class RythraWorkspace extends StatelessWidget {
  const RythraWorkspace({required this.controller, super.key});

  final RythraController controller;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, child) => Scaffold(
      body: SafeArea(
        child: Row(
          children: <Widget>[
            _Sidebar(controller: controller),
            Expanded(child: _buildDestination()),
          ],
        ),
      ),
    ),
  );

  Widget _buildDestination() => switch (controller.section) {
    WorkspaceSection.overview => OverviewPage(
      controller: controller.overviewController,
    ),
    final section => _FoundationPlaceholder(section: section),
  };
}

final class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.controller});

  final RythraController controller;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Primary navigation',
    child: Container(
      width: RythraTokens.sidebarWidth,
      color: RythraTokens.backgroundSidebar,
      padding: const EdgeInsets.fromLTRB(12, 24, 12, 12),
      child: Column(
        children: WorkspaceSection.values
            .map(
              (section) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SidebarItem(
                  section: section,
                  selected: controller.section == section,
                  onPressed: () => controller.selectSection(section),
                ),
              ),
            )
            .toList(growable: false),
      ),
    ),
  );
}

final class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.section,
    required this.selected,
    required this.onPressed,
  });

  final WorkspaceSection section;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: SizedBox(
      height: 36,
      width: double.infinity,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          alignment: Alignment.centerLeft,
          foregroundColor: selected
              ? RythraTokens.textSelected
              : RythraTokens.textPrimary,
          backgroundColor: selected
              ? RythraTokens.backgroundSelected
              : RythraTokens.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RythraTokens.radiusLg),
            side: BorderSide(
              color: selected ? RythraTokens.accent : RythraTokens.transparent,
            ),
          ),
        ),
        child: Row(
          children: <Widget>[
            const Text('◉'),
            const SizedBox(width: 8),
            Text(section.label),
          ],
        ),
      ),
    ),
  );
}

final class _FoundationPlaceholder extends StatelessWidget {
  const _FoundationPlaceholder({required this.section});

  final WorkspaceSection section;

  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(
      label: '${section.label} implementation pending its milestone',
      child: Text(
        section.label,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    ),
  );
}
