import 'package:material_ui/material_ui.dart';

import '../data/sample_data.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../utils/product_filter.dart';

/// Holds the user's selected catalog filter and sort settings.
class ProductFilterState {
  const ProductFilterState({
    required this.categoryId,
    required this.priceRange,
    required this.sortOption,
  });

  final String categoryId;
  final RangeValues priceRange;
  final ProductSortOption sortOption;
}

/// Opens a modal bottom sheet for filtering products by category, price range,
/// and sort order.
Future<ProductFilterState?> showProductFilterSheet({
  required BuildContext context,
  required String selectedCategoryId,
  required RangeValues selectedPriceRange,
  required double minCatalogPrice,
  required double maxCatalogPrice,
  required ProductSortOption selectedSortOption,
}) {
  return showModalBottomSheet<ProductFilterState>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ProductFilterSheet(
      selectedCategoryId: selectedCategoryId,
      selectedPriceRange: selectedPriceRange,
      minCatalogPrice: minCatalogPrice,
      maxCatalogPrice: maxCatalogPrice,
      selectedSortOption: selectedSortOption,
    ),
  );
}

class _ProductFilterSheet extends StatefulWidget {
  const _ProductFilterSheet({
    required this.selectedCategoryId,
    required this.selectedPriceRange,
    required this.minCatalogPrice,
    required this.maxCatalogPrice,
    required this.selectedSortOption,
  });

  final String selectedCategoryId;
  final RangeValues selectedPriceRange;
  final double minCatalogPrice;
  final double maxCatalogPrice;
  final ProductSortOption selectedSortOption;

  @override
  State<_ProductFilterSheet> createState() => _ProductFilterSheetState();
}

class _ProductFilterSheetState extends State<_ProductFilterSheet> {
  late String _categoryId;
  late RangeValues _priceRange;
  late ProductSortOption _sortOption;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.selectedCategoryId;
    _priceRange = widget.selectedPriceRange;
    _sortOption = widget.selectedSortOption;
  }

  void _resetAll() {
    setState(() {
      _categoryId = 'all';
      _priceRange = RangeValues(widget.minCatalogPrice, widget.maxCatalogPrice);
      _sortOption = ProductSortOption.featured;
    });
  }

  @override
  Widget build(BuildContext context) {
    final matchingCount = ProductFilter.apply(
      products: SampleData.products,
      categoryId: _categoryId,
      minPrice: _priceRange.start,
      maxPrice: _priceRange.end,
      sortOption: _sortOption,
    ).length;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Filter & Sort',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: _resetAll,
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primaryBlue,
                  ),
                  child: const Text(
                    'Reset',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Category chips.
            const Text(
              'Category',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: SampleData.categories.map((category) {
                final selected = _categoryId == category.id;
                return ChoiceChip(
                  label: Text(category.name),
                  selected: selected,
                  selectedColor: AppTheme.primaryBlue,
                  backgroundColor: AppTheme.softBlue,
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppTheme.deepBlue,
                  ),
                  side: BorderSide.none,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _categoryId = category.id),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Price range slider.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Price Range',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  '${formatPrice(_priceRange.start)} – ${formatPrice(_priceRange.end)}',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppTheme.primaryBlue,
                inactiveTrackColor: AppTheme.softBlue,
                thumbColor: AppTheme.primaryBlue,
                overlayColor: AppTheme.primaryBlue.withValues(alpha: 0.14),
              ),
              child: RangeSlider(
                values: _priceRange,
                min: widget.minCatalogPrice,
                max: widget.maxCatalogPrice,
                divisions: 10,
                labels: RangeLabels(
                  formatPrice(_priceRange.start),
                  formatPrice(_priceRange.end),
                ),
                onChanged: (values) => setState(() => _priceRange = values),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatPrice(widget.minCatalogPrice),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
                Text(
                  formatPrice(widget.maxCatalogPrice),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Sort options.
            const Text(
              'Sort By',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ProductSortOption.values.map((option) {
                final selected = _sortOption == option;
                return ChoiceChip(
                  label: Text(option.label),
                  selected: selected,
                  selectedColor: AppTheme.primaryBlue,
                  backgroundColor: AppTheme.softBlue,
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppTheme.deepBlue,
                  ),
                  side: BorderSide.none,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _sortOption = option),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),

            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).pop(
                    ProductFilterState(
                      categoryId: _categoryId,
                      priceRange: _priceRange,
                      sortOption: _sortOption,
                    ),
                  );
                },
                child: Text(
                  matchingCount == 1
                      ? 'Show 1 Product'
                      : 'Show $matchingCount Products',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
