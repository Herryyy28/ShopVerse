import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shopverse/models/product.dart';
import 'package:shopverse/providers/compare_provider.dart';
import 'package:shopverse/providers/cart_provider.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/widgets/custom_button.dart';

class ComparisonScreen extends StatelessWidget {
  const ComparisonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final compareProv = Provider.of<CompareProvider>(context);
    final products = compareProv.items;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.backgroundColor,
      body: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Compare'),
            backgroundColor: isDark
                ? AppColors.darkBackground.withValues(alpha: 0.85)
                : AppColors.backgroundColor.withValues(alpha: 0.85),
            border: null,
            trailing: products.isNotEmpty
                ? CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => compareProv.clear(),
                    child: const Text(
                      'Clear All',
                      style: TextStyle(color: AppColors.brandRed),
                    ),
                  )
                : null,
          ),
          SliverToBoxAdapter(
            child: products.isEmpty
                ? _buildEmptyState(context, isDark)
                : Column(
                    children: [
                      // Top Header Row showing images & names
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        color: isDark
                            ? AppColors.darkSurface
                            : AppColors.surface,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // Spec Labels Column Placeholder
                            const SizedBox(
                              width: 100,
                              child: Padding(
                                padding: EdgeInsets.only(left: 16, bottom: 8),
                                child: Text(
                                  'Features',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textMuted,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                            // Product Columns
                            Expanded(
                              child: Row(
                                children: products
                                    .map(
                                      (p) => _buildProductHeader(
                                        context,
                                        p,
                                        compareProv,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Detailed Specs List
                      Container(
                        color: isDark
                            ? AppColors.darkSurface
                            : AppColors.surface,
                        child: Column(
                          children: [
                            _buildSpecRow(
                              'Price',
                              products
                                  .map((p) => '₹${p.price.toInt()}')
                                  .toList(),
                              isDark,
                              highlightMin: true,
                            ),
                            _buildSpecRow(
                              'Brand',
                              products.map((p) => p.brand).toList(),
                              isDark,
                            ),
                            _buildSpecRow(
                              'Rating',
                              products.map((p) => '${p.rating} ★').toList(),
                              isDark,
                            ),
                            _buildSpecRow(
                              'Reviews',
                              products.map((p) => '${p.reviews}').toList(),
                              isDark,
                            ),
                            _buildSpecRow(
                              'Category',
                              products.map((p) => p.category).toList(),
                              isDark,
                            ),
                            // Collect all spec keys from compared items
                            ..._gatherAllSpecKeys(products).map((key) {
                              return _buildSpecRow(
                                key,
                                products
                                    .map(
                                      (p) =>
                                          p.specifications[key]?.toString() ??
                                          '-',
                                    )
                                    .toList(),
                                isDark,
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.compare,
              size: 80,
              color: isDark ? Colors.white24 : Colors.grey[300],
            ),
            const SizedBox(height: 24),
            const Text(
              'No products selected',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add up to 3 products from their details pages to compare specs side-by-side.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 200,
              child: CustomButton(
                text: 'GO BACK',
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductHeader(
    BuildContext context,
    Product p,
    CompareProvider compareProv,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              border: Border.all(
                color: isDark ? AppColors.darkSeparator : AppColors.separator,
                width: 0.5,
              ),
              borderRadius: BorderRadius.circular(16),
              color: isDark ? AppColors.darkSurface2 : AppColors.surface2,
            ),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: p.imageUrl,
                    height: 70,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  p.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 32,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      Provider.of<CartProvider>(
                        context,
                        listen: false,
                      ).addItem(p);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Added to Bag'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    child: const Text(
                      'Add',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Delete button
          Positioned(
            top: 2,
            right: 2,
            child: GestureDetector(
              onTap: () => compareProv.removeProduct(p.id),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.brandRed,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 12, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecRow(
    String label,
    List<String> values,
    bool isDark, {
    bool highlightMin = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkSeparator : AppColors.separator,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Row Label
          Container(
            width: 100,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: isDark ? AppColors.darkSeparator : AppColors.separator,
                  width: 0.5,
                ),
              ),
            ),
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ),
          // Values
          Expanded(
            child: Row(
              children: values.map((v) {
                return Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 8,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        right: BorderSide(
                          color: isDark
                              ? AppColors.darkSeparator
                              : AppColors.separator,
                          width: 0.5,
                        ),
                      ),
                    ),
                    child: Text(
                      v,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _gatherAllSpecKeys(List<Product> products) {
    final Set<String> keys = {};
    for (var p in products) {
      keys.addAll(p.specifications.keys);
    }
    return keys.toList();
  }
}
