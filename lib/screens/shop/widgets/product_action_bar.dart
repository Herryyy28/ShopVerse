import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/models/product.dart';
import 'package:shopverse/providers/cart_provider.dart';
import 'package:shopverse/widgets/premium_button.dart';

class ProductActionBar extends StatelessWidget {
  final Product product;
  const ProductActionBar({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(context).padding.bottom > 0
                ? MediaQuery.of(context).padding.bottom + 8
                : 24,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF1C1C1E).withValues(alpha: 0.85)
                : Colors.white.withValues(alpha: 0.85),
            border: Border(
              top: BorderSide(
                color: isDark
                    ? const Color(0xFF3A3A3C)
                    : const Color(0xFFE5E5EA),
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 1,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Price',
                      style: TextStyle(
                        fontSize: 11,
                        color: CupertinoColors.systemGrey,
                      ),
                    ),
                    Text(
                      '₹${product.price.toInt()}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: Consumer<CartProvider>(
                  builder: (context, cart, _) {
                    final isInCart = cart.items.containsKey(product.id);
                    final isOutOfStock = product.stock <= 0;

                    return PremiumButton(
                      text: isOutOfStock ? 'Out of Stock' : (isInCart ? 'In Cart' : 'Add to Cart'),
                      variant: isOutOfStock || isInCart
                          ? PremiumButtonVariant.secondary
                          : PremiumButtonVariant.primary,
                      icon: isOutOfStock 
                          ? CupertinoIcons.nosign 
                          : (isInCart ? CupertinoIcons.check_mark : null),
                      onPressed: isOutOfStock 
                          ? () {} // Disabled
                          : () {
                              if (!isInCart) {
                                cart.addItem(product);
                                HapticFeedback.lightImpact();
                              } else {
                                // Already in cart behavior
                              }
                            },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
