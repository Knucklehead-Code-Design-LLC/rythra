import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythra/app/rythra_app.dart';
import 'package:rythra/app/rythra_controller.dart';
import 'package:rythra/app/workspace_section.dart';
import 'package:rythra/features/overview/application/overview_controller.dart';
import 'package:rythra/features/overview/data/fixture_overview_repository.dart';

void main() {
  testWidgets('renders honest Network and Energy states', (tester) async {
    final controller = RythraController.createForTesting(
      overviewController: OverviewController(
        repository: const FixtureOverviewRepository(),
      ),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(RythraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('System total · no app attribution'), findsOneWidget);
    expect(find.text('Unavailable on this Mac'), findsWidgets);
    expect(find.textContaining('Dropbox · leading'), findsNothing);
  });

  testWidgets('sidebar navigation retains a selected destination', (
    tester,
  ) async {
    final controller = RythraController.createForTesting(
      overviewController: OverviewController(
        repository: const FixtureOverviewRepository(),
      ),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(RythraApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Apps'));
    await tester.pump();

    expect(find.text('Apps'), findsWidgets);
    expect(controller.section, WorkspaceSection.apps);
  });
}
