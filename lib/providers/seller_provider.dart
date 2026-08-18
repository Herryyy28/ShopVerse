import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shopverse/models/order_model.dart';
import 'package:shopverse/models/product.dart';

class SellerProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  double _totalEarnings = 0.0;
  double _todayEarnings = 0.0;
  int _pendingOrdersCount = 0;
  int _lowStockCount = 0;

  double get totalEarnings => _totalEarnings;
  double get todayEarnings => _todayEarnings;
  int get pendingOrdersCount => _pendingOrdersCount;
  int get lowStockCount => _lowStockCount;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Recalculates stats whenever orders or products update.
  /// Call this from UI (e.g. Seller Dashboard) passing the latest data
  /// from OrderProvider and ProductProvider.
  void recalculateStats(List<OrderModel> sellerOrders, List<Product> sellerProducts) {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Calculate Earnings (completed orders)
      _totalEarnings = 0.0;
      _todayEarnings = 0.0;
      final now = DateTime.now();

      for (var order in sellerOrders) {
        if (order.status == OrderStatus.delivered) {
          _totalEarnings += order.total;
          
          if (order.createdAt.year == now.year &&
              order.createdAt.month == now.month &&
              order.createdAt.day == now.day) {
            _todayEarnings += order.total;
          }
        }
      }

      // 2. Count Pending Orders (confirmed/packed/out_for_delivery)
      _pendingOrdersCount = sellerOrders.where((o) => 
        o.status == OrderStatus.confirmed || 
        o.status == OrderStatus.packed || 
        o.status == OrderStatus.out_for_delivery
      ).length;

      // 3. Count Low Stock Products
      _lowStockCount = sellerProducts.where((p) => 
        p.inventory.status == StockStatus.lowStock || 
        p.inventory.status == StockStatus.outOfStock ||
        p.inventory.stock < p.inventory.lowStockThreshold
      ).length;

    } catch (e) {
      debugPrint('Error recalculating seller stats: $e');
    }

    _isLoading = false;
    notifyListeners();
  }
}
