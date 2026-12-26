import 'package:material_ui/material_ui.dart';

import '../data/sample_data.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../widgets/category_card.dart';
import '../widgets/promo_banner.dart';
import '../widgets/responsive_product_grid.dart';
import '../widgets/section_header.dart';
import 'product_detail_screen.dart';

/// Main Home screen for the Califnco water purifier shopping app.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onAddToCart,
    required this.onViewAllCategories,
    this.onViewCart,
  });

  final void Function(Product product) onAddToCart;
  final VoidCallback onViewAllCategories;
  final VoidCallback? onViewCart;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategoryId = 'all';

  @override
  Widget build(BuildContext context) {
    final visibleProducts = SampleData.productsForCategory(_selectedCategoryId);

    return RefreshIndicator(
      color: AppTheme.primaryBlue,
      onRefresh: () async {
        // Placeholder refresh for Stage 1 (resets category filter).
        await Future<void>.delayed(const Duration(milliseconds: 350));
        if (!mounted) return;
        setState(() => _selectedCategoryId = 'all');
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverList.list(
              children: [
                // Greeting line for a friendly e-commerce feel.
                const Text(
                  'Hello! Welcome to Califnco 👋',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Find the right purifier for your home',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 16),

                // Welcome promotion banner.
                PromoBanner(
                  onShopNow: () {
                    setState(() => _selectedCategoryId = 'all');
                  },
                ),
                const SizedBox(height: 20),

                // Trust highlights strip.
                const _TrustHighlightsRow(),
                const SizedBox(height: 22),

                // Categories section header.
                SectionHeader(
                  title: 'Categories',
                  actionLabel: 'See all',
                  onActionTap: widget.onViewAllCategories,
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),

          // Horizontal scrollable category cards.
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

          // Featured products heading.
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
            sliver: SliverToBoxAdapter(
              child: SectionHeader(
                title: _selectedCategoryId == 'all'
                    ? 'Featured Purifiers'
                    : '${_categoryLabel(_selectedCategoryId)} Purifiers',
                actionLabel: _selectedCategoryId == 'all' ? null : 'Show all',
                onActionTap: _selectedCategoryId == 'all'
                    ? null
                    : () => setState(() => _selectedCategoryId = 'all'),
              ),
            ),
          ),

          // Responsive product grid (2 columns on phones, more on tablets).
          SliverResponsiveProductGrid(
            products: visibleProducts,
            onAddToCart: widget.onAddToCart,
            onProductTap: (product) {
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => ProductDetailScreen(
                    product: product,
                    onAddToCart: () => widget.onAddToCart(product),
                    onViewCart: widget.onViewCart,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String _categoryLabel(String id) => SampleData.categoryName(id);
}

/// Compact row highlighting Califnco's key customer promises.
class _TrustHighlightsRow extends StatelessWidget {
  const _TrustHighlightsRow();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: const Row(
        children: [
          Expanded(
            child: _TrustItem(
              icon: Icons.build_circle_outlined,
              label: 'Free Install',
            ),
          ),
          _VerticalDivider(),
          Expanded(
            child: _TrustItem(
              icon: Icons.verified_user_outlined,
              label: '2-Yr Warranty',
            ),
          ),
          _VerticalDivider(),
          Expanded(
            child: _TrustItem(
              icon: Icons.support_agent_rounded,
              label: '24/7 Support',
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustItem extends StatelessWidget {
  const _TrustItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 18, color: AppTheme.primaryBlue),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.deepBlue,
            ),
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 22,
      color: AppTheme.border,
    );
  }
}
