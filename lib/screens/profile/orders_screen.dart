import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/models/order_model.dart';
import 'package:shopverse/providers/cart_provider.dart';
import 'package:shopverse/providers/order_provider.dart';
import 'package:intl/intl.dart';
import 'package:shopverse/screens/checkout/tracking_screen.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_radius.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderProv = Provider.of<OrderProvider>(context);
    final orders = orderProv.orders;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.backgroundColor,
      appBar: AppBar(title: const Text('My Orders'), centerTitle: false),
      body: orders.isEmpty
          ? _buildEmptyState(isDark)
          : _buildOrdersList(context, orders, isDark),
    );
  }

  Widget _buildOrdersList(BuildContext context, List orders, bool isDark) {
    final activeOrders = orders
        .where(
          (o) =>
              o.status.toString() != 'OrderStatus.delivered' &&
              o.status.toString() != 'OrderStatus.cancelled' &&
              o.status.toString() != 'OrderStatus.returned',
        )
        .toList();
    final deliveredOrders = orders
        .where((o) => o.status.toString() == 'OrderStatus.delivered')
        .toList();
    final cancelledOrders = orders
        .where(
          (o) =>
              o.status.toString() == 'OrderStatus.cancelled' ||
              o.status.toString() == 'OrderStatus.returned',
        )
        .toList();

    return ListView(
      physics: const BouncingScrollPhysics(),
      children: [
        if (activeOrders.isNotEmpty)
          CupertinoListSection.insetGrouped(
            header: const Text(
              'ACTIVE ORDERS',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: Colors.transparent,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: activeOrders
                .map(
                  (order) =>
                      _OrderCard(order: order, isLive: true, isDark: isDark),
                )
                .toList(),
          ),
        if (deliveredOrders.isNotEmpty)
          CupertinoListSection.insetGrouped(
            header: const Text(
              'DELIVERED',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: Colors.transparent,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: deliveredOrders
                .map(
                  (order) =>
                      _OrderCard(order: order, isLive: false, isDark: isDark),
                )
                .toList(),
          ),
        if (cancelledOrders.isNotEmpty)
          CupertinoListSection.insetGrouped(
            header: const Text(
              'CANCELLED / RETURNED',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: Colors.transparent,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: cancelledOrders
                .map(
                  (order) =>
                      _OrderCard(order: order, isLive: false, isDark: isDark),
                )
                .toList(),
          ),
      ],
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface2 : AppColors.surface2,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              size: 52,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No orders yet',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your order history will appear here',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final bool isLive, isDark;
  const _OrderCard({
    required this.order,
    required this.isLive,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = isLive ? AppColors.success : AppColors.textMuted;
    final statusBg = isLive
        ? AppColors.successLight
        : (isDark ? AppColors.darkSurface2 : AppColors.surface2);
    final statusLabel = isLive
        ? '🟢 Live'
        : order.status.toString().split('.').last.toUpperCase();

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
      ),
      child: Column(
        children: [
          // ── Header ─────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('dd MMM yyyy').format(order.createdAt),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'ID: ORD-${order.id.substring(order.id.length - 6).toUpperCase()}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 10.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Divider(
            height: 1,
            color: isDark ? AppColors.borderDark : AppColors.border,
          ),

          // ── Timeline Progress ─────────────────────────────────────────
          if (isLive) _buildDeliveryTimeline(isDark, order.status),

          // ── Delivery OTP Verification ─────────────────────────────────
          if (order.status == OrderStatus.out_for_delivery &&
              order.deliveryOtp != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3),
                ),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  const Icon(
                    CupertinoIcons.lock_shield,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Delivery Verification Code',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? Colors.white70
                                : AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Share ${order.deliveryOtp} to receive your order',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // ── Items + Actions ───────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface2 : AppColors.surface2,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${order.items.length} ${order.items.length == 1 ? "item" : "items"}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₹${order.totalAmount.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isLive)
                  _ActionButton(
                    label: 'Track',
                    icon: CupertinoIcons.location_solid,
                    color: AppColors.success,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TrackingScreen(orderId: order.id),
                      ),
                    ),
                  )
                else
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        _ActionButton(
                          label: 'Support',
                          icon: CupertinoIcons.chat_bubble_text_fill,
                          color: CupertinoColors.activeBlue,
                          onTap: () {
                            // Support action
                          },
                        ),
                        const SizedBox(width: 8),
                        _ActionButton(
                          label: 'Return',
                          icon: CupertinoIcons.arrow_counterclockwise,
                          color: CupertinoColors.destructiveRed,
                          onTap: () {
                            // Return action
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Phase 14: Buy Again, But Better UI
          if (!isLive)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : AppColors.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    CupertinoIcons.sparkles,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Buy Again, But Better',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'You usually run out of these items around this time. Reorder now for 10% off.',
                          style: TextStyle(
                            color: isDark
                                ? Colors.white70
                                : AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _ActionButton(
                    label: 'Reorder',
                    icon: CupertinoIcons.cart_fill,
                    color: AppColors.primary,
                    onTap: () {
                      final cartProv = Provider.of<CartProvider>(
                        context,
                        listen: false,
                      );
                      int added = 0;
                      for (var item in order.items) {
                        try {
                          cartProv.addItem(item.product);
                          added++;
                        } catch (_) {}
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            added > 0
                                ? '$added items added to cart with 10% AI Discount! 🛍️'
                                : 'Cannot reorder legacy items.',
                          ),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: added > 0
                              ? AppColors.success
                              : AppColors.brandRed,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDeliveryTimeline(bool isDark, OrderStatus status) {
    final statusIndex = [
      OrderStatus.pending,
      OrderStatus.confirmed,
      OrderStatus.packed,
      OrderStatus.out_for_delivery,
      OrderStatus.delivered
    ].indexOf(status);
    
    final effectiveIndex = statusIndex == -1 ? 1 : statusIndex;

    final steps = [
      {'label': 'Ordered', 'icon': Icons.check_circle_rounded, 'done': effectiveIndex >= 1},
      {'label': 'Packed', 'icon': Icons.inventory_2_rounded, 'done': effectiveIndex >= 2},
      {
        'label': 'On the way',
        'icon': Icons.delivery_dining_rounded,
        'done': effectiveIndex >= 3,
      },
      {'label': 'Delivered', 'icon': Icons.home_rounded, 'done': effectiveIndex >= 4},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: steps.asMap().entries.map((e) {
          final step = e.value;
          final isLast = e.key == steps.length - 1;
          final done = step['done'] as bool;
          return Expanded(
            child: Row(
              children: [
                Column(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: done
                            ? AppColors.success
                            : (isDark
                                  ? AppColors.darkSurface2
                                  : AppColors.surface2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        step['icon'] as IconData,
                        size: 16,
                        color: done ? Colors.white : AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      step['label'] as String,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: done ? FontWeight.w700 : FontWeight.w400,
                        color: done ? AppColors.success : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 18),
                      color: done
                          ? AppColors.success
                          : (isDark ? AppColors.borderDark : AppColors.border),
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
