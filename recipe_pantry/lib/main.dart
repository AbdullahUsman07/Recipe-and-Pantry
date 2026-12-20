import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/firebase_config.dart';
import 'app/providers.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'presentation/screens/startup_failure_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: firebaseOptions);
    await FirebaseAuth.instance.authStateChanges().first.timeout(
      const Duration(seconds: 3),
      onTimeout: () => FirebaseAuth.instance.currentUser,
    );
    final preferences = await SharedPreferences.getInstance();
    final offlineGuestAtStartup =
        preferences.getBool(offlineGuestModePreferenceKey) ?? false;
    runApp(
      ProviderScope(
        overrides: [
          offlineGuestInitialValueProvider.overrideWithValue(
            offlineGuestAtStartup,
          ),
        ],
        child: const RecipePantryApp(),
      ),
    );
  } on Object catch (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'app startup',
      ),
    );
    runApp(
      const MaterialApp(home: StartupFailureScreen()),
    );
  }
}

class RecipePantryApp extends ConsumerWidget {
  const RecipePantryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    ref.watch(expiryNotificationSyncProvider);
    return MaterialApp.router(
      title: 'Recipe & Pantry',
      debugShowCheckedModeBanner: false,
      theme: appLightTheme,
      darkTheme: appDarkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
