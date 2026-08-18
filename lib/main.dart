import 'package:firebase_core/firebase_core.dart';
import 'package:shopverse/firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/screens/auth/splash_screen.dart';
import 'package:shopverse/screens/auth/login_screen.dart';
import 'package:shopverse/screens/core/main_screen.dart';
import 'package:shopverse/providers/recent_provider.dart';
import 'package:shopverse/providers/cart_provider.dart';
import 'package:shopverse/providers/wishlist_provider.dart';
import 'package:shopverse/providers/auth_provider.dart';
import 'package:shopverse/providers/location_provider.dart';
import 'package:shopverse/providers/order_provider.dart';
import 'package:shopverse/providers/wallet_provider.dart';
import 'package:shopverse/providers/admin_provider.dart';
import 'package:shopverse/providers/product_provider.dart';
import 'package:shopverse/providers/category_provider.dart';
import 'package:shopverse/providers/user_provider.dart';
import 'package:shopverse/providers/notification_provider.dart';
import 'package:shopverse/providers/theme_provider.dart';
import 'package:shopverse/providers/compare_provider.dart';
import 'package:shopverse/providers/review_provider.dart';
import 'package:shopverse/providers/coupon_provider.dart';
import 'package:shopverse/providers/feed_provider.dart';
import 'package:shopverse/providers/seller_provider.dart';
import 'package:shopverse/core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('Firebase initialized successfully');
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => CompareProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => RecentProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
        ChangeNotifierProvider(create: (_) => CouponProvider()),
        ChangeNotifierProvider(create: (_) => FeedProvider()),
        ChangeNotifierProvider(create: (_) => SellerProvider()),
      ],
      child: const ShopVerseApp(),
    ),
  );
}

class ShopVerseApp extends StatefulWidget {
  const ShopVerseApp({super.key});

  @override
  State<ShopVerseApp> createState() => _ShopVerseAppState();
}

class _ShopVerseAppState extends State<ShopVerseApp> {
  bool _splashDone = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return MaterialApp(
          title: 'ShopVerse',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          home: _splashDone ? _buildHome() : _buildSplash(),
        );
      },
    );
  }

  Widget _buildSplash() {
    return SplashScreen(
      onDone: () {
        if (mounted) setState(() => _splashDone = true);
      },
    );
  }

  Widget _buildHome() {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (!auth.isAuthenticated) return const LoginScreen();

        // Wire OrderProvider stream to role on each auth change
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final orderProv = context.read<OrderProvider>();
          final role = auth.user?.role ?? 'customer';
          if (role == 'admin') {
            orderProv.listenAsAdmin();
          } else if (role == 'delivery') {
            orderProv.listenAsDelivery();
          } else if (role == 'seller') {
            orderProv.listenAsSeller(auth.user!.uid);
          } else {
            orderProv.listenAsUser(auth.user!.uid);
          }
        });

        return const MainScreen();
      },
    );
  }
}
