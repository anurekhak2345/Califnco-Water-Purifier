import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('Califnco home screen renders core sections and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalifncoApp());

    // Brand name & app bar actions.
    expect(find.text('Califnco'), findsOneWidget);
    expect(find.byTooltip('Search purifiers'), findsOneWidget);
    expect(find.byTooltip('Shopping cart'), findsOneWidget);

    // Welcome banner & sections.
    expect(find.text('Pure Water,\nHealthier Life.'), findsOneWidget);
    expect(find.text('Shop Now'), findsOneWidget);
    expect(find.text('Categories'), findsWidgets);

    // Bottom navigation destinations (all 5).
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('Home screen lays out cleanly on a 360x800 Android phone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const CalifncoApp());
    await tester.pumpAndSettle();

    // Scroll down to render the featured product cards and check for overflow.
    final verticalScroll = find.byType(Scrollable).first;
    await tester.drag(verticalScroll, const Offset(0, -450));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Califnco AquaPro RO+UV'), findsOneWidget);
  });

  testWidgets('Adding a featured product updates the Cart tab', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalifncoApp());

    // Scroll down until the featured product cards are clearly above the nav bar.
    final verticalScroll = find.byType(Scrollable).first;
    await tester.drag(verticalScroll, const Offset(0, -650));
    await tester.pumpAndSettle();

    final addButtons = find.byIcon(Icons.add_shopping_cart_rounded);
    expect(addButtons, findsWidgets);
    await tester.tap(addButtons.first);
    await tester.pumpAndSettle();

    // Navigate to Cart tab and confirm item was added.
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();

    expect(find.text('Estimated Subtotal'), findsOneWidget);
    expect(find.text('Proceed to Checkout (Coming Soon)'), findsOneWidget);
  });
}
