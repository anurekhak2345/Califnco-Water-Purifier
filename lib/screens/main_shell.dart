import 'package:material_ui/material_ui.dart';

import '../data/sample_data.dart';
import '../models/product.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_logo.dart';
import '../widgets/product_search_delegate.dart';
import 'cart_screen.dart';
import 'categories_screen.dart';
import 'home_screen.dart';
import 'placeholder_tab_screen.dart';
import 'profile_screen.dart';

/// Root navigation shell containing the top AppBar, tab body,
/// and 5-item Bottom NavigationBar (Home, Categories, Cart, Orders, Profile).
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.authService});

  /// Optional auth service injection (useful for tests and Phase B Firebase).
  final AuthService? authService;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  // Simple in-memory cart state (no Firebase or payments yet).
  final List<CartItem> _cartItems = [];

  late final AuthService _authService;
  late final bool _ownsAuthService;

  @override
  void initState() {
    super.initState();
    _ownsAuthService = widget.authService == null;
    _authService = widget.authService ?? MockAuthService();
  }

  @override
  void dispose() {
    if (_ownsAuthService) {
      _authService.dispose();
    }
    super.dispose();
  }

  int get _totalCartCount =>
      _cartItems.fold(0, (sum, item) => sum + item.quantity);

  void _addToCart(Product product) {
    setState(() {
      final existingIndex =
          _cartItems.indexWhere((item) => item.product.id == product.id);
      if (existingIndex >= 0) {
        _cartItems[existingIndex].quantity++;
      } else {
        _cartItems.add(CartItem(product: product));
      }
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.name} added to cart'),
          action: SnackBarAction(
            label: 'VIEW',
            textColor: AppTheme.accentCyan,
            onPressed: () => setState(() => _currentIndex = 2),
          ),
        ),
      );
  }

  void _decrementCartItem(Product product) {
    setState(() {
      final index =
          _cartItems.indexWhere((item) => item.product.id == product.id);
      if (index < 0) return;
      if (_cartItems[index].quantity > 1) {
        _cartItems[index].quantity--;
      } else {
        _cartItems.removeAt(index);
      }
    });
  }

  void _openSearch() {
    showSearch<Product?>(
      context: context,
      delegate: ProductSearchDelegate(
        products: SampleData.products,
        onAddToCart: _addToCart,
        onViewCart: () => _goToTab(2),
      ),
    );
  }

  void _goToTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        onAddToCart: _addToCart,
        onViewAllCategories: () => _goToTab(1),
        onViewCart: () => _goToTab(2),
      ),
      CategoriesScreen(
        onAddToCart: _addToCart,
        onViewCart: () => _goToTab(2),
      ),
      CartScreen(
        items: _cartItems,
        onIncrement: _addToCart,
        onDecrement: _decrementCartItem,
        onBrowseHome: () => _goToTab(0),
      ),
      PlaceholderTabScreen(
        icon: Icons.receipt_long_rounded,
        title: 'My Orders',
        description:
            'Track your water purifier deliveries, installations, and service '
            'history once order management is connected.',
        onBackToHome: () => _goToTab(0),
      ),
      ProfileScreen(
        authService: _authService,
        onBrowseHome: () => _goToTab(0),
        onViewOrders: () => _goToTab(3),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const BrandLogo(),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: AppTheme.border),
        ),
        actions: [
          IconButton(
            tooltip: 'Search purifiers',
            onPressed: _openSearch,
            icon: const Icon(Icons.search_rounded, size: 25),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'Shopping cart',
              onPressed: () => _goToTab(2),
              icon: Badge.count(
                count: _totalCartCount,
                isLabelVisible: _totalCartCount > 0,
                backgroundColor: AppTheme.accentCyan,
                textColor: Colors.white,
                child: const Icon(Icons.shopping_cart_outlined, size: 24),
              ),
            ),
          ),
        ],
      ),
      // IndexedStack keeps each tab's scroll position & state alive when switching.
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.border)),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _goToTab,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Categories',
            ),
            NavigationDestination(
              icon: Badge.count(
                count: _totalCartCount,
                isLabelVisible: _totalCartCount > 0,
                backgroundColor: AppTheme.accentCyan,
                textColor: Colors.white,
                child: const Icon(Icons.shopping_cart_outlined),
              ),
              selectedIcon: Badge.count(
                count: _totalCartCount,
                isLabelVisible: _totalCartCount > 0,
                backgroundColor: AppTheme.accentCyan,
                textColor: Colors.white,
                child: const Icon(Icons.shopping_cart_rounded),
              ),
              label: 'Cart',
            ),
            const NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'Orders',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
