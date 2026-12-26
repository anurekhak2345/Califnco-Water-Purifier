import 'package:material_ui/material_ui.dart';

import '../data/sample_data.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../utils/product_filter.dart';
import '../widgets/category_card.dart';
import '../widgets/product_filter_sheet.dart';
import '../widgets/responsive_product_grid.dart';
import 'product_detail_screen.dart';

/// Full product catalog tab featuring search, RO/UV/UF/RO+UV categories,
/// price-range filtering, price sorting, and a responsive product grid.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({
    super.key,
    required this.onAddToCart,
    required this.onViewCart,
  });

  final void Function(Product product) onAddToCart;
  final VoidCallback onViewCart;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final TextEditingController _searchController = TextEditingController();

  late final double _minCatalogPrice;
  late final double _maxCatalogPrice;

  String _selectedCategoryId = 'all';
  String _searchQuery = '';
  late RangeValues _priceRange;
  ProductSortOption _sortOption = ProductSortOption.featured;

  @override
  void initState() {
    super.initState();
    _minCatalogPrice = 0;
    _maxCatalogPrice = ((SampleData.maxPrice / 50).ceil() * 50).toDouble();
    _priceRange = RangeValues(_minCatalogPrice, _maxCatalogPrice);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasPriceFilter =>
      _priceRange.start > _minCatalogPrice ||
      _priceRange.end < _maxCatalogPrice;

  int get _activeFilterCount {
    var count = 0;
    if (_selectedCategoryId != 'all') count++;
    if (_hasPriceFilter) count++;
    if (_sortOption != ProductSortOption.featured) count++;
    return count;
  }

  void _resetAll() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedCategoryId = 'all';
      _priceRange = RangeValues(_minCatalogPrice, _maxCatalogPrice);
      _sortOption = ProductSortOption.featured;
    });
  }

  Future<void> _openFilterSheet() async {
    final result = await showProductFilterSheet(
      context: context,
      selectedCategoryId: _selectedCategoryId,
      selectedPriceRange: _priceRange,
      minCatalogPrice: _minCatalogPrice,
      maxCatalogPrice: _maxCatalogPrice,
      selectedSortOption: _sortOption,
    );
    if (result == null || !mounted) return;
    setState(() {
      _selectedCategoryId = result.categoryId;
      _priceRange = result.priceRange;
      _sortOption = result.sortOption;
    });
  }

  void _openProductDetails(Product product) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(
          product: product,
          onAddToCart: () => widget.onAddToCart(product),
          onViewCart: widget.onViewCart,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = ProductFilter.apply(
      products: SampleData.products,
      categoryId: _selectedCategoryId,
      query: _searchQuery,
      minPrice: _priceRange.start,
      maxPrice: _priceRange.end,
      sortOption: _sortOption,
    );

    final hasActiveChips =
        _searchQuery.trim().isNotEmpty ||
        _selectedCategoryId != 'all' ||
        _hasPriceFilter ||
        _sortOption != ProductSortOption.featured;

    return CustomScrollView(
      slivers: [
        // Header + inline search bar.
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          sliver: SliverList.list(
            children: [
              const Text(
                'Browse Catalog',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Filter by RO, UV, UF, RO+UV, price range, or keywords.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search purifiers, copper, RO, filters...',
                  hintStyle: TextStyle(
                    fontSize: 13.5,
                    color: AppTheme.textSecondary.withValues(alpha: 0.75),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppTheme.primaryBlue,
                    size: 22,
                  ),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear catalog search',
                          icon: const Icon(Icons.close_rounded, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        ),
                  filled: true,
                  fillColor: AppTheme.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppTheme.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppTheme.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppTheme.primaryBlue,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Horizontal category selector reusing CategoryCard.
        SliverToBoxAdapter(
          child: SizedBox(
            height: 88,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: SampleData.categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final category = SampleData.categories[index];
                return CategoryCard(
                  category: category,
                  isSelected: category.id == _selectedCategoryId,
                  onTap: () {
                    setState(() => _selectedCategoryId = category.id);
                  },
                );
              },
            ),
          ),
        ),

        // Results count + Sort + Filter toolbar.
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        results.length == 1
                            ? '1 product found'
                            : '${results.length} products found',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    // Sort dropdown menu.
                    PopupMenuButton<ProductSortOption>(
                      tooltip: 'Sort products',
                      initialValue: _sortOption,
                      onSelected: (option) {
                        setState(() => _sortOption = option);
                      },
                      itemBuilder: (_) => ProductSortOption.values
                          .map(
                            (option) => PopupMenuItem<ProductSortOption>(
                              value: option,
                              child: Row(
                                children: [
                                  Icon(
                                    option == _sortOption
                                        ? Icons.check_rounded
                                        : Icons.swap_vert_rounded,
                                    size: 18,
                                    color: option == _sortOption
                                        ? AppTheme.primaryBlue
                                        : AppTheme.textSecondary,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      option.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.swap_vert_rounded,
                              size: 17,
                              color: AppTheme.primaryBlue,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Sort',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Filter button with active badge count.
                    InkWell(
                      onTap: _openFilterSheet,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: _activeFilterCount > 0
                              ? AppTheme.primaryBlue
                              : AppTheme.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _activeFilterCount > 0
                                ? AppTheme.primaryBlue
                                : AppTheme.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.tune_rounded,
                              size: 17,
                              color: _activeFilterCount > 0
                                  ? Colors.white
                                  : AppTheme.primaryBlue,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _activeFilterCount > 0
                                  ? 'Filter ($_activeFilterCount)'
                                  : 'Filter',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _activeFilterCount > 0
                                    ? Colors.white
                                    : AppTheme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // Active removable filter chips.
                if (hasActiveChips) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (_selectedCategoryId != 'all')
                        _ActiveChip(
                          label: SampleData.categoryName(_selectedCategoryId),
                          onDeleted: () {
                            setState(() => _selectedCategoryId = 'all');
                          },
                        ),
                      if (_hasPriceFilter)
                        _ActiveChip(
                          label:
                              '${formatPrice(_priceRange.start)}–${formatPrice(_priceRange.end)}',
                          onDeleted: () {
                            setState(() {
                              _priceRange = RangeValues(
                                _minCatalogPrice,
                                _maxCatalogPrice,
                              );
                            });
                          },
                        ),
                      if (_sortOption != ProductSortOption.featured)
                        _ActiveChip(
                          label: _sortOption.label,
                          onDeleted: () {
                            setState(() => _sortOption = ProductSortOption.featured);
                          },
                        ),
                      TextButton(
                        onPressed: _resetAll,
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.primaryBlue,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Clear all',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),

        // Product grid or friendly empty state.
        if (results.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      color: AppTheme.softBlue,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.search_off_rounded,
                      size: 38,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No matching purifiers found',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Try another keyword, broaden your price range, or switch '
                    'categories to see more Califnco products.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppTheme.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _resetAll,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Reset Filters'),
                  ),
                ],
              ),
            ),
          )
        else
          SliverResponsiveProductGrid(
            products: results,
            onProductTap: _openProductDetails,
            onAddToCart: widget.onAddToCart,
          ),
      ],
    );
  }
}

class _ActiveChip extends StatelessWidget {
  const _ActiveChip({
    required this.label,
    required this.onDeleted,
  });

  final String label;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: AppTheme.deepBlue,
        ),
      ),
      backgroundColor: AppTheme.softBlue,
      deleteIconColor: AppTheme.primaryBlue,
      side: BorderSide.none,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      onDeleted: onDeleted,
    );
  }
}
