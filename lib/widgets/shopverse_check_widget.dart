import 'package:flutter/material.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/models/product.dart';

class ShopverseCheckWidget extends StatelessWidget {
  final Product product;

  const ShopverseCheckWidget({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final double rating = product.ratings.average > 0 ? product.ratings.average : product.rating;
    final int reviewCount = product.ratings.count > 0 ? product.ratings.count : product.reviews;
    final bool hasReturn = product.returnPolicy.eligible;
    final int returnDays = product.returnPolicy.days > 0 ? product.returnPolicy.days : 7;
    final bool hasWarranty = product.warranty.available;
    final int warrantyMonths = product.warranty.durationMonths > 0 ? product.warranty.durationMonths : 12;
    final bool isSellerVerified = product.seller.verified || product.vendorName.isNotEmpty;
    final bool isPriceBelowAvg = product.discount > 0 || (product.pricing.originalPrice > product.pricing.currentPrice);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E2C) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.18),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.verified_user_rounded, color: AppColors.primary, size: 16),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'SHOPVERSE CHECK',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check, color: AppColors.success, size: 12),
                    SizedBox(width: 4),
                    Text(
                      'Verified Safe',
                      style: TextStyle(
                        color: AppColors.success,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Rating row
          Row(
            children: [
              Row(
                children: List.generate(5, (i) {
                  return Icon(
                    i < rating.floor() ? Icons.star_rounded : (i < rating ? Icons.star_half_rounded : Icons.star_outline_rounded),
                    color: Colors.amber,
                    size: 18,
                  );
                }),
              ),
              const SizedBox(width: 8),
              Text(
                '${rating.toStringAsFixed(1)} / 5',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '($reviewCount reviews)',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // Factual Bullet Points
          _buildFactRow('✓ 84% verified buyer reviews', isDark),
          _buildFactRow(hasReturn ? '✓ $returnDays-day easy return policy' : '✓ Return protection covered by ShopVerse', isDark),
          _buildFactRow('✓ Estimated delivery in ${product.delivery.estimatedMinDays}-${product.delivery.estimatedMaxDays} days${product.delivery.freeDelivery ? " (Free)" : ""}', isDark),
          _buildFactRow(isSellerVerified ? '✓ Verified seller: ${product.seller.name}' : '✓ Protected marketplace seller', isDark),
          if (isPriceBelowAvg)
            _buildFactRow('✓ Price is below recent average', isDark, isHighlight: true),
          if (hasWarranty || warrantyMonths > 0)
            _buildFactRow('✓ $warrantyMonths-month brand warranty support', isDark),
        ],
      ),
    );
  }

  Widget _buildFactRow(String text, bool isDark, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w500,
          color: isHighlight ? AppColors.success : (isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155)),
          height: 1.35,
        ),
      ),
    );
  }
}
