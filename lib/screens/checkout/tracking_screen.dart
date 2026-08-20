import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/models/order_model.dart';
import 'package:shopverse/providers/order_provider.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_typography.dart';
import 'package:shopverse/screens/checkout/live_tracking_screen.dart';
import 'package:shopverse/widgets/premium_card.dart';

class TrackingScreen extends StatefulWidget {
  final String orderId;
  const TrackingScreen({super.key, required this.orderId});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  String? _selectedReturnReason;
  bool _isReturnRequested = false;

  @override
  Widget build(BuildContext context) {
    final orderProv = Provider.of<OrderProvider>(context);
    final order = orderProv.orders.firstWhere(
      (o) => o.id == widget.orderId,
      orElse: () => OrderModel(
        id: widget.orderId,
        userId: 'current_user',
        items: [],
        totalAmount: 1299.0,
        deliveryFee: 0,
        tax: 50,
        discount: 100,
        status: OrderStatus.out_for_delivery,
        deliveryAddress: 'Home • 102, Green Avenue, Bhavnagar',
        paymentMethod: 'UPI',
        createdAt: DateTime.now().subtract(const Duration(hours: 4)),
      ),
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.backgroundColor,
      body: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Text('Order #${widget.orderId.toUpperCase()}'),
            leading: Material(
              color: Colors.transparent,
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: Icon(
                  CupertinoIcons.back,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            backgroundColor: isDark
                ? AppColors.darkBackground.withValues(alpha: 0.85)
                : AppColors.backgroundColor.withValues(alpha: 0.85),
            border: null,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRealtimeOrderCenterCard(context, order, isDark),
                  const SizedBox(height: 16),

                  if (_isReturnRequested ||
                      order.status == OrderStatus.return_requested ||
                      order.status == OrderStatus.returned)
                    _buildReturnLifecycleTimeline(isDark)
                  else
                    _buildTrackingTimeline(order, isDark),

                  const SizedBox(height: 16),
                  _buildReturnEligibilitySection(context, order, isDark),
                  const SizedBox(height: 16),
                  _buildOrderSummary(order, isDark),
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

  Widget _buildRealtimeOrderCenterCard(
    BuildContext context,
    OrderModel order,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5B61F4), Color(0xFF4338CA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5B61F4).withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.circle, color: Colors.greenAccent, size: 8),
                    SizedBox(width: 6),
                    Text(
                      'LIVE ORDER TRACKING',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          LiveTrackingScreen(orderId: widget.orderId),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.map_outlined,
                        size: 12,
                        color: Color(0xFF4338CA),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'OPEN MAP',
                        style: TextStyle(
                          color: Color(0xFF4338CA),
                          fontWeight: FontWeight.w900,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Estimated Arrival',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 2),
          const Text(
            '6:20 – 6:40 PM Today',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: const [
              Icon(
                Icons.directions_bike_rounded,
                color: Colors.white,
                size: 16,
              ),
              SizedBox(width: 6),
              Text(
                'Driver (Rahul) is 1.4 km away',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReturnEligibilitySection(
    BuildContext context,
    OrderModel order,
    bool isDark,
  ) {
    return PremiumCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.assignment_return_outlined,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Easy Returns & Refunds',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  'Eligible until Aug 24 • Refund: ₹${order.totalAmount.toInt()}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () => _showReturnDialog(context, order),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Return Item',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReturnLifecycleTimeline(bool isDark) {
    return PremiumCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Return & Refund Status',
                style: AppTypography.title3(isDark),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Processing',
                  style: TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildStep(
            icon: Icons.check,
            title: 'Return Requested',
            subtitle: 'Reason: ${_selectedReturnReason ?? "Size issue"}',
            isDone: true,
            isActive: false,
            isDark: isDark,
          ),
          _buildStep(
            icon: Icons.done_all,
            title: 'Return Approved',
            subtitle: 'Seller accepted request',
            isDone: true,
            isActive: false,
            isDark: isDark,
          ),
          _buildStep(
            icon: Icons.schedule,
            title: 'Pickup Scheduled',
            subtitle: 'Tomorrow between 10 AM - 1 PM',
            isDone: true,
            isActive: true,
            isDark: isDark,
          ),
          _buildStep(
            icon: Icons.inventory_2_outlined,
            title: 'Picked Up',
            subtitle: 'Courier will verify item tag',
            isDone: false,
            isActive: false,
            isDark: isDark,
          ),
          _buildStep(
            icon: Icons.currency_rupee,
            title: 'Refund Initiated',
            subtitle: 'Direct to original UPI account',
            isDone: false,
            isActive: false,
            isDark: isDark,
          ),
          _buildStep(
            icon: Icons.task_alt,
            title: 'Refund Completed',
            subtitle: '₹1,299 credited to bank',
            isDone: false,
            isActive: false,
            isDark: isDark,
            isLast: true,
          ),
        ],
      ),
    );
  }

  void _showReturnDialog(BuildContext context, OrderModel order) {
    final reasons = [
      'Size/Fit issue',
      'Defective or damaged item',
      'Different from image/description',
      'Quality not as expected',
      'Received wrong product',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Request Return & Refund',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(
                  'Eligible for refund of ₹${order.totalAmount.toInt()} back to your UPI account.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Select reason for return:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 10),
                ...reasons.map((r) {
                  return RadioListTile<String>(
                    value: r,
                    groupValue: _selectedReturnReason,
                    title: Text(r, style: const TextStyle(fontSize: 13)),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.primary,
                    onChanged: (val) {
                      setModalState(() => _selectedReturnReason = val);
                      setState(() => _selectedReturnReason = val);
                    },
                  );
                }),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _selectedReturnReason != null
                        ? () {
                            setState(() => _isReturnRequested = true);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Return requested successfully! Pickup scheduled for tomorrow.',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'SUBMIT RETURN REQUEST',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderSummary(OrderModel order, bool isDark) {
    return PremiumCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order ID: ${order.id.toUpperCase()}',
            style: AppTypography.headline(isDark),
          ),
          const SizedBox(height: 8),
          Text(
            'Total: ₹${order.totalAmount.toInt()}',
            style: AppTypography.title3(
              isDark,
            ).copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: 8),
          Text(
            '${order.items.length} items • Paid via ${order.paymentMethod}',
            style: AppTypography.caption(isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackingTimeline(OrderModel order, bool isDark) {
    // Map order status to timeline index for logic
    int statusIndex = 0;
    switch (order.status) {
      case OrderStatus.pending: statusIndex = 0; break;
      case OrderStatus.confirmed: statusIndex = 1; break;
      case OrderStatus.packed:
      case OrderStatus.ready_for_pickup: 
      case OrderStatus.assigned: statusIndex = 2; break;
      case OrderStatus.picked_up:
      case OrderStatus.shipped:
      case OrderStatus.out_for_delivery: statusIndex = 3; break;
      case OrderStatus.delivered: statusIndex = 4; break;
      case OrderStatus.cancelled: 
      case OrderStatus.return_requested:
      case OrderStatus.returned:
      case OrderStatus.refund_completed:
        statusIndex = -1; 
        break;
    }

    return PremiumCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tracking History', style: AppTypography.title3(isDark)),
          const SizedBox(height: 20),
          _buildStep(
            icon: CupertinoIcons.doc_text_fill,
            title: 'Order Confirmed',
            subtitle: 'We have received your order',
            isDone: statusIndex >= 1,
            isActive: statusIndex == 1,
            isDark: isDark,
          ),
          _buildStep(
            icon: CupertinoIcons.cube_box_fill,
            title: 'Order Packed',
            subtitle: 'Ready for shipping at Hub',
            isDone: statusIndex >= 2,
            isActive: statusIndex == 2,
            isDark: isDark,
          ),
          _buildStep(
            icon: CupertinoIcons.airplane,
            title: 'Shipped',
            subtitle: 'In transit to local facility',
            isDone: statusIndex >= 3,
            isActive: statusIndex == 3,
            isDark: isDark,
          ),
          _buildStep(
            icon: CupertinoIcons.car_detailed,
            title: 'Out for Delivery',
            subtitle: 'Arriving today!',
            isDone: statusIndex >= 4,
            isActive: statusIndex == 3,
            isDark: isDark,
          ),
          _buildStep(
            icon: CupertinoIcons.checkmark_seal_fill,
            title: 'Delivered',
            subtitle: 'Successfully handed over',
            isDone: statusIndex >= 4,
            isActive: statusIndex == 4,
            isDark: isDark,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildStep({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDone,
    required bool isActive,
    required bool isDark,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isDone
                    ? AppColors.primary
                    : (isDark ? AppColors.darkSurface2 : AppColors.surface2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 16,
                color: isDone ? Colors.white : AppColors.textMuted,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: isDone && !isActive
                    ? AppColors.primary
                    : (isDark ? AppColors.darkSurface2 : AppColors.surface2),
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
                  color: isDone
                      ? (isDark ? Colors.white : AppColors.textPrimary)
                      : AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              Text(subtitle, style: AppTypography.caption(isDark)),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, OrderModel order) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Support ticket raised. Agent will call you shortly.',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.headset_mic_outlined, size: 16),
            label: const Text('Help & Support'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LiveTrackingScreen(orderId: widget.orderId),
                ),
              );
            },
            icon: const Icon(Icons.map_outlined, size: 16, color: Colors.white),
            label: const Text(
              'Live Map',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
