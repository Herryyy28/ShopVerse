import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopverse/models/cart_item.dart';
import 'package:shopverse/models/product.dart';

class CartProvider with ChangeNotifier {
  Map<String, CartItem> _items = {};

  CartProvider() {
    _loadFromPrefs();
  }

  Map<String, CartItem> get items => {..._items};

  int get itemCount => _items.length;

  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.product.price * cartItem.quantity;
    });
    return total;
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = json.encode(_items.map((key, value) => MapEntry(key, value.toJson())));
    await prefs.setString('cart_data', data);
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('cart_data')) return;
    
    final data = json.decode(prefs.getString('cart_data')!) as Map<String, dynamic>;
    _items = data.map((key, value) => MapEntry(key, CartItem.fromJson(value)));
    notifyListeners();
  }

  bool addItem(Product product) {
    if (product.stock <= 0) return false;

    if (_items.containsKey(product.id)) {
      if (_items[product.id]!.quantity >= product.stock) {
        return false;
      }
      _items.update(
        product.id,
        (existingCartItem) => CartItem(
          product: existingCartItem.product,
          quantity: existingCartItem.quantity + 1,
        ),
      );
    } else {
      _items.putIfAbsent(
        product.id,
        () => CartItem(product: product),
      );
    }
    _saveToPrefs();
    notifyListeners();
    return true;
  }

  bool addItemWithQuantity(Product product, int quantity) {
    if (quantity <= 0) return false;
    if (product.stock <= 0) return false;

    if (_items.containsKey(product.id)) {
      int newQty = _items[product.id]!.quantity + quantity;
      if (newQty > product.stock) newQty = product.stock;
      
      _items.update(
        product.id,
        (existingCartItem) => CartItem(
          product: existingCartItem.product,
          quantity: newQty,
        ),
      );
    } else {
      int qty = quantity > product.stock ? product.stock : quantity;
      _items.putIfAbsent(
        product.id,
        () => CartItem(product: product, quantity: qty),
      );
    }
    _saveToPrefs();
    notifyListeners();
    return true;
  }

  void removeItem(String productId) {
    _items.remove(productId);
    _saveToPrefs();
    notifyListeners();
  }

  void removeSingleItem(String productId) {
    if (!_items.containsKey(productId)) {
      return;
    }
    if (_items[productId]!.quantity > 1) {
      _items.update(
        productId,
        (existingCartItem) => CartItem(
          product: existingCartItem.product,
          quantity: existingCartItem.quantity - 1,
        ),
      );
    } else {
      _items.remove(productId);
    }
    _saveToPrefs();
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _saveToPrefs();
    notifyListeners();
  }
}
