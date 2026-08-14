import '../models/product.dart';
import '../models/cart_item.dart';

enum CartHealthStatus { excellent, good, needsAttention }

class CartOptimizationInsight {
  final String message;
  final String type; // "success", "warning", "info", "offer"
  final double potentialSaving;

  CartOptimizationInsight({
    required this.message,
    required this.type,
    this.potentialSaving = 0.0,
  });
}

class CartHealthReport {
  final CartHealthStatus status;
  final List<CartOptimizationInsight> insights;
  final double totalBeforeOptimization;
  final double totalAfterOptimization;

  CartHealthReport({
    required this.status,
    required this.insights,
    required this.totalBeforeOptimization,
    required this.totalAfterOptimization,
  });

  double get totalPotentialSaving => totalBeforeOptimization - totalAfterOptimization;
}

class CartIntelligenceService {
  final double freeDeliveryThreshold = 500.0; 

  Future<CartHealthReport> analyzeCart(List<CartItem> items) async {
    List<CartOptimizationInsight> insights = [];
    CartHealthStatus status = CartHealthStatus.excellent;
    
    double totalValue = 0.0;
    bool hasOutOfStock = false;
    
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final product = item.product;
      
      totalValue += product.pricing.currentPrice * item.quantity;
      
      if (product.inventory.stock < item.quantity) {
        hasOutOfStock = true;
        insights.add(CartOptimizationInsight(
          message: "${product.name} needs attention: Only ${product.inventory.stock} left in stock.",
          type: "warning"
        ));
      }
    }

    if (hasOutOfStock) {
      status = CartHealthStatus.needsAttention;
    }

    if (totalValue >= freeDeliveryThreshold) {
      insights.add(CartOptimizationInsight(
        message: "Free delivery unlocked",
        type: "success"
      ));
    } else if (totalValue > 0) {
      double needed = freeDeliveryThreshold - totalValue;
      insights.add(CartOptimizationInsight(
        message: "Add ₹${needed.toInt()} more for free delivery",
        type: "info"
      ));
    }

    bool allCompatible = true;
    for (int i = 0; i < items.length; i++) {
      for (int j = i + 1; j < items.length; j++) {
        Product p1 = items[i].product;
        Product p2 = items[j].product;
        
        if (p1.categoryId == 'phones' && p2.categoryId == 'cases') {
           bool isCompatible = p2.compatibility.any((c) => c.productId == p1.id);
           if (!isCompatible && p2.compatibility.isNotEmpty) {
             allCompatible = false;
             insights.add(CartOptimizationInsight(
                message: "${p2.name} might not be compatible with ${p1.name}",
                type: "warning"
             ));
             status = CartHealthStatus.needsAttention;
           }
        }
      }
    }

    if (allCompatible && !hasOutOfStock && items.isNotEmpty) {
      insights.add(CartOptimizationInsight(
        message: "All selected products are compatible",
        type: "success"
      ));
    }

    double potentialSaving = 0.0;
    if (totalValue > 2000) {
      potentialSaving = 200; 
      insights.add(CartOptimizationInsight(
        message: "Best coupon applied: SAVE200",
        type: "offer",
        potentialSaving: potentialSaving
      ));
    }

    return CartHealthReport(
      status: status,
      insights: insights,
      totalBeforeOptimization: totalValue,
      totalAfterOptimization: totalValue - potentialSaving,
    );
  }
}
