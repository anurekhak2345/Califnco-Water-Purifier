import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/data/sample_data.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/utils/product_filter.dart';

Future<void> _tapCategoriesTab(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Categories'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('ProductFilter unit tests', () {
    test('filters products across RO, UV, UF, and RO+UV categories', () {
      expect(
        ProductFilter.apply(products: SampleData.products, categoryId: 'all'),
        hasLength(SampleData.products.length),
      );
      expect(
        ProductFilter.apply(products: SampleData.products, categoryId: 'ro')
            .length,
        5,
      );
      expect(
        ProductFilter.apply(products: SampleData.products, categoryId: 'uv')
            .length,
        3,
      );
      expect(
        ProductFilter.apply(products: SampleData.products, categoryId: 'uf')
            .map((p) => p.id),
        contains('cal-aquapro'),
      );
      expect(
        ProductFilter.apply(products: SampleData.products, categoryId: 'ro_uv')
            .length,
        3,
      );
    });

    test('filters by price range and sorts low-to-high and high-to-low', () {
      final lowToHigh = ProductFilter.apply(
        products: SampleData.products,
        minPrice: 100,
        maxPrice: 350,
        sortOption: ProductSortOption.priceLowToHigh,
      );
      expect(lowToHigh.map((p) => p.price).toList(), [199, 299, 349]);

      final highToLow = ProductFilter.apply(
        products: SampleData.products,
        minPrice: 100,
        maxPrice: 350,
        sortOption: ProductSortOption.priceHighToLow,
      );
      expect(highToLow.map((p) => p.price).toList(), [349, 299, 199]);
    });

    test('searches by name and keywords case-insensitively', () {
      final byKeyword = ProductFilter.apply(
        products: SampleData.products,
        query: 'borewell',
      );
      expect(byKeyword.map((p) => p.id), ['cal-aquapro']);

      final byEmpty = ProductFilter.apply(
        products: SampleData.products,
        query: 'nonexistent-purifier-xyz',
      );
      expect(byEmpty, isEmpty);
    });
  });

  group('Stage 3 widget tests', () {
    testWidgets('Categories tab filters by RO/UV/UF, searches, and resets', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const CalifncoApp());
      await _tapCategoriesTab(tester);

      expect(find.text('Browse Catalog'), findsOneWidget);
      expect(find.text('6 products found'), findsOneWidget);

      // Select UF category inside the horizontal list.
      await tester.tap(find.text('UF'));
      await tester.pumpAndSettle();
      expect(find.text('1 product found'), findsOneWidget);
      expect(find.text('Califnco AquaPro RO+UV'), findsOneWidget);

      // Clear category filter via removable chip.
      await tester.tap(find.text('Clear all'));
      await tester.pumpAndSettle();
      expect(find.text('6 products found'), findsOneWidget);

      // Search with no matches displays friendly empty state.
      await tester.enterText(
        find.byType(TextField),
        'zz-no-match',
      );
      await tester.pumpAndSettle();
      expect(find.text('No matching purifiers found'), findsOneWidget);

      // Reset filters restores all products.
      final resetButton = find.widgetWithText(FilledButton, 'Reset Filters');
      await tester.ensureVisible(resetButton);
      await tester.pumpAndSettle();
      await tester.tap(resetButton);
      await tester.pumpAndSettle();
      expect(find.text('6 products found'), findsOneWidget);
    });

    testWidgets('Sort menu and Filter sheet apply price sorting and filters', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const CalifncoApp());
      await _tapCategoriesTab(tester);

      // Open Sort popup and select Price: Low to High.
      await tester.tap(find.text('Sort'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Price: Low to High'));
      await tester.pumpAndSettle();
      expect(find.text('Price: Low to High'), findsOneWidget);

      // First visible product should be the lowest-priced item ($59 Filter Kit).
      expect(find.text('Califnco Annual Filter Kit'), findsOneWidget);

      // Open Filter bottom sheet and choose Copper category.
      await tester.tap(find.text('Filter (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Filter & Sort'), findsOneWidget);
      expect(find.text('Price Range'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Copper'));
      await tester.pumpAndSettle();
      expect(find.text('Show 1 Product'), findsOneWidget);

      await tester.tap(find.text('Show 1 Product'));
      await tester.pumpAndSettle();
      expect(find.text('1 product found'), findsOneWidget);
      expect(find.text('Califnco HydroPure Copper'), findsOneWidget);
    });

    testWidgets('Product details screen opens and adds item to Cart', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const CalifncoApp());
      await _tapCategoriesTab(tester);

      final aquaProTitle = find.text('Califnco AquaPro RO+UV');
      await tester.ensureVisible(aquaProTitle);
      await tester.pumpAndSettle();
      await tester.tap(aquaProTitle);
      await tester.pumpAndSettle();

      expect(find.text('Product Details'), findsOneWidget);
      expect(find.text('Description'), findsOneWidget);
      expect(find.text('Key Features'), findsOneWidget);
      expect(find.text('Specifications'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Add to Cart'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Go to cart'));
      await tester.pumpAndSettle();

      expect(find.text('Estimated Subtotal'), findsOneWidget);
      expect(find.text('Califnco AquaPro RO+UV'), findsWidgets);
    });

    testWidgets('AppBar search finds keyword matches and shows empty state', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const CalifncoApp());
      await tester.tap(find.byTooltip('Search purifiers'));
      await tester.pumpAndSettle();

      // Search by keyword not in product title.
      await tester.enterText(find.byType(TextField), 'borewell');
      await tester.pumpAndSettle();
      expect(find.text('Califnco AquaPro RO+UV'), findsOneWidget);

      // Search with no matches shows friendly empty state.
      await tester.enterText(find.byType(TextField), 'quantum-water-999');
      await tester.pumpAndSettle();
      expect(find.text('No purifiers matched your search.'), findsOneWidget);
    });

    testWidgets('Categories and Product Details lay out cleanly on 360x800 phone', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const CalifncoApp());
      await _tapCategoriesTab(tester);
      expect(tester.takeException(), isNull);

      final aquaProTitle = find.text('Califnco AquaPro RO+UV');
      await tester.ensureVisible(aquaProTitle);
      await tester.pumpAndSettle();
      await tester.tap(aquaProTitle);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
