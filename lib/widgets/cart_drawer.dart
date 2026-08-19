import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:shopverse/providers/cart_provider.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_typography.dart';
import 'package:shopverse/screens/checkout/checkout_screen.dart';
import 'package:shopverse/widgets/premium_button.dart';

class CartDrawer extends StatelessWidget {
  const CartDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final cartProv = Provider.of<CartProvider>(context);
    final items = cartProv.items.values.toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Calculate Savings & Thresholds
    double totalOldPrice = 0;
    for (var item in items) {
      if (item.product.oldPrice > item.product.price) {
        totalOldPrice += item.product.oldPrice * item.quantity;
      } else {
        totalOldPrice += item.product.price * item.quantity;
      }
    }
    double savings = totalOldPrice - cartProv.totalAmount;

    const double freeDeliveryThreshold = 1500.0;
    double remainingForFreeDelivery =
        freeDeliveryThreshold - cartProv.totalAmount;
    double progress = (cartProv.totalAmount / freeDeliveryThreshold).clamp(
      0.0,
      1.0,
    );

    return Drawer(
      width: MediaQuery.of(context).size.width > 500
          ? 420
          : MediaQuery.of(context).size.width * 0.92,
      backgroundColor: isDark ? const Color(0xFF161622) : const Color(0xFFF8F9FA),
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  const Icon(
                    Icons.shopping_bag_outlined,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text('Shopping Bag', style: AppTypography.title2(isDark)),
                  const Spacer(),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurface2
                          : AppColors.surface2,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.close, size: 16),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),

            // Free Delivery Progress
            if (items.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                color: isDark ? AppColors.darkSurface2 : AppColors.surface2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          remainingForFreeDelivery <= 0
                              ? Icons.local_shipping
                              : Icons.local_shipping_outlined,
                          size: 16,
                          color: remainingForFreeDelivery <= 0
                              ? AppColors.success
                              : AppColors.textPrimary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          remainingForFreeDelivery <= 0
                              ? 'You have unlocked FREE Delivery!'
                              : 'Add ₹${remainingForFreeDelivery.toStringAsFixed(0)} more for FREE Delivery',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: remainingForFreeDelivery <= 0
                                ? AppColors.success
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: isDark
                            ? Colors.white12
                            : Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          remainingForFreeDelivery <= 0
                              ? AppColors.success
                              : AppColors.primary,
                        ),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),

            // Items List
            Expanded(
              child: items.isEmpty
                  ? _buildEmptyState(isDark)
                  : ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      children: [
                        ...items.map((item) {
                          return Container(
                            margin: const EdgeInsets.only(
                              bottom: 12,
                              left: 16,
                              right: 16,
                            ),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF1E1E2F)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                if (!isDark)
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  )
                              ],
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: CachedNetworkImage(
                                    imageUrl: item.product.imageUrl,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.product.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.body(
                                          isDark,
                                        ).copyWith(fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Text(
                                            '₹${item.product.price.toInt()}',
                                            style: const TextStyle(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          if (item.product.oldPrice >
                                              item.product.price) ...[
                                            const SizedBox(width: 4),
                                            Text(
                                              '₹${item.product.oldPrice.toInt()}',
                                              style: TextStyle(
                                                color: isDark
                                                    ? AppColors
                                                          .darkTextSecondary
                                                    : AppColors.textSecondary,
                                                decoration:
                                                    TextDecoration.lineThrough,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                // Quantity Adjusters
                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () => cartProv.removeSingleItem(
                                        item.product.id,
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? AppColors.darkSurface2
                                              : AppColors.surface2,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.remove,
                                          size: 14,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      '${item.quantity}',
                                      style: AppTypography.headline(isDark),
                                    ),
                                    const SizedBox(width: 12),
                                    GestureDetector(
                                      onTap: () =>
                                          cartProv.addItem(item.product),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? AppColors.darkSurface2
                                              : AppColors.surface2,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.add, size: 14),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),

                        const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          child: Text(
                            'Frequently Bought Together',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        _buildBoughtTogetherCarousel(),
                      ],
                    ),
            ),
            const Divider(height: 1),

            // Subtotal & Checkout Panel
            if (items.isNotEmpty)
              Container(
                color: isDark ? AppColors.darkSurface : AppColors.surface,
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    if (savings > 0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Savings:',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.success,
                              ),
                            ),
                            Text(
                              '-₹${savings.toInt()}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Bag Total:',
                          style: AppTypography.headline(isDark),
                        ),
                        Text(
                          '₹${cartProv.totalAmount.toInt()}',
                          style: AppTypography.title2(
                            isDark,
                          ).copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: PremiumButton(
                            text: 'CHECKOUT NOW',
                            onPressed: () {
                              Navigator.pop(context); // Close drawer
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CheckoutScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 64,
            color: isDark ? Colors.white24 : Colors.grey[300],
          ),
          const SizedBox(height: 16),
          const Text(
            'Bag is Empty',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
          ),
          const SizedBox(height: 4),
          const Text(
            'Add some products to see them here',
            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildBoughtTogetherCarousel() {
    // Mock recommendations
    final recommendations = [
      {
        'name': 'Gift Wrap',
        'price': 50,
        'img':
            'https://images.unsplash.com/photo-1549465220-1a8b9238cd48?w=300',
      },
      {
        'name': 'Screen Protector',
        'price': 199,
        'img':
            'https://images.unsplash.com/photo-1601524909162-ae8725290836?w=300',
      },
      {
        'name': 'Warranty Plus',
        'price': 499,
        'img':
            'https://images.unsplash.com/photo-1554224155-6726b3ff858f?w=300',
      },
    ];

    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: recommendations.length,
        itemBuilder: (context, i) {
          final item = recommendations[i];
          return Container(
            width: 200,
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: item['img'] as String,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) => Container(
                        width: 60,
                        height: 60,
                        color: Colors.grey[200],
                        child: const Icon(Icons.shield, color: Colors.grey),
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item['name'] as String,
                        maxLines: 2,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '+₹${item['price']}',
                        style: const TextStyle(
                          color: AppColors.brandRed,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
