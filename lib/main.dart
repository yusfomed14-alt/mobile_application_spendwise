import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'injection.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = AppDependencies();
  runApp(SpendWiseApp(dependencies: dependencies));
}
