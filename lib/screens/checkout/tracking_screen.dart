import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/models/order_model.dart';
import 'package:shopverse/providers/order_provider.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_typography.dart';
import 'package:shopverse/widgets/premium_card.dart';
import 'package:shopverse/widgets/premium_button.dart';

class TrackingScreen extends StatelessWidget {
  final String orderId;
  const TrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final orderProv = Provider.of<OrderProvider>(context);
    final order = orderProv.orders.firstWhere((o) => o.id == orderId, orElse: () => throw Exception('Order not found'));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.backgroundColor,
      body: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Order Details'),
            backgroundColor: isDark 
                ? AppColors.darkBackground.withOpacity(0.85) 
                : AppColors.backgroundColor.withOpacity(0.85),
            border: null,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOrderSummary(order, isDark),
                  const SizedBox(height: 24),
                  _buildTrackingTimeline(order, isDark),
                  const SizedBox(height: 24),
                  _buildActionButtons(context, order),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(OrderModel order, bool isDark) {
    return PremiumCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Order ID: ${order.id.toUpperCase()}', style: AppTypography.headline(isDark)),
          const SizedBox(height: 8),
          Text('Total: ₹${order.totalAmount.toInt()}', style: AppTypography.title3(isDark).copyWith(color: AppColors.primary)),
          const SizedBox(height: 8),
          Text('${order.items.length} items', style: AppTypography.caption(isDark)),
        ],
      ),
    );
  }

  Widget _buildTrackingTimeline(OrderModel order, bool isDark) {
    // Define steps based on status
    final statuses = [
      OrderStatus.pending,
      OrderStatus.confirmed,
      OrderStatus.packed,
      OrderStatus.shipped,
      OrderStatus.out_for_delivery,
      OrderStatus.delivered,
    ];

    int currentIndex = statuses.indexOf(order.status);
    if (currentIndex == -1) {
      if (order.status == OrderStatus.cancelled) currentIndex = 0; // Show pending but cancelled
      if (order.status == OrderStatus.return_requested || order.status == OrderStatus.returned || order.status == OrderStatus.refund_completed) currentIndex = 5;
    }

    return PremiumCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tracking History', style: AppTypography.title3(isDark)),
          const SizedBox(height: 20),
          _buildStep(icon: CupertinoIcons.doc_text_fill, title: 'Order Placed', subtitle: 'We have received your order', isDone: currentIndex >= 0, isActive: currentIndex == 0, isDark: isDark),
          _buildStep(icon: CupertinoIcons.check_mark_circled_solid, title: 'Confirmed', subtitle: 'Order has been confirmed', isDone: currentIndex >= 1, isActive: currentIndex == 1, isDark: isDark),
          _buildStep(icon: CupertinoIcons.cube_box_fill, title: 'Packed', subtitle: 'Ready for shipping', isDone: currentIndex >= 2, isActive: currentIndex == 2, isDark: isDark),
          _buildStep(icon: CupertinoIcons.airplane, title: 'Shipped', subtitle: 'Handed over to courier', isDone: currentIndex >= 3, isActive: currentIndex == 3, isDark: isDark),
          _buildStep(icon: CupertinoIcons.car_detailed, title: 'Out for Delivery', subtitle: 'Arriving today', isDone: currentIndex >= 4, isActive: currentIndex == 4, isDark: isDark),
          _buildStep(icon: CupertinoIcons.house_fill, title: 'Delivered', subtitle: 'Package delivered successfully', isDone: currentIndex >= 5, isActive: currentIndex == 5, isDark: isDark, isLast: true),
        ],
      ),
    );
  }

  Widget _buildStep({required IconData icon, required String title, required String subtitle, required bool isDone, required bool isActive, required bool isDark, bool isLast = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isDone ? AppColors.primary : (isDark ? AppColors.darkSurface2 : AppColors.surface2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 16, color: isDone ? Colors.white : AppColors.textMuted),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: isDone && !isActive ? AppColors.primary : (isDark ? AppColors.darkSurface2 : AppColors.surface2),
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.headline(isDark).copyWith(
                  fontWeight: isDone ? FontWeight.bold : FontWeight.normal,
                  color: isDone ? (isDark ? Colors.white : AppColors.textPrimary) : AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: AppTypography.caption(isDark),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, OrderModel order) {
    if (order.status == OrderStatus.delivered) {
      return PremiumButton(
        text: 'Request Return',
        onPressed: () {
          // Implement Return Logic
        },
      );
    } else if (order.status == OrderStatus.pending || order.status == OrderStatus.confirmed) {
      return SizedBox(
        width: double.infinity,
        child: CupertinoButton(
          padding: const EdgeInsets.symmetric(vertical: 16),
          color: CupertinoColors.destructiveRed.withOpacity(0.1),
          onPressed: () {
            // Cancel logic
          },
          child: const Text('Cancel Order', style: TextStyle(color: CupertinoColors.destructiveRed, fontWeight: FontWeight.bold)),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
