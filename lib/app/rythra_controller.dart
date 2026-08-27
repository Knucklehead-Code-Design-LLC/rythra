import 'package:flutter/foundation.dart';

import '../features/overview/application/overview_controller.dart';
import '../features/overview/data/fixture_overview_repository.dart';
import 'workspace_section.dart';

final class RythraController extends ChangeNotifier {
  RythraController({required this.overviewController});

  factory RythraController.create() => RythraController(
    overviewController: OverviewController(
      repository: const FixtureOverviewRepository(),
    ),
  );

  factory RythraController.createForTesting({
    required OverviewController overviewController,
  }) => RythraController(overviewController: overviewController);

  final OverviewController overviewController;
  WorkspaceSection _section = WorkspaceSection.overview;

  WorkspaceSection get section => _section;

  void selectSection(WorkspaceSection section) {
    if (_section == section) {
      return;
    }
    _section = section;
    notifyListeners();
  }

  @override
  void dispose() {
    overviewController.dispose();
    super.dispose();
  }
}
