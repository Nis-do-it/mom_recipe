import 'package:flutter/material.dart';

import 'constants.dart';
import 'screens/root_screen.dart';
import 'services/favorites_storage.dart';
import 'services/settings_storage.dart';
import 'theme.dart';

Future<void> main() async {
  // Needed because we use plugins (shared_preferences) before runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // Load saved data BEFORE the first screen is drawn.
  await SettingsStorage.instance.load();
  await FavoritesStorage.instance.load();

  runApp(const RecipeApp());
}

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuild the whole MaterialApp when the dark-mode setting changes.
    return ListenableBuilder(
      listenable: SettingsStorage.instance,
      builder: (context, _) {
        return MaterialApp(
          title: appName,
          debugShowCheckedModeBanner: false,
          themeMode: SettingsStorage.instance.themeMode,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          home: const RootScreen(),
        );
      },
    );
  }
}
