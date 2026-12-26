import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../screens/product_detail_screen.dart';
import '../theme/app_theme.dart';

/// Built-in AppBar search screen for filtering the Califnco product catalog.
class ProductSearchDelegate extends SearchDelegate<Product?> {
  ProductSearchDelegate({
    required this.products,
    required this.onAddToCart,
    this.onViewCart,
  }) : super(searchFieldLabel: 'Search water purifiers...');

  final List<Product> products;
  final void Function(Product product) onAddToCart;
  final VoidCallback? onViewCart;

  static const List<String> _quickTerms = [
    'RO',
    'UV',
    'UF',
    'Copper',
    'Alkaline',
    'Countertop',
    'Filter',
  ];

  @override
  List<Widget>? buildActions(BuildContext context) {
    if (query.isEmpty) return null;
    return [
      IconButton(
        tooltip: 'Clear search',
        icon: const Icon(Icons.close_rounded),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      tooltip: 'Back',
      icon: const Icon(Icons.arrow_back_rounded),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _buildList(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildList(context);

  Widget _buildList(BuildContext context) {
    final matches =
        products.where((p) => p.matchesQuery(query)).toList();

    if (matches.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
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
              const SizedBox(height: 14),
              const Text(
                'No purifiers matched your search.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Try searching by technology or keyword below:',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _quickTerms
                    .map(
                      (term) => ActionChip(
                        label: Text(
                          term,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.deepBlue,
                          ),
                        ),
                        backgroundColor: AppTheme.softBlue,
                        side: BorderSide.none,
                        onPressed: () {
                          query = term;
                          showResults(context);
                        },
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: matches.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final product = matches[index];
        return Material(
          color: AppTheme.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppTheme.border),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 56,
                height: 56,
                color: AppTheme.imageTint,
                child: Image.asset(
                  product.imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.water_drop_rounded,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ),
            ),
            title: Text(
              product.name,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            subtitle: Text(
              '${product.subtitle} • ${formatPrice(product.price)}',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12.5,
              ),
            ),
            trailing: IconButton(
              tooltip: 'Add to cart',
              icon: const Icon(
                Icons.add_shopping_cart_rounded,
                color: AppTheme.primaryBlue,
              ),
              onPressed: () => onAddToCart(product),
            ),
            onTap: () {
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => ProductDetailScreen(
                    product: product,
                    onAddToCart: () => onAddToCart(product),
                    onViewCart: onViewCart == null
                        ? null
                        : () {
                            close(context, null);
                            onViewCart!();
                          },
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
