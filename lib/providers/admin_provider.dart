import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class AdminStats {
  final int totalUsers;
  final int totalOrders;
  final double totalRevenue;
  final int totalProducts;

  AdminStats({
    required this.totalUsers,
    required this.totalOrders,
    required this.totalRevenue,
    required this.totalProducts,
  });
}

class AdminProvider with ChangeNotifier {
  AdminStats _stats = AdminStats(
    totalUsers: 0,
    totalOrders: 0,
    totalRevenue: 0.0,
    totalProducts: 0,
  );

  StreamSubscription? _productsSubscription;
  StreamSubscription? _ordersSubscription;
  StreamSubscription? _usersSubscription;

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  AdminStats get stats => _stats;

  bool _isAdmin = true; // Set to true for admin access during development
  bool get isAdmin => _isAdmin;

  // Intermediate stat holders updated by each stream independently
  int _totalProducts = 0;
  int _totalOrders = 0;
  double _totalRevenue = 0.0;
  int _totalUsers = 0;

  AdminProvider() {
    _initLiveStats();
  }

  /// Attaches real-time listeners to all Firestore collections.
  /// Stats update automatically whenever any collection changes.
  void _initLiveStats() {
    if (Firebase.apps.isEmpty) return;

    // Live product count
    _productsSubscription = _firestore
        .collection('products')
        .snapshots()
        .listen((snapshot) {
      _totalProducts = snapshot.docs.length;
      _rebuildStats();
    }, onError: (e) => debugPrint('AdminProvider products stream error: $e'));

    // Live order count + revenue sum
    _ordersSubscription = _firestore
        .collection('orders')
        .snapshots()
        .listen((snapshot) {
      _totalOrders = snapshot.docs.length;
      _totalRevenue = snapshot.docs.fold(0.0, (sum, doc) {
        final data = doc.data();
        return sum + ((data['totalAmount'] as num?)?.toDouble() ?? 0.0);
      });
      _rebuildStats();
    }, onError: (e) => debugPrint('AdminProvider orders stream error: $e'));

    // Live user count
    _usersSubscription = _firestore
        .collection('users')
        .snapshots()
        .listen((snapshot) {
      _totalUsers = snapshot.docs.length;
      _rebuildStats();
    }, onError: (e) => debugPrint('AdminProvider users stream error: $e'));
  }

  void _rebuildStats() {
    _stats = AdminStats(
      totalProducts: _totalProducts,
      totalOrders: _totalOrders,
      totalRevenue: _totalRevenue,
      totalUsers: _totalUsers,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _productsSubscription?.cancel();
    _ordersSubscription?.cancel();
    _usersSubscription?.cancel();
    super.dispose();
  }

  void updateStats({
    required int totalUsers,
    required int totalOrders,
    required double totalRevenue,
    required int totalProducts,
  }) {
    _stats = AdminStats(
      totalUsers: totalUsers,
      totalOrders: totalOrders,
      totalRevenue: totalRevenue,
      totalProducts: totalProducts,
    );
    notifyListeners();
  }

  void toggleAdminMode() {
    _isAdmin = !_isAdmin;
    notifyListeners();
  }
}
