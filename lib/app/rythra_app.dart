import 'package:flutter/material.dart';

import '../core/presentation/rythra_theme.dart';
import 'rythra_controller.dart';
import 'rythra_workspace.dart';

final class RythraApp extends StatefulWidget {
  const RythraApp({required this.controller, super.key});

  final RythraController controller;

  @override
  State<RythraApp> createState() => _RythraAppState();
}

final class _RythraAppState extends State<RythraApp> {
  @override
  void initState() {
    super.initState();
    widget.controller.overviewController.load();
  }

  @override
  void didUpdateWidget(RythraApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      widget.controller.overviewController.load();
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Rythra',
    debugShowCheckedModeBanner: false,
    theme: RythraTheme.light(),
    darkTheme: RythraTheme.dark(),
    themeMode: ThemeMode.system,
    home: RythraWorkspace(controller: widget.controller),
  );
}
