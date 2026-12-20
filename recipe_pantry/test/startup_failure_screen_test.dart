import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:recipe_pantry/presentation/screens/startup_failure_screen.dart';

void main() {
  testWidgets('shows startup failure details instead of a blank page', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: StartupFailureScreen()),
    );

    expect(find.text('Recipe & Pantry could not start'), findsOneWidget);
    expect(
      find.text(
        'Firebase could not be initialized. Check the local Firebase '
        'configuration for this platform, then restart the app.',
      ),
      findsOneWidget,
    );
  });
}
