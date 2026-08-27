enum WorkspaceSection { overview, apps, history, settings }

extension WorkspaceSectionLabel on WorkspaceSection {
  String get label => switch (this) {
    WorkspaceSection.overview => 'Overview',
    WorkspaceSection.apps => 'Apps',
    WorkspaceSection.history => 'History',
    WorkspaceSection.settings => 'Settings',
  };
}
