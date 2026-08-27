import 'package:flutter/widgets.dart';

import 'app/rythra_app.dart';
import 'app/rythra_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(RythraApp(controller: RythraController.create()));
}
