import 'package:flutter/foundation.dart';
import '../models/price_history.dart';
import '../models/product.dart';

enum PriceTrend { rising, falling, stable }

class PriceInsight {
  final double currentPrice;
  final double average30Day;
  final double recentLow;
  final double recentHigh;
  final PriceTrend trend;
  final String recommendation; // e.g. "BUY NOW", "WATCH"
  final String reasoning;

  PriceInsight({
    required this.currentPrice,
    required this.average30Day,
    required this.recentLow,
    required this.recentHigh,
    required this.trend,
    required this.recommendation,
    required this.reasoning,
  });
}

class PriceIntelligenceService {
  // In a real app, this would fetch from Firebase
  // e.g. FirebaseFirestore.instance.collection('products').doc(productId).collection('price_history')
  Future<List<PriceHistoryRecord>> getPriceHistory(String productId) async {
    // Mock implementation for UI development
    return [
      PriceHistoryRecord(id: '1', productId: productId, price: 27999, timestamp: DateTime.now().subtract(const Duration(days: 30))),
      PriceHistoryRecord(id: '2', productId: productId, price: 27500, timestamp: DateTime.now().subtract(const Duration(days: 20))),
      PriceHistoryRecord(id: '3', productId: productId, price: 28000, timestamp: DateTime.now().subtract(const Duration(days: 15))),
      PriceHistoryRecord(id: '4', productId: productId, price: 23999, timestamp: DateTime.now().subtract(const Duration(days: 5))),
      PriceHistoryRecord(id: '5', productId: productId, price: 24999, timestamp: DateTime.now()),
    ];
  }

  Future<PriceInsight> analyzePrice(Product product) async {
    final history = await getPriceHistory(product.id);
    
    if (history.isEmpty) {
      return PriceInsight(
        currentPrice: product.pricing.currentPrice,
        average30Day: product.pricing.currentPrice,
        recentLow: product.pricing.currentPrice,
        recentHigh: product.pricing.currentPrice,
        trend: PriceTrend.stable,
        recommendation: "BUY NOW",
        reasoning: "Not enough price history to determine a trend.",
      );
    }

    // Sort by timestamp ascending
    history.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    double sum = 0;
    double minPrice = history.first.price;
    double maxPrice = history.first.price;

    for (var record in history) {
      sum += record.price;
      if (record.price < minPrice) minPrice = record.price;
      if (record.price > maxPrice) maxPrice = record.price;
    }

    final double average = sum / history.length;
    final double currentPrice = product.pricing.currentPrice;

    PriceTrend trend;
    if (history.length > 1) {
      final double recentPrice = history[history.length - 2].price;
      if (currentPrice < recentPrice - (recentPrice * 0.02)) {
        trend = PriceTrend.falling;
      } else if (currentPrice > recentPrice + (recentPrice * 0.02)) {
        trend = PriceTrend.rising;
      } else {
        trend = PriceTrend.stable;
      }
    } else {
      trend = PriceTrend.stable;
    }

    String recommendation;
    String reasoning;

    if (currentPrice <= average * 0.95) { // 5% below average
      recommendation = "BUY NOW";
      reasoning = "Current price is significantly below its recent average.";
    } else if (trend == PriceTrend.falling) {
      recommendation = "WATCH";
      reasoning = "Recent prices have been decreasing. Wait for a better deal.";
    } else if (currentPrice >= maxPrice * 0.98) {
      recommendation = "WAIT";
      reasoning = "Price is currently near its highest. We recommend waiting.";
    } else {
      recommendation = "BUY NOW";
      reasoning = "Price is stable and close to average.";
    }

    return PriceInsight(
      currentPrice: currentPrice,
      average30Day: average,
      recentLow: minPrice,
      recentHigh: maxPrice,
      trend: trend,
      recommendation: recommendation,
      reasoning: reasoning,
    );
  }

  Future<void> setPriceTarget(String productId, double targetPrice) async {
    // Save to user's tracked prices in backend
    // When price drops below targetPrice, backend sends push notification
    debugPrint('Price target set for $productId at $targetPrice');
  }
}
