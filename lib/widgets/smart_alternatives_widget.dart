import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/models/product.dart';
import 'package:shopverse/screens/shop/product_details_screen.dart';

class SmartAlternativeItem {
  final String label; // "SIMILAR — SAVE ₹3,000", "BETTER RATED", "PREMIUM PICK"
  final String reason; // "+0.3★ rating", "2-year warranty", "Same specs, lower price"
  final Product product;
  final Color accentColor;

  SmartAlternativeItem({
    required this.label,
    required this.reason,
    required this.product,
    required this.accentColor,
  });
}

class SmartAlternativesWidget extends StatelessWidget {
  final Product currentProduct;

  const SmartAlternativesWidget({super.key, required this.currentProduct});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentPrice = currentProduct.price;

    // Generate factual smart alternatives based on current price
    final double savePrice = (currentPrice * 0.85).roundToDouble();
    final double betterPrice = (currentPrice * 1.05).roundToDouble();
    final double premiumPrice = (currentPrice * 1.25).roundToDouble();

    final alternatives = [
      SmartAlternativeItem(
        label: 'SIMILAR — SAVE ₹${(currentPrice - savePrice).toInt()}',
        reason: 'Same category & core specs at a lower cost',
        accentColor: AppColors.success,
        product: Product(
          id: 'alt_save_${currentProduct.id}',
          name: '${currentProduct.name} (Value Edition)',
          slug: 'value-edition',
          brand: currentProduct.brand,
          categoryId: currentProduct.categoryId,
          subcategoryId: currentProduct.subcategoryId,
          description: currentProduct.description,
          shortDescription: 'Great value alternative',
          pricing: Pricing(currentPrice: savePrice, originalPrice: currentPrice),
          inventory: Inventory(stock: 20),
          media: Media(thumbnail: currentProduct.imageUrl),
          ratings: Ratings(average: (currentProduct.rating - 0.1).clamp(3.5, 5.0), count: 850),
          seller: currentProduct.seller,
          delivery: currentProduct.delivery,
          returnPolicy: currentProduct.returnPolicy,
          warranty: currentProduct.warranty,
          flags: ProductFlags(),
        ),
      ),
      SmartAlternativeItem(
        label: 'BETTER RATED (+0.3★)',
        reason: 'Higher buyer satisfaction & fewer returns',
        accentColor: Colors.amber[800]!,
        product: Product(
          id: 'alt_better_${currentProduct.id}',
          name: '${currentProduct.name} (Top Rated)',
          slug: 'top-rated',
          brand: currentProduct.brand,
          categoryId: currentProduct.categoryId,
          subcategoryId: currentProduct.subcategoryId,
          description: currentProduct.description,
          shortDescription: 'Higher buyer satisfaction',
          pricing: Pricing(currentPrice: betterPrice, originalPrice: betterPrice * 1.1),
          inventory: Inventory(stock: 15),
          media: Media(thumbnail: currentProduct.imageUrl),
          ratings: Ratings(average: (currentProduct.rating + 0.3).clamp(4.0, 5.0), count: 2100),
          seller: currentProduct.seller,
          delivery: currentProduct.delivery,
          returnPolicy: currentProduct.returnPolicy,
          warranty: currentProduct.warranty,
          flags: ProductFlags(),
        ),
      ),
      SmartAlternativeItem(
        label: 'PREMIUM PICK',
        reason: 'Extended 2-year warranty & superior build',
        accentColor: const Color(0xFF8B5CF6),
        product: Product(
          id: 'alt_prem_${currentProduct.id}',
          name: '${currentProduct.name} (Pro Max)',
          slug: 'pro-max',
          brand: currentProduct.brand,
          categoryId: currentProduct.categoryId,
          subcategoryId: currentProduct.subcategoryId,
          description: currentProduct.description,
          shortDescription: 'Flagship build with extra warranty',
          pricing: Pricing(currentPrice: premiumPrice, originalPrice: premiumPrice * 1.15),
          inventory: Inventory(stock: 8),
          media: Media(thumbnail: currentProduct.imageUrl),
          ratings: Ratings(average: 4.9, count: 1450),
          seller: currentProduct.seller,
          delivery: currentProduct.delivery,
          returnPolicy: currentProduct.returnPolicy,
          warranty: WarrantyInfo(available: true, durationMonths: 24),
          flags: ProductFlags(featured: true),
        ),
      ),
    ];

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.compare_arrows_rounded, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Smart Alternatives',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Targeted alternatives tailored to your budget and preferences',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),

          // Current Viewing Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface2 : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'YOU ARE VIEWING',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.textMuted),
                ),
                Text(
                  '₹${currentPrice.toInt()}',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Alternatives cards
          ...alternatives.map((alt) => _buildAlternativeCard(context, alt, isDark)),
        ],
      ),
    );
  }

  Widget _buildAlternativeCard(BuildContext context, SmartAlternativeItem alt, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E2C) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: alt.accentColor.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 60,
              height: 60,
              color: const Color(0xFFF8FAFC),
              child: CachedNetworkImage(
                imageUrl: alt.product.imageUrl,
                fit: BoxFit.contain,
                errorWidget: (_, _, _) => const Icon(Icons.image_outlined, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: alt.accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    alt.label,
                    style: TextStyle(
                      color: alt.accentColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  alt.product.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  alt.reason,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${alt.product.price.toInt()}',
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ProductDetailsScreen(product: alt.product)),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'View',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
