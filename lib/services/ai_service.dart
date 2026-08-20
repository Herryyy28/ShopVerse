import '../models/product.dart';

class ShoppingWorkflowStep {
  final String title;
  final String description;
  final bool isComplete;

  ShoppingWorkflowStep({
    required this.title,
    required this.description,
    this.isComplete = false,
  });
}

class ShoppingAgentResponse {
  final List<ShoppingWorkflowStep> workflow;
  final String recommendationReason;
  final Product? bestForYou;
  final double budget;

  ShoppingAgentResponse({
    required this.workflow,
    required this.recommendationReason,
    this.bestForYou,
    required this.budget,
  });
}

class ShoppingPlanItem {
  final Product product;
  final String category; // Essential, Recommended, Optional
  final bool isSelected;

  ShoppingPlanItem({
    required this.product,
    required this.category,
    this.isSelected = true,
  });
}

class ShoppingPlan {
  final String title;
  final List<ShoppingPlanItem> items;

  ShoppingPlan({required this.title, required this.items});

  int get selectedCount => items.where((i) => i.isSelected).length;
  double get estimatedTotal => items
      .where((i) => i.isSelected)
      .fold(0, (sum, item) => sum + item.product.pricing.currentPrice);
}

class DecisionScore {
  final Product product;
  final int score;
  final String label; // e.g. "BEST FOR YOU", "BEST VALUE"
  final Map<String, int> priorityBreakdown;

  DecisionScore({
    required this.product,
    required this.score,
    required this.label,
    required this.priorityBreakdown,
  });
}

class AIService {
  // 6. Improve "Personal Shopping Agent" (Workflow)
  static Future<ShoppingAgentResponse> executeShoppingWorkflow(
    String userQuery,
    List<Product> allProducts,
  ) async {
    // Mocking the workflow based on user query "I need a laptop for coding under 70,000"
    await Future.delayed(const Duration(seconds: 2));

    Product? recommended = allProducts.isNotEmpty ? allProducts.first : null;

    return ShoppingAgentResponse(
      budget: 70000,
      workflow: [
        ShoppingWorkflowStep(
          title: "UNDERSTAND",
          description: "Budget: ₹70,000 | Use: Coding | Priority: Performance",
          isComplete: true,
        ),
        ShoppingWorkflowStep(
          title: "SEARCH",
          description: "Scanning 150+ laptops",
          isComplete: true,
        ),
        ShoppingWorkflowStep(
          title: "FILTER",
          description: "Removing options under 16GB RAM",
          isComplete: true,
        ),
        ShoppingWorkflowStep(
          title: "COMPARE",
          description: "Analyzing processor benchmarks",
          isComplete: true,
        ),
        ShoppingWorkflowStep(
          title: "CHECK DELIVERY",
          description: "Verifying delivery times",
          isComplete: true,
        ),
        ShoppingWorkflowStep(
          title: "RECOMMEND",
          description: "Found the perfect match",
          isComplete: true,
        ),
      ],
      recommendationReason:
          "✓ 16GB RAM\n✓ Strong processor\n✓ 1TB SSD\n✓ Within budget\n✓ Delivery tomorrow",
      bestForYou: recommended,
    );
  }

  // 8. Improve Complete My Need
  static Future<ShoppingPlan> generateShoppingPlan(
    String need,
    List<Product> allProducts,
  ) async {
    await Future.delayed(const Duration(seconds: 2));

    // Mock response for "I am setting up a home office."
    return ShoppingPlan(
      title: "HOME OFFICE",
      items: allProducts.take(6).map((p) {
        String cat = "Optional";
        if (allProducts.indexOf(p) < 2) {
          cat = "Essential";
        } else if (allProducts.indexOf(p) < 4) {
          cat = "Recommended";
        }
        return ShoppingPlanItem(
          product: p,
          category: cat,
          isSelected: cat != "Optional",
        );
      }).toList(),
    );
  }

  // 7. Improve Decision Mode
  static Future<List<DecisionScore>> calculateDecisionScores(
    List<Product> products,
    Map<String, int> userPriorities,
  ) async {
    await Future.delayed(const Duration(seconds: 1));

    // userPriorities e.g., {'Performance': 40, 'Price': 30, 'Battery': 20, 'Brand': 10}
    List<DecisionScore> scores = [];

    for (int i = 0; i < products.length; i++) {
      // Mock logic
      int baseScore = 91 - (i * 4); // 91, 87, 83...
      String label = i == 0
          ? "BEST FOR YOU"
          : (i == 1 ? "BEST VALUE" : "PREMIUM PICK");

      scores.add(
        DecisionScore(
          product: products[i],
          score: baseScore,
          label: label,
          priorityBreakdown:
              userPriorities, // in real app, these are weighted actuals
        ),
      );
    }
    return scores;
  }

  // 5. Review Intelligence
  static Future<Map<String, List<String>>> summarizeReviews(
    String productId,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    return {
      "likes": [
        "Battery easily lasts all day",
        "Smooth performance for gaming",
        "Bright and crisp display",
      ],
      "complaints": [
        "Camera struggles in low light",
        "A bit heavy to hold with one hand",
      ],
    };
  }

  // Backwards compatibility for existing UI
  static Future<List<String>> getSearchSuggestions(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return ['Smart home devices', 'Ergonomic office chairs'];
  }

  // Image analysis for visual search
  static Future<List<String>> analyzeImage(String imagePath) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return ['Running Shoes', 'Sneakers', 'Sportswear'];
  }

  // Recommendations for Home Screen
  static List<Product> getRecommendations(List<Product> allProducts) {
    if (allProducts.isEmpty) return [];
    return allProducts.reversed.take(6).toList();
  }

  // Frequently Bought Together for Product Details
  static List<Product> getFrequentlyBoughtTogether(
    Product product,
    List<Product> allProducts,
  ) {
    return allProducts.where((p) => p.id != product.id).take(3).toList();
  }

  // Size Recommendation for Variant Selector
  static Future<String> getSizeRecommendation(
    String productId,
    Map<String, dynamic> userSpecs,
  ) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return "Based on buyer reviews, this product fits true to size.";
  }

  // Product Comparison Summary
  static Future<List<String>> getProductComparison(
    String p1Id,
    String p2Id,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      'Offers 15% better battery endurance in real-world testing',
      'Higher peak screen brightness for outdoor usage',
      'Comes with 1-year extra brand warranty coverage',
      'Priced ₹2,000 below category alternative',
    ];
  }

  // Budget Suggestion for Product Details
  static Future<String> getBudgetSuggestion(
    double price,
    String category,
  ) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return "This price is 8% below the 30-day market average for $category.";
  }

  // 12. Gujarati + Hindi + English Natural Query Parser
  static NaturalSearchFilter parseNaturalSearchQuery(String rawQuery) {
    String q = rawQuery.toLowerCase().trim();
    double? budget;
    String language = 'en';

    // Check for Gujarati ("ni andar", "thi ocha", etc.)
    final gujRegex = RegExp(
      r'(?:₹|rs\.?|rupees?)?\s*(\d+(?:,\d+)?)\s*(?:ni\s*andar|thi\s*ocha|andar)',
    );
    final gujMatch = gujRegex.firstMatch(q);
    if (gujMatch != null) {
      budget = double.tryParse(gujMatch.group(1)!.replaceAll(',', ''));
      q = q.replaceAll(gujMatch.group(0)!, '').trim();
      language = 'gu';
    }

    // Check for Hindi ("ke andar", "se kam", "rupaye me")
    if (budget == null) {
      final hiRegex = RegExp(
        r'(?:₹|rs\.?|rupaye?|rupees?)?\s*(\d+(?:,\d+)?)\s*(?:ke\s*andar|se\s*kam|me\s*achha|tak)',
      );
      final hiMatch = hiRegex.firstMatch(q);
      if (hiMatch != null) {
        budget = double.tryParse(hiMatch.group(1)!.replaceAll(',', ''));
        q = q.replaceAll(hiMatch.group(0)!, '').trim();
        language = 'hi';
      }
    }

    // Check for English ("under 2000", "below 2000", "less than 2000")
    if (budget == null) {
      final enRegex = RegExp(
        r'(?:under|below|less\s*than)\s*(?:₹|rs\.?|inr)?\s*(\d+(?:,\d+)?)',
      );
      final enMatch = enRegex.firstMatch(q);
      if (enMatch != null) {
        budget = double.tryParse(enMatch.group(1)!.replaceAll(',', ''));
        q = q.replaceAll(enMatch.group(0)!, '').trim();
        language = 'en';
      }
    }

    // Clean up trailing/leading filler words like "achha", "sasta", "best", etc.
    q = q
        .replaceAll(
          RegExp(
            r'\b(achhe|achha|sasta|best|good|top|show|me|chahiye|joiye)\b',
          ),
          '',
        )
        .trim();

    return NaturalSearchFilter(
      cleanKeyword: q.isEmpty ? rawQuery : q,
      maxBudget: budget,
      detectedLanguage: language,
    );
  }
}

class NaturalSearchFilter {
  final String cleanKeyword;
  final double? maxBudget;
  final String detectedLanguage; // 'gu', 'hi', 'en'

  NaturalSearchFilter({
    required this.cleanKeyword,
    this.maxBudget,
    required this.detectedLanguage,
  });
}
