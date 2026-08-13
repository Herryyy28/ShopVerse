import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shopverse/core/theme/app_colors.dart';

class AdvancedFilterSheet extends StatefulWidget {
  final RangeValues initialPriceRange;
  final double initialMinRating;
  final bool initialOnSaleOnly;
  final bool initialInStockOnly;

  const AdvancedFilterSheet({
    super.key,
    required this.initialPriceRange,
    required this.initialMinRating,
    required this.initialOnSaleOnly,
    required this.initialInStockOnly,
  });

  @override
  State<AdvancedFilterSheet> createState() => _AdvancedFilterSheetState();
}

class _AdvancedFilterSheetState extends State<AdvancedFilterSheet> {
  late RangeValues _priceRange;
  late double _minRating;
  late bool _onSaleOnly;
  late bool _inStockOnly;

  @override
  void initState() {
    super.initState();
    _priceRange = widget.initialPriceRange;
    _minRating = widget.initialMinRating;
    _onSaleOnly = widget.initialOnSaleOnly;
    _inStockOnly = widget.initialInStockOnly;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Filters',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _priceRange = const RangeValues(0, 1000);
                    _minRating = 0;
                    _inStockOnly = false;
                    _onSaleOnly = false;
                  });
                },
                child: const Text(
                  'Reset',
                  style: TextStyle(color: AppColors.brandRed),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Price Range',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${_priceRange.start.toInt()}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.brandRed,
                ),
              ),
              Text(
                '₹${_priceRange.end.toInt()}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.brandRed,
                ),
              ),
            ],
          ),
          RangeSlider(
            values: _priceRange,
            min: 0,
            max: 1000,
            divisions: 20,
            activeColor: AppColors.brandRed,
            labels: RangeLabels(
              '₹${_priceRange.start.toInt()}',
              '₹${_priceRange.end.toInt()}',
            ),
            onChanged: (values) => setState(() => _priceRange = values),
          ),
          const SizedBox(height: 20),
          const Text(
            'Minimum Rating',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 8),
          Row(
            children: [1, 2, 3, 4, 5].map((star) {
              final isSelected = _minRating >= star;
              return GestureDetector(
                onTap: () => setState(
                  () => _minRating = _minRating == star.toDouble()
                      ? 0
                      : star.toDouble(),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(
                    isSelected
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: isSelected ? Colors.amber : Colors.grey[300],
                    size: 36,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          SwitchListTile(
            title: const Text(
              'On Sale Only',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text('Show items with discounts'),
            value: _onSaleOnly,
            activeThumbColor: AppColors.brandRed,
            contentPadding: EdgeInsets.zero,
            onChanged: (v) => setState(() => _onSaleOnly = v),
          ),
          SwitchListTile(
            title: const Text(
              'In Stock Only',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text('Hide out-of-stock items'),
            value: _inStockOnly,
            activeThumbColor: AppColors.brandRed,
            contentPadding: EdgeInsets.zero,
            onChanged: (v) => setState(() => _inStockOnly = v),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                HapticFeedback.mediumImpact();
                Navigator.pop(context, {
                  'priceRange': _priceRange,
                  'minRating': _minRating,
                  'onSaleOnly': _onSaleOnly,
                  'inStockOnly': _inStockOnly,
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Apply Filters',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
