import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/data/repository.dart';
import 'src/data/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = AppRepository();
  await repository.open();

  final settingsStore = SettingsStore();
  final settings = await settingsStore.load();

  runApp(
    IbdJournalApp(
      repository: repository,
      settingsStore: settingsStore,
      initialSettings: settings,
    ),
  );
}
