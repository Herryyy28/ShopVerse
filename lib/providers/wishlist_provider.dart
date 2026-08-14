import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopverse/models/product.dart';

class WishlistProvider with ChangeNotifier {
  Map<String, Product> _items = {};
  Map<String, double> _targetPriceAlerts = {};
  Set<String> _stockAlerts = {};

  WishlistProvider() {
    _loadFromPrefs();
  }

  Map<String, Product> get items => {..._items};
  int get itemCount => _items.length;

  bool isFavorite(String productId) {
    return _items.containsKey(productId);
  }

  double? getTargetPrice(String productId) => _targetPriceAlerts[productId];
  bool hasStockAlert(String productId) => _stockAlerts.contains(productId);

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = json.encode(_items.map((key, value) => MapEntry(key, value.toJson())));
    await prefs.setString('wishlist_data', data);
    await prefs.setString('target_prices', json.encode(_targetPriceAlerts));
    await prefs.setStringList('stock_alerts', _stockAlerts.toList());
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('wishlist_data')) {
      final data = json.decode(prefs.getString('wishlist_data')!) as Map<String, dynamic>;
      _items = data.map((key, value) => MapEntry(key, Product.fromJson(value)));
    }
    if (prefs.containsKey('target_prices')) {
      final data = json.decode(prefs.getString('target_prices')!) as Map<String, dynamic>;
      _targetPriceAlerts = data.map((k, v) => MapEntry(k, (v as num).toDouble()));
    }
    if (prefs.containsKey('stock_alerts')) {
      _stockAlerts = prefs.getStringList('stock_alerts')?.toSet() ?? {};
    }
    notifyListeners();
  }

  void toggleWishlist(Product product) {
    if (_items.containsKey(product.id)) {
      _items.remove(product.id);
      _targetPriceAlerts.remove(product.id);
      _stockAlerts.remove(product.id);
    } else {
      _items.putIfAbsent(product.id, () => product);
    }
    _saveToPrefs();
    notifyListeners();
  }

  void setTargetPriceAlert(String productId, double targetPrice) {
    _targetPriceAlerts[productId] = targetPrice;
    _saveToPrefs();
    notifyListeners();
  }

  void removeTargetPriceAlert(String productId) {
    _targetPriceAlerts.remove(productId);
    _saveToPrefs();
    notifyListeners();
  }

  void toggleStockAlert(String productId) {
    if (_stockAlerts.contains(productId)) {
      _stockAlerts.remove(productId);
    } else {
      _stockAlerts.add(productId);
    }
    _saveToPrefs();
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.remove(productId);
    _targetPriceAlerts.remove(productId);
    _stockAlerts.remove(productId);
    _saveToPrefs();
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _targetPriceAlerts.clear();
    _stockAlerts.clear();
    _saveToPrefs();
    notifyListeners();
  }
}
