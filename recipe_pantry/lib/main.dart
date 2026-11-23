import 'package:flutter/material.dart';
import 'app/router.dart';
import 'app/theme.dart';

void main() => runApp(const RecipePantryApp());

class RecipePantryApp extends StatelessWidget {
  const RecipePantryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Recipe & Pantry',
      debugShowCheckedModeBanner: false,
      theme: appLightTheme,
      darkTheme: appDarkTheme,
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
      
    );
  }
}