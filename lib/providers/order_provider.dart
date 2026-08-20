import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shopverse/models/order_model.dart';
import 'package:shopverse/models/cart_item.dart';
import 'package:shopverse/models/product.dart';

class OrderProvider with ChangeNotifier {
  List<OrderModel> _orders = [];
  StreamSubscription<QuerySnapshot>? _orderSubscription;

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  FirebaseAuth get _auth => FirebaseAuth.instance;

  List<OrderModel> get orders => [..._orders];

  /// All orders regardless of status (admin view)
  List<OrderModel> get allOrders => [..._orders];

  /// Active orders for delivery panel (not yet delivered)
  List<OrderModel> get deliveryOrders => _orders
      .where(
        (o) =>
            o.status == OrderStatus.ready_for_pickup ||
            o.status == OrderStatus.assigned ||
            o.status == OrderStatus.picked_up ||
            o.status == OrderStatus.out_for_delivery,
      )
      .toList();

  /// Orders for the currently authenticated seller (filtered by sellerId).
  /// Note: The original OrderModel doesn't have a top-level sellerId, so we
  /// filter orders where at least one item belongs to this seller.
  /// In a future update, we should migrate the schema to include `sellerIds: List<String>`.
  List<OrderModel> get sellerOrders {
    final currentSellerId =
        _auth.currentUser?.uid ?? 'seller_user'; // fallback for demo
    return _orders
        .where((order) {
          return order.items.any(
            (item) => item.product.seller.id == currentSellerId,
          );
        })
        .map((order) {
          // Create a copy of the order containing ONLY this seller's items
          // (so they don't see another seller's items in a multi-seller cart order)
          return order.copyWith(
            items: order.items
                .where((item) => item.product.seller.id == currentSellerId)
                .toList(),
          );
        })
        .toList();
  }

  OrderProvider() {
    _initLiveStream();
  }

  /// Initialize with admin-level stream (all orders).
  /// Call [listenAsUser] after login for user-specific filtering.
  Future<void> _initLiveStream() async {
    try {
      if (Firebase.apps.isEmpty) {
        _loadMockOrders();
        return;
      }
      _listenToAllOrders();
    } catch (e) {
      debugPrint('OrderProvider stream init failed: $e');
      _loadMockOrders();
    }
  }

  /// Admin & Delivery: listen to ALL orders in real-time.
  void _listenToAllOrders() {
    _orderSubscription?.cancel();
    _orderSubscription = _firestore
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
          (snapshot) {
            _orders = snapshot.docs
                .map((doc) => OrderModel.fromJson(doc.data()))
                .toList();
            notifyListeners();
          },
          onError: (e) {
            debugPrint('Orders stream error: $e');
          },
        );
  }

  /// Customer: listen only to their own orders.
  void listenAsUser(String userId) {
    if (Firebase.apps.isEmpty) return;
    _orderSubscription?.cancel();
    _orderSubscription = _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen(
          (snapshot) {
            final docs = snapshot.docs
                .map((doc) => OrderModel.fromJson(doc.data()))
                .toList();
            docs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
            _orders = docs;
            notifyListeners();
          },
          onError: (e) {
            debugPrint('User orders stream error: $e');
          },
        );
  }

  /// Delivery agent: listen to active (non-delivered) orders in real-time.
  void listenAsDelivery() {
    if (Firebase.apps.isEmpty) return;
    _orderSubscription?.cancel();
    _orderSubscription = _firestore
        .collection('orders')
        .where('status', whereIn: ['ready_for_pickup', 'assigned', 'picked_up', 'out_for_delivery'])
        .snapshots()
        .listen(
          (snapshot) {
            final docs = snapshot.docs
                .map((doc) => OrderModel.fromJson(doc.data()))
                .toList();
            docs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
            _orders = docs;
            notifyListeners();
          },
          onError: (e) {
            debugPrint('Delivery orders stream error: $e');
          },
        );
  }

  /// Switch back to admin (all-orders) stream.
  void listenAsAdmin() {
    if (Firebase.apps.isEmpty) return;
    _listenToAllOrders();
  }

  /// Seller: listen to orders that contain at least one product owned by this seller.
  /// Due to current schema limitations, we have to listen to all active orders
  /// and filter them locally. In production with thousands of orders,
  /// the schema MUST be updated to `sellerIds: arrayContains: sellerId`.
  void listenAsSeller(String sellerId) {
    if (Firebase.apps.isEmpty) {
      _loadMockOrders();
      return;
    }

    _orderSubscription?.cancel();
    _orderSubscription = _firestore
        .collection('orders')
        // Ideally we'd use array-contains on a top-level sellerIds array here.
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
          (snapshot) {
            final allDocs = snapshot.docs
                .map((doc) => OrderModel.fromJson(doc.data()))
                .toList();

            // Filter out orders that don't contain this seller's products
            _orders = allDocs
                .where(
                  (order) => order.items.any(
                    (item) => item.product.seller.id == sellerId,
                  ),
                )
                .toList();

            notifyListeners();
          },
          onError: (e) {
            debugPrint('Seller orders stream error: $e');
          },
        );
  }

  @override
  void dispose() {
    _orderSubscription?.cancel();
    super.dispose();
  }

  void _loadMockOrders() {
    _orders = [
      OrderModel(
        id: 'ORD-8821',
        userId: 'u1',
        items: [
          CartItem(
            product: Product(
              id: 'p0',
              name: 'Neon Velocity G7',
              price: 1890.0,
              imageUrl:
                  'https://images.unsplash.com/photo-1605405748283-9463ae74c65e?w=200',
              category: 'Shoes',
              description: 'Awesome sneakers',
              rating: 4.5,
              reviews: 120,
            ),
            quantity: 1,
          ),
          CartItem(
            product: Product(
              id: 'p1',
              name: 'Sport Socks',
              price: 130.0,
              imageUrl:
                  'https://images.unsplash.com/photo-1582966772680-860e372bb558?w=200',
              category: 'Accessories',
              description: 'Comfortable socks',
              rating: 4.0,
              reviews: 40,
            ),
            quantity: 2,
          ),
        ],
        totalAmount: 2150.0,
        deliveryFee: 25.0,
        tax: 15.0,
        deliveryAddress: '123 Main St, Apartment 4B\nNew York, NY 10001',
        status: OrderStatus.packed,
        paymentMethod: 'Credit Card (Stripe)',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      OrderModel(
        id: 'ORD-7742',
        userId: 'u1',
        items: [
          CartItem(
            product: Product(
              id: 'p2',
              name: 'Amul Taaza 1L',
              price: 135.0,
              imageUrl:
                  'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=200',
              category: 'Grocery',
              description: 'Fresh milk',
              rating: 4.8,
              reviews: 200,
            ),
            quantity: 4,
          ),
        ],
        totalAmount: 540.0,
        deliveryFee: 10.0,
        tax: 0.0,
        deliveryAddress: '123 Main St, Apartment 4B\nNew York, NY 10001',
        status: OrderStatus.delivered,
        paymentMethod: 'Wallet',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
    notifyListeners();
  }

  Future<void> fetchOrders() async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .orderBy('createdAt', descending: true)
          .get();
      _orders = snapshot.docs
          .map((doc) => OrderModel.fromJson(doc.data()))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching orders: $e');
      if (_orders.isEmpty) _loadMockOrders();
    }
  }

  /// Updates order status in Firestore — all listeners (admin, user, delivery)
  /// see the change instantly via their active streams.
  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;

    final current = _orders[idx];
    final originalStatus = current.status;

    // Generate OTP if transitioning to out_for_delivery
    String? generatedOtp;
    if (newStatus == OrderStatus.out_for_delivery) {
      generatedOtp = (100000 + DateTime.now().millisecond % 900000).toString();
    }

    // Optimistic local update
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index >= 0) {
      final current = _orders[index];
      _orders[index] = OrderModel(
        id: current.id,
        userId: current.userId,
        items: current.items,
        totalAmount: current.totalAmount,
        deliveryFee: current.deliveryFee,
        tax: current.tax,
        discount: current.discount,
        deliveryAddress: current.deliveryAddress,
        status: newStatus,
        paymentMethod: current.paymentMethod,
        createdAt: current.createdAt,
        trackingId: current.trackingId,
        deliveryOtp: generatedOtp ?? current.deliveryOtp,
        deliveryLat: current.deliveryLat,
        deliveryLng: current.deliveryLng,
      );
      notifyListeners();
    }

    // Sync to Firestore — triggers all active streams
    try {
      if (Firebase.apps.isNotEmpty) {
        final updates = <String, dynamic>{
          'status': newStatus.toString().split('.').last,
          'updatedAt': FieldValue.serverTimestamp(),
        };
        if (generatedOtp != null) {
          updates['deliveryOtp'] = generatedOtp;
        }
        await _firestore.collection('orders').doc(orderId).update(updates);
      }
    } catch (e) {
      debugPrint('Error syncing status to Firebase: $e');

      // Rollback optimistic update
      final rollbackIdx = _orders.indexWhere((o) => o.id == orderId);
      if (rollbackIdx != -1) {
        final rbCurrent = _orders[rollbackIdx];
        _orders[rollbackIdx] = OrderModel(
          id: rbCurrent.id,
          userId: rbCurrent.userId,
          items: rbCurrent.items,
          totalAmount: rbCurrent.totalAmount,
          deliveryFee: rbCurrent.deliveryFee,
          tax: rbCurrent.tax,
          discount: rbCurrent.discount,
          deliveryAddress: rbCurrent.deliveryAddress,
          status: originalStatus,
          paymentMethod: rbCurrent.paymentMethod,
          createdAt: rbCurrent.createdAt,
          trackingId: rbCurrent.trackingId,
          deliveryOtp: current.deliveryOtp, // revert to what it was
          deliveryLat: rbCurrent.deliveryLat,
          deliveryLng: rbCurrent.deliveryLng,
        );
        notifyListeners();
      }
      rethrow;
    }
  }

  /// Verifies the 6-digit OTP provided by the customer to complete delivery
  Future<bool> verifyAndDeliverOrder(String orderId, String inputOtp) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index < 0) return false;

    final order = _orders[index];
    if (order.deliveryOtp == inputOtp) {
      await updateOrderStatus(orderId, OrderStatus.delivered);
      return true;
    }
    return false;
  }

  Stream<List<OrderModel>> get ordersStream {
    try {
      if (Firebase.apps.isEmpty) return Stream.value(_orders);
      return _firestore
          .collection('orders')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs
                .map((doc) => OrderModel.fromJson(doc.data()))
                .toList();
          });
    } catch (e) {
      return Stream.value(_orders);
    }
  }

  Future<String> addOrder({
    required List<CartItem> items,
    required double totalAmount,
    required double deliveryFee,
    required double tax,
    required double discount,
    required String deliveryAddress,
    required String paymentMethod,
  }) async {
    final orderId =
        'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
    final newOrder = OrderModel(
      id: orderId,
      userId: Firebase.apps.isNotEmpty
          ? _auth.currentUser?.uid ?? 'guest'
          : 'guest',
      items: items,
      totalAmount: totalAmount,
      deliveryFee: deliveryFee,
      tax: tax,
      discount: discount,
      deliveryAddress: deliveryAddress,
      status: OrderStatus.confirmed,
      paymentMethod: paymentMethod,
      createdAt: DateTime.now(),
    );

    // Optimistic local insert
    _orders.insert(0, newOrder);
    notifyListeners();

    // Write to Firestore — admin and delivery streams pick it up immediately
    try {
      if (Firebase.apps.isNotEmpty) {
        await _firestore
            .collection('orders')
            .doc(orderId)
            .set(newOrder.toJson());
      }
    } catch (e) {
      debugPrint('Error saving order to Firebase: $e');
      // Rollback optimistic update
      _orders.removeWhere((o) => o.id == orderId);
      notifyListeners();
      rethrow;
    }
    return orderId;
  }
}
