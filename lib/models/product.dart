import 'package:material_ui/material_ui.dart';

/// Represents a water purifier product category shown in the app.
class ProductCategory {
  const ProductCategory({
    required this.id,
    required this.name,
    required this.icon,
  });

  final String id;
  final String name;
  final IconData icon;
}

/// Represents a Califnco water purifier or accessory item.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.categoryId,
    required this.price,
    required this.originalPrice,
    required this.rating,
    required this.reviewCount,
    required this.imagePath,
    required this.capacity,
    required this.purificationStages,
    required this.warranty,
    required this.description,
    this.badge,
    this.tags = const [],
    this.keywords = const [],
    this.features = const [],
    this.specifications = const {},
  });

  final String id;
  final String name;
  final String subtitle;
  final String categoryId;
  final double price;
  final double originalPrice;
  final double rating;
  final int reviewCount;
  final String imagePath;
  final String capacity;
  final String purificationStages;
  final String warranty;
  final String description;
  final String? badge;

  /// Technology and collection tags (e.g. 'ro', 'uv', 'uf', 'ro_uv') so a
  /// multi-stage purifier can appear under each relevant category.
  final List<String> tags;

  /// Extra keywords used by product search.
  final List<String> keywords;

  /// Customer-facing highlights shown on the Product Details screen.
  final List<String> features;

  /// Key/value technical specifications shown on the Product Details screen.
  final Map<String, String> specifications;

  /// Returns true if the product has a discount applied.
  bool get hasDiscount => originalPrice > price;

  /// Calculates the discount percentage as a whole number.
  int get discountPercent =>
      hasDiscount ? (((originalPrice - price) / originalPrice) * 100).round() : 0;

  /// Calculates the dollar/currency savings when discounted.
  double get savingsAmount => hasDiscount ? (originalPrice - price) : 0;

  /// Returns true when this product belongs to [targetCategoryId].
  /// Passing `'all'` always returns true.
  bool matchesCategory(String targetCategoryId) {
    if (targetCategoryId == 'all') return true;
    return categoryId == targetCategoryId || tags.contains(targetCategoryId);
  }

  /// Returns true when this product matches a free-text search [query].
  bool matchesQuery(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;

    final terms = normalized.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
    final searchable = <String>[
      name,
      subtitle,
      description,
      purificationStages,
      capacity,
      warranty,
      categoryId.replaceAll('_', ' '),
      ...tags.map((t) => t.replaceAll('_', ' ')),
      ...keywords,
    ].join(' ').toLowerCase();

    return terms.every(searchable.contains);
  }

  /// Combines core and extra specifications into an ordered map for display.
  Map<String, String> get allSpecifications => {
        'Capacity': capacity,
        'Purification': purificationStages,
        'Warranty': warranty,
        ...specifications,
      };
}

/// Represents a product and quantity inside the in-memory shopping cart.
class CartItem {
  CartItem({required this.product, this.quantity = 1});

  final Product product;
  int quantity;

  double get lineTotal => product.price * quantity;
}

/// Formats a dollar/rupee price cleanly without needing an external package.
/// Change the symbol here if you prefer a different currency (e.g. '₹' or '$').
String formatPrice(double amount) {
  final whole = amount.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    final reversedIndex = whole.length - i;
    buffer.write(whole[i]);
    if (reversedIndex > 1 && reversedIndex % 3 == 1) {
      buffer.write(',');
    }
  }
  return '\$$buffer';
}
