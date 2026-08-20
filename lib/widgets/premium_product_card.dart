import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/models/product.dart';
import 'package:shopverse/providers/cart_provider.dart';
import 'package:shopverse/providers/wishlist_provider.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/screens/shop/product_details_screen.dart';

class PremiumProductCard extends StatefulWidget {
  final Product product;
  final bool isCompact;

  const PremiumProductCard({
    super.key,
    required this.product,
    this.isCompact = false,
  });

  @override
  State<PremiumProductCard> createState() => _PremiumProductCardState();
}

class _PremiumProductCardState extends State<PremiumProductCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) => _pressController.forward();
  void _onTapUp(TapUpDetails details) {
    _pressController.reverse();
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => ProductDetailsScreen(product: widget.product),
      ),
    );
  }

  void _onTapCancel() => _pressController.reverse();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: isDark
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
            border: Border.all(
              color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFEEEEEE),
              width: 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image & Badges
              Expanded(
                flex: widget.isCompact ? 1 : 5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      color: isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF9F9FA),
                      padding: const EdgeInsets.all(8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: widget.product.imageUrl,
                          fit: BoxFit.contain,
                          placeholder: (context, url) => Shimmer.fromColors(
                            baseColor: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
                            highlightColor: isDark ? const Color(0xFF3A3A3C) : const Color(0xFFF2F2F7),
                            child: Container(color: Colors.white),
                          ),
                          errorWidget: (context, url, error) => const Center(
                            child: Icon(Icons.image_not_supported, color: Colors.grey, size: 40),
                          ),
                        ),
                      ),
                    ),
                    if (widget.product.discount > 0)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.error, // Red discount tag
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${widget.product.discount.toInt()}% OFF',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Consumer<WishlistProvider>(
                        builder: (context, wishlist, _) {
                          final isFavorite = wishlist.isFavorite(widget.product.id);
                          return Material(
                            type: MaterialType.circle,
                            color: isDark ? Colors.black54 : Colors.white,
                            elevation: 2,
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () {
                                wishlist.toggleWishlist(widget.product);
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(6.0),
                                child: Icon(
                                  isFavorite ? Icons.favorite : Icons.favorite_border,
                                  size: 18,
                                  color: isFavorite ? AppColors.error : Colors.grey,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Product Info
              Flexible(
                flex: widget.isCompact ? 1 : 4,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Product name
                      Text(
                        widget.product.name,
                        style: TextStyle(
                          fontSize: widget.isCompact ? 12 : 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Rating Mock
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.green.shade200),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star, size: 10, color: Colors.green),
                                const SizedBox(width: 2),
                                Text(
                                  widget.product.rating > 0 ? widget.product.rating.toStringAsFixed(1) : '4.5',
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(${widget.product.reviews > 0 ? widget.product.reviews : '12'})',
                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Price
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '₹${widget.product.price.toInt()}',
                            style: TextStyle(
                              fontSize: widget.isCompact ? 14 : 16,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (widget.product.oldPrice > widget.product.price)
                            Text(
                              '₹${widget.product.oldPrice.toInt()}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                        ],
                      ),
                      if (!widget.isCompact) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: Consumer<CartProvider>(
                            builder: (context, cart, _) {
                              final inCart = cart.items.containsKey(widget.product.id);
                              final cartItem = inCart ? cart.items[widget.product.id] : null;
                              final quantity = cartItem?.quantity ?? 0;
                              final bool outOfStock = widget.product.stock <= 0;

                              if (outOfStock && quantity == 0) {
                                return Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: const Text('Out of Stock', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 13)),
                                );
                              }

                              if (inCart) {
                                return Container(
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.1),
                                    border: Border.all(color: AppColors.primary),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(Icons.remove, size: 18, color: AppColors.primary),
                                        onPressed: () {
                                          cart.removeSingleItem(widget.product.id);
                                          HapticFeedback.lightImpact();
                                        },
                                      ),
                                      Text('$quantity', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 14)),
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(Icons.add, size: 18, color: AppColors.primary),
                                        onPressed: quantity < widget.product.stock
                                            ? () {
                                                cart.addItem(widget.product);
                                                HapticFeedback.lightImpact();
                                              }
                                            : () {
                                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Max stock reached'), behavior: SnackBarBehavior.floating, duration: Duration(seconds: 1)));
                                              },
                                      ),
                                    ],
                                  ),
                                );
                              }

                              return OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  side: const BorderSide(color: AppColors.primary),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                onPressed: () {
                                  final added = cart.addItem(widget.product);
                                  HapticFeedback.lightImpact();
                                  if (added) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to cart'), behavior: SnackBarBehavior.floating, duration: Duration(seconds: 1)));
                                  }
                                },
                                child: const Text(
                                  'Add to Cart',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
