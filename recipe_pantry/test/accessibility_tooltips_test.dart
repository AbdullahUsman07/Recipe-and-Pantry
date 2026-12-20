import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_pantry/presentation/screens/add_item_screen.dart';
import 'package:recipe_pantry/presentation/widgets/primary_button.dart';
import 'package:recipe_pantry/presentation/widgets/shared_components.dart';

void main() {
  testWidgets('Add item icon controls expose accessibility tooltips', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AddItemScreen())),
    );

    expect(find.byTooltip('Close add item'), findsOneWidget);
    expect(find.byTooltip('Decrease quantity'), findsOneWidget);
    expect(find.byTooltip('Increase quantity'), findsOneWidget);
  });

  testWidgets('Add item supports quantity, chips, zones, and no expiry', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AddItemScreen())),
    );

    await tester.enterText(find.byType(TextFormField).first, 'Milk');
    await tester.tap(find.text('Chicken'));
    await tester.pump();
    expect(find.text('Chicken'), findsWidgets);

    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.text('Pantry'));
    await tester.pump();
    await tester.tap(find.text('This item does not expire'));
    await tester.pump();
    expect(find.byType(CheckboxListTile), findsOneWidget);
  });

  testWidgets('shared widgets render titles, chips, and buttons', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              SectionTitle(
                title: 'Section',
                actionLabel: 'Action',
                onAction: () {},
              ),
              ImagePlaceholder(icon: Icons.kitchen, badgeText: 'Badge'),
              PrimaryButton(
                label: 'Outlined',
                onPressed: null,
                isOutlined: true,
              ),
              PrimaryButton(
                label: 'With icon',
                onPressed: null,
                icon: Icons.check,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Section'), findsOneWidget);
    expect(find.text('Action'), findsOneWidget);
    expect(find.text('Badge'), findsOneWidget);
    expect(find.text('Outlined'), findsOneWidget);
    expect(find.text('With icon'), findsOneWidget);
  });
}
