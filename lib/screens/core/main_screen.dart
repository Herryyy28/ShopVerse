import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/screens/shop/home_screen.dart';
import 'package:shopverse/screens/shop/search_screen.dart';
import 'package:shopverse/screens/shop/shoppable_feed_screen.dart';
import 'package:shopverse/screens/profile/profile_screen.dart';
import 'package:shopverse/providers/cart_provider.dart';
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

  final List<Widget> _screens = [
    const HomeScreen(),
    const SearchScreen(),
    const ShoppableFeedScreen(),
    const ProfileScreen(),
  ];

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
  }

  @override
  void dispose() {
    _cartStripController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: const CartDrawer(),
      body: Stack(
        children: [
          CupertinoTabScaffold(
            tabBar: CupertinoTabBar(
              backgroundColor: isDark 
                  ? AppColors.darkSurface.withOpacity(0.85) 
                  : Colors.white.withOpacity(0.85),
              activeColor: AppColors.primary,
              inactiveColor: isDark ? const Color(0xFF8E8E93) : const Color(0xFF8E8E93),
              border: Border(
                top: BorderSide(
                  color: isDark ? const Color(0xFF38383A) : const Color(0xFFC6C6C8),
                  width: 0.5,
                ),
              ),
              items: const [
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
              ],
              onTap: (index) {
                HapticFeedback.selectionClick();
              },
            ),
            tabBuilder: (context, index) {
              return CupertinoTabView(
                builder: (context) {
                  return _screens[index];
                },
              );
            },
          ),
          _buildFloatingCartStrip(context),
        ],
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
          bottom: 100, // Above the CupertinoTabBar (which is roughly 50-80px depending on safe area)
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
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white.withOpacity(0.2), width: 0.5),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.3),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                const Icon(CupertinoIcons.bag, color: Colors.white, size: 22),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${cart.itemCount} ${cart.itemCount == 1 ? "item" : "items"}',
                                        style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
                                      ),
                                      Text(
                                        '₹${cart.totalAmount.toInt()}',
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Row(
                                    children: [
                                      Text('View', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                                      SizedBox(width: 4),
                                      Icon(CupertinoIcons.chevron_right, color: Colors.white, size: 12),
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
