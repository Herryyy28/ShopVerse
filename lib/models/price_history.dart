class PriceHistoryRecord {
  final String id;
  final String productId;
  final double price;
  final DateTime timestamp;

  PriceHistoryRecord({
    required this.id,
    required this.productId,
    required this.price,
    required this.timestamp,
  });

  factory PriceHistoryRecord.fromJson(Map<String, dynamic> json) => PriceHistoryRecord(
    id: json['id'] ?? '',
    productId: json['productId'] ?? '',
    price: (json['price'] ?? 0.0).toDouble(),
    timestamp: json['timestamp'] != null 
        ? DateTime.parse(json['timestamp']) 
        : DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'productId': productId,
    'price': price,
    'timestamp': timestamp.toIso8601String(),
  };
}
