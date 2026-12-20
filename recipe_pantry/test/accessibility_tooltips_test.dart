import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_pantry/presentation/screens/add_item_screen.dart';

void main() {
  testWidgets('Add item icon controls expose accessibility tooltips', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AddItemScreen()),
      ),
    );

    expect(find.byTooltip('Close add item'), findsOneWidget);
    expect(find.byTooltip('Decrease quantity'), findsOneWidget);
    expect(find.byTooltip('Increase quantity'), findsOneWidget);
  });
}
