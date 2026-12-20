import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipe_pantry/presentation/screens/home_screen.dart';

import 'providers.dart';
import '../presentation/screens/recipe_detail_screen.dart';
import '../presentation/screens/welcome_screen.dart';
import '../presentation/screens/auth_screen.dart';
import '../presentation/screens/pantry_screen.dart';
import '../presentation/screens/add_item_screen.dart';
import '../presentation/screens/scan_barcode_screen.dart';
import '../presentation/screens/recipe_screen.dart';
import '../presentation/screens/shopping_list_screen.dart';
import '../presentation/screens/settings_screen.dart';
import '../presentation/screens/item_detail_screen.dart';
import '../presentation/screens/my_recipes_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authRepo = ref.read(authRepositoryProvider);
  final notificationService = ref.read(expiryNotificationServiceProvider);

  bool hasSession() =>
      authRepo.currentUser != null || ref.read(offlineGuestModeProvider);

  final router = GoRouter(
    initialLocation: hasSession() ? '/home' : '/welcome',
    redirect: (context, state) {
      const publicRoutes = {'/welcome', '/auth'};
      final location = state.matchedLocation;

      if (!hasSession() && !publicRoutes.contains(location)) {
        return '/auth';
      }
      if (location == '/welcome' && authRepo.currentUser != null) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
      ShellRoute(
        builder: (context, state, child) =>
            MainNavShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/pantry',
            builder: (context, state) => PantryScreen(
              initialFilter: state.uri.queryParameters['filter'],
            ),
          ),
          GoRoute(
            path: '/recipes',
            builder: (context, state) => const RecipesScreen(),
          ),
          GoRoute(
            path: '/my-recipes',
            builder: (context, state) => const MyRecipesScreen(),
          ),
          GoRoute(
            path: '/shopping-list',
            builder: (context, state) => const ShoppingListScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/add-item',
        builder: (context, state) => AddItemScreen(
          initialName: state.uri.queryParameters['name'],
          initialBarcode: state.uri.queryParameters['barcode'],
        ),
      ),
      GoRoute(
        path: '/edit-item/:id',
        builder: (context, state) =>
            AddItemScreen(itemId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/scan',
        builder: (context, state) => const ScanBarcodeScreen(),
      ),
      GoRoute(
        path: '/item-detail/:id',
        builder: (context, state) =>
            ItemDetailScreen(itemId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/recipe-detail/:id',
        builder: (context, state) =>
            RecipeDetailScreen(recipeId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );

  ref.listen(authStateProvider, (_, _) => router.refresh());
  ref.listen(offlineGuestModeProvider, (_, _) => router.refresh());

  unawaited(
    notificationService
        .initialize(
          onOpenExpiringSoon: () => router.go('/pantry?filter=expiring-soon'),
        )
        .catchError((Object error, StackTrace stackTrace) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stackTrace,
              library: 'expiry notification initialization',
            ),
          );
        }),
  );
  return router;
});

class MainNavShell extends StatelessWidget {
  final String location;
  final Widget child;

  const MainNavShell({super.key, required this.location, required this.child});

  int _currentIndex() {
    if (location.startsWith('/pantry')) return 1;
    if (location.startsWith('/recipes') || location.startsWith('/my-recipes')) {
      return 2;
    }
    if (location.startsWith('/shopping-list')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex(),
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/home');
              break;
            case 1:
              context.go('/pantry');
              break;
            case 2:
              context.go('/recipes');
              break;
            case 3:
              context.go('/shopping-list');
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.kitchen_outlined),
            selectedIcon: Icon(Icons.kitchen),
            label: 'Pantry',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: 'Recipes',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'List',
          ),
        ],
      ),
    );
  }
}
