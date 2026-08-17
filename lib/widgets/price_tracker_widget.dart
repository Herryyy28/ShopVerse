import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_typography.dart';
import 'package:shopverse/widgets/premium_card.dart';

class PriceTrackerWidget extends StatefulWidget {
  final double currentPrice;
  final double oldPrice;

  const PriceTrackerWidget({
    super.key,
    required this.currentPrice,
    required this.oldPrice,
  });

  @override
  State<PriceTrackerWidget> createState() => _PriceTrackerWidgetState();
}

class _PriceTrackerWidgetState extends State<PriceTrackerWidget> {
  bool _alertEnabled = false;
  final TextEditingController _priceThresholdController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    // Default alert threshold at 10% below current price
    _priceThresholdController.text = (widget.currentPrice * 0.9)
        .toInt()
        .toString();
  }

  @override
  void dispose() {
    _priceThresholdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Generate historical mock data drops
    final double maxPrice = widget.oldPrice > widget.currentPrice
        ? widget.oldPrice
        : widget.currentPrice * 1.25;
    final double minPrice = widget.currentPrice * 0.85;
    final List<double> history = [
      maxPrice,
      maxPrice * 0.95,
      maxPrice * 0.98,
      widget.oldPrice > 0 ? widget.oldPrice : maxPrice * 0.90,
      widget.currentPrice * 1.05,
      widget.currentPrice,
    ];

    return PremiumCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                CupertinoIcons.chart_bar_alt_fill,
                color: AppColors.success,
              ),
              const SizedBox(width: 8),
              Text(
                'Price History (30 Days)',
                style: AppTypography.headline(isDark),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'BEST PRICE NOW',
                  style: TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.bold,
                    fontSize: 9,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Custom painted line sparkline
          SizedBox(
            height: 80,
            width: double.infinity,
            child: CustomPaint(
              painter: _SparklinePainter(
                data: history,
                min: minPrice,
                max: maxPrice,
                lineColor: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Price Evidence Table (ShopVerse 2.0)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface2 : AppColors.surface2,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PRICE INSIGHT',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInsightItem(
                      'Current',
                      '₹${widget.currentPrice.toInt()}',
                      isDark,
                    ),
                    _buildInsightItem(
                      '30-day avg',
                      '₹${(widget.currentPrice * 1.08).toInt()}',
                      isDark,
                    ),
                    _buildInsightItem(
                      'Recent low',
                      '₹${(widget.currentPrice * 0.95).toInt()}',
                      isDark,
                    ),
                    _buildInsightItem(
                      'Trend',
                      '↓ Falling',
                      isDark,
                      isAccent: true,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'BUY NOW',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Current price is 8% below its recent average.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Price alerts section
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Price Drop Alerts',
                      style: AppTypography.headline(isDark),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Get notified if the price goes below threshold',
                      style: AppTypography.caption(isDark),
                    ),
                  ],
                ),
              ),
              CupertinoSwitch(
                value: _alertEnabled,
                activeTrackColor: AppColors.primary,
                onChanged: (val) {
                  setState(() {
                    _alertEnabled = val;
                  });
                  if (val) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Alert configured for price: ₹${_priceThresholdController.text}!',
                        ),
                        backgroundColor: AppColors.success,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
          if (_alertEnabled) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'Alert threshold: ₹',
                  style: AppTypography.headline(isDark),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 100,
                  child: CupertinoTextField(
                    controller: _priceThresholdController,
                    keyboardType: TextInputType.number,
                    style: AppTypography.headline(isDark),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurface2
                          : AppColors.surface2,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Target drop config active',
                    style: TextStyle(
                      color: AppColors.success,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInsightItem(
    String label,
    String value,
    bool isDark, {
    bool isAccent = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: isAccent
                ? Colors.green
                : (isDark ? Colors.white : AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> data;
  final double min;
  final double max;
  final Color lineColor;

  _SparklinePainter({
    required this.data,
    required this.min,
    required this.max,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;

    final double widthInterval = size.width / (data.length - 1);
    final double heightRange = max - min;

    final path = Path();
    final fillPath = Path();

    // Calculate vertical scaling offset
    double getY(double val) {
      final double scaledY =
          size.height - (((val - min) / heightRange) * size.height);
      return scaledY.clamp(4.0, size.height - 4.0);
    }

    final startPoint = Offset(0, getY(data.first));
    path.moveTo(startPoint.dx, startPoint.dy);
    fillPath.moveTo(0, size.height);
    fillPath.lineTo(startPoint.dx, startPoint.dy);

    for (int i = 1; i < data.length; i++) {
      final pt = Offset(i * widthInterval, getY(data[i]));
      path.lineTo(pt.dx, pt.dy);
      fillPath.lineTo(pt.dx, pt.dy);
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    // Draw grid lines
    final gridPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.1)
      ..strokeWidth = 1.0;

    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      gridPaint,
    );
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      gridPaint,
    );

    // Draw line fill gradient
    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          lineColor.withValues(alpha: 0.24),
          lineColor.withValues(alpha: 0.0),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // Draw sparkline path
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    // Draw indicator point at final index
    final pointPaint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final lastPoint = Offset(size.width, getY(data.last));
    canvas.drawCircle(lastPoint, 5.0, pointPaint);
    canvas.drawCircle(lastPoint, 5.0, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) => true;
}
