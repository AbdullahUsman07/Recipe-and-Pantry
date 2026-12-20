import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_pantry/app/theme.dart';
import 'package:recipe_pantry/presentation/screens/auth_screen.dart';
import 'package:recipe_pantry/presentation/screens/welcome_screen.dart';

void main() {
  testWidgets('Welcome screen renders primary actions', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: WelcomeScreen())),
    );

    expect(find.text('Recipe & Pantry'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);
    expect(find.text('Sign in / Register'), findsOneWidget);
  });

  testWidgets('Auth screen switches to register and toggles password', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AuthScreen())),
    );

    await tester.tap(find.text('Register'));
    await tester.pump();
    expect(find.text('USERNAME'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  test('light and dark themes configure Material 3', () {
    expect(appLightTheme.useMaterial3, isTrue);
    expect(appDarkTheme.useMaterial3, isTrue);
    expect(appLightTheme.inputDecorationTheme.filled, isTrue);
    expect(appDarkTheme.inputDecorationTheme.filled, isTrue);
  });
}
