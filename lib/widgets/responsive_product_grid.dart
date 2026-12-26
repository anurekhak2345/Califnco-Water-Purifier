import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import 'product_card.dart';

/// Shared responsive product grid sliver used by both Home and Categories.
///
/// Adapts automatically:
/// - Phones (< 600px): 2 columns
/// - Tablets (600–899px): 3 columns
/// - Wide screens (900px+): 4 columns
class SliverResponsiveProductGrid extends StatelessWidget {
  const SliverResponsiveProductGrid({
    super.key,
    required this.products,
    required this.onProductTap,
    required this.onAddToCart,
    this.padding = const EdgeInsets.fromLTRB(16, 0, 16, 28),
  });

  final List<Product> products;
  final void Function(Product product) onProductTap;
  final void Function(Product product) onAddToCart;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: padding,
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.crossAxisExtent;
          final crossAxisCount = width >= 900
              ? 4
              : width >= 600
                  ? 3
                  : 2;
          final childAspectRatio = width < 380 ? 0.60 : 0.65;

          return SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: childAspectRatio,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return ProductCard(
                product: product,
                onTap: () => onProductTap(product),
                onAddToCart: () => onAddToCart(product),
              );
            },
          );
        },
      ),
    );
  }
}
