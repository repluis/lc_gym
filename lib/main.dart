import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app/app.dart';
import 'app/di.dart';
import 'infrastructure/database/database_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('es');
  await DatabaseHelper.instance.database;

  final deps = AppDependencies();
  await deps.themeController.load();

  runApp(GymApp(deps: deps));
}
