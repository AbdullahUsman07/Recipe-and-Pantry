import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'data/app_providers.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Wait for persisted Firebase Auth state (important on web) before building router.
  try {
    await FirebaseAuth.instance.authStateChanges().first.timeout(
          const Duration(seconds: 3),
          onTimeout: () => FirebaseAuth.instance.currentUser,
        );
  } catch (_) {}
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
