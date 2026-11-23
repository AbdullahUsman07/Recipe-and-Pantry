
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:recipe_pantry/presentation/screens/home_screen.dart';


import '../presentation/screens/recipe_detail_screen.dart';


final GoRouter appRouter = GoRouter(

  routes: [
  GoRoute(path: '/',
  builder: (context,state) => const HomeScreen()),
  GoRoute(path: '/recipe',
  builder: (context, state) => const RecipeDetailScreen())

]);



class MainNavShell extends StatelessWidget {
  final String location;
  final Widget child;

  const MainNavShell({
    super.key,
    required this.location,
    required this.child,
  });

  int _currentIndex() {
    if (location.startsWith('/pantry')) return 1;
    if (location.startsWith('/recipes')) return 2;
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