import '../models/product.dart';

/// Available sorting modes for the Califnco product catalog.
enum ProductSortOption {
  featured('Featured'),
  priceLowToHigh('Price: Low to High'),
  priceHighToLow('Price: High to Low');

  const ProductSortOption(this.label);

  final String label;
}

/// Pure helper that filters and sorts products by category, search query,
/// price range, and sort option.
class ProductFilter {
  static List<Product> apply({
    required List<Product> products,
    String categoryId = 'all',
    String query = '',
    double? minPrice,
    double? maxPrice,
    ProductSortOption sortOption = ProductSortOption.featured,
  }) {
    final filtered = products.where((product) {
      if (!product.matchesCategory(categoryId)) return false;
      if (!product.matchesQuery(query)) return false;
      if (minPrice != null && product.price < minPrice) return false;
      if (maxPrice != null && product.price > maxPrice) return false;
      return true;
    }).toList();

    switch (sortOption) {
      case ProductSortOption.featured:
        break;
      case ProductSortOption.priceLowToHigh:
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ProductSortOption.priceHighToLow:
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
    }

    return filtered;
  }
}
