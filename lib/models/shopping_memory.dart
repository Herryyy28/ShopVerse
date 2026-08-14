class ShoppingMemory {
  final String userId;
  final List<String> favoriteBrands;
  final double typicalBudgetMin;
  final double typicalBudgetMax;
  final Map<String, String> preferredSizes; // e.g., {'shirts': 'L', 'shoes': '10'}
  final List<String> recentCategories;
  final bool isPersonalizationEnabled;
  final DateTime lastUpdated;

  ShoppingMemory({
    required this.userId,
    this.favoriteBrands = const [],
    this.typicalBudgetMin = 0.0,
    this.typicalBudgetMax = 5000.0,
    this.preferredSizes = const {},
    this.recentCategories = const [],
    this.isPersonalizationEnabled = true,
    required this.lastUpdated,
  });

  factory ShoppingMemory.fromJson(Map<String, dynamic> json) => ShoppingMemory(
    userId: json['userId'] ?? '',
    favoriteBrands: (json['favoriteBrands'] as List?)?.map((e) => e.toString()).toList() ?? [],
    typicalBudgetMin: (json['typicalBudgetMin'] ?? 0.0).toDouble(),
    typicalBudgetMax: (json['typicalBudgetMax'] ?? 5000.0).toDouble(),
    preferredSizes: (json['preferredSizes'] as Map?)?.map((k, v) => MapEntry(k.toString(), v.toString())) ?? {},
    recentCategories: (json['recentCategories'] as List?)?.map((e) => e.toString()).toList() ?? [],
    isPersonalizationEnabled: json['isPersonalizationEnabled'] ?? true,
    lastUpdated: json['lastUpdated'] != null ? DateTime.parse(json['lastUpdated']) : DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'favoriteBrands': favoriteBrands,
    'typicalBudgetMin': typicalBudgetMin,
    'typicalBudgetMax': typicalBudgetMax,
    'preferredSizes': preferredSizes,
    'recentCategories': recentCategories,
    'isPersonalizationEnabled': isPersonalizationEnabled,
    'lastUpdated': lastUpdated.toIso8601String(),
  };
}
