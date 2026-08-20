import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/screens/shop/home_screen.dart';
import 'package:shopverse/screens/shop/search_screen.dart';
import 'package:shopverse/screens/shop/shoppable_feed_screen.dart';
import 'package:shopverse/screens/profile/profile_screen.dart';
import 'package:shopverse/screens/admin/admin_dashboard.dart';
import 'package:shopverse/screens/admin/admin_orders_screen.dart';
import 'package:shopverse/screens/admin/manage_products_screen.dart';
import 'package:shopverse/screens/seller/seller_dashboard.dart';
import 'package:shopverse/screens/seller/seller_orders_screen.dart';
import 'package:shopverse/screens/seller/seller_products_screen.dart';
import 'package:shopverse/screens/delivery/delivery_screen.dart';
import 'package:shopverse/providers/cart_provider.dart';
import 'package:shopverse/providers/auth_provider.dart';
import 'package:shopverse/providers/order_provider.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/widgets/cart_drawer.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _cartStripController;
  late Animation<double> _cartStripAnim;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _cartStripController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _cartStripAnim = CurvedAnimation(
      parent: _cartStripController,
      curve: Curves.easeOutBack,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      final orderProv = context.read<OrderProvider>();
      final role = auth.user?.role ?? 'customer';
      if (role == 'admin') {
        orderProv.listenAsAdmin();
      } else if (role == 'delivery') {
        orderProv.listenAsDelivery();
      } else if (role == 'seller') {
        if (auth.user != null) orderProv.listenAsSeller(auth.user!.uid);
      } else {
        if (auth.user != null) orderProv.listenAsUser(auth.user!.uid);
      }
    });
  }

  @override
  void dispose() {
    _cartStripController.dispose();
    super.dispose();
  }

  // ── Role-based tab configs ─────────────────────────────────────────────────

  List<Widget> _screensForRole(String role) {
    switch (role) {
      case 'admin':
        return [
          const AdminDashboard(),
          const AdminOrdersScreen(),
          const AdminProductsScreen(),
          const ProfileScreen(),
        ];
      case 'delivery':
        return [const DeliveryScreen(), const ProfileScreen()];
      case 'seller':
        return const [
          SellerDashboard(),
          SellerProductsScreen(),
          SellerOrdersScreen(),
          ProfileScreen(),
        ];
      default: // customer
        return [
          const HomeScreen(),
          const SearchScreen(),
          const ShoppableFeedScreen(),
          const ProfileScreen(),
        ];
    }
  }

  List<BottomNavigationBarItem> _tabsForRole(String role) {
    switch (role) {
      case 'admin':
        return const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.chart_bar),
            activeIcon: Icon(CupertinoIcons.chart_bar_fill),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.doc_text),
            activeIcon: Icon(CupertinoIcons.doc_text_fill),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.bag),
            activeIcon: Icon(CupertinoIcons.bag_fill),
            label: 'Products',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.person),
            activeIcon: Icon(CupertinoIcons.person_fill),
            label: 'Profile',
          ),
        ];
      case 'delivery':
        return const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.car),
            activeIcon: Icon(CupertinoIcons.car_fill),
            label: 'Deliveries',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.person),
            activeIcon: Icon(CupertinoIcons.person_fill),
            label: 'Profile',
          ),
        ];
      case 'seller':
        return const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.chart_bar_square),
            activeIcon: Icon(CupertinoIcons.chart_bar_square_fill),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.cube_box),
            activeIcon: Icon(CupertinoIcons.cube_box_fill),
            label: 'Products',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.doc_text),
            activeIcon: Icon(CupertinoIcons.doc_text_fill),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.person),
            activeIcon: Icon(CupertinoIcons.person_fill),
            label: 'Profile',
          ),
        ];
      default:
        return const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.house),
            activeIcon: Icon(CupertinoIcons.house_fill),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.search),
            activeIcon: Icon(CupertinoIcons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.play_rectangle),
            activeIcon: Icon(CupertinoIcons.play_rectangle_fill),
            label: 'ShopTok',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.person),
            activeIcon: Icon(CupertinoIcons.person_fill),
            label: 'Profile',
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();
    final role = auth.user?.role ?? 'customer';
    final screens = _screensForRole(role);
    final tabs = _tabsForRole(role);

    // Reset index if tab count changed (e.g. role switch)
    if (_currentIndex >= screens.length) _currentIndex = 0;

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: role == 'customer' ? const CartDrawer() : null,
      body: Stack(
        children: [
          // Main indexed body
          IndexedStack(index: _currentIndex, children: screens),
          // Floating cart strip (customers only)
          if (role == 'customer') _buildFloatingCartStrip(context),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkSurface.withValues(alpha: 0.95)
              : Colors.white.withValues(alpha: 0.95),
          border: Border(
            top: BorderSide(
              color: isDark ? const Color(0xFF38383A) : const Color(0xFFC6C6C8),
              width: 0.5,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              HapticFeedback.selectionClick();
              setState(() => _currentIndex = index);
            },
            backgroundColor: Colors.transparent,
            elevation: 0,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: isDark
                ? const Color(0xFF8E8E93)
                : const Color(0xFF8E8E93),
            selectedLabelStyle: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(fontSize: 10),
            items: tabs,
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingCartStrip(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, _) {
        final hasItems = cart.itemCount > 0;
        if (hasItems) {
          _cartStripController.forward();
        } else {
          _cartStripController.reverse();
        }

        return Positioned(
          bottom: 16,
          left: 16,
          right: 16,
          child: ScaleTransition(
            scale: _cartStripAnim,
            child: FadeTransition(
              opacity: _cartStripAnim,
              child: hasItems
                  ? GestureDetector(
                      onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                                width: 0.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.3,
                                  ),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  CupertinoIcons.bag,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${cart.itemCount} ${cart.itemCount == 1 ? "item" : "items"}',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        '₹${cart.totalAmount.toInt()}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Row(
                                    children: [
                                      Text(
                                        'View',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
                                        CupertinoIcons.chevron_right,
                                        color: Colors.white,
                                        size: 12,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }
}
