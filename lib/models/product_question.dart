class ProductQuestion {
  final String id;
  final String productId;
  final String question;
  final String? answer;
  final String askedBy; // user id
  final String? answeredBy; // user/seller id
  final int helpfulCount;
  final DateTime createdAt;
  final DateTime? answeredAt;

  ProductQuestion({
    required this.id,
    required this.productId,
    required this.question,
    this.answer,
    required this.askedBy,
    this.answeredBy,
    this.helpfulCount = 0,
    required this.createdAt,
    this.answeredAt,
  });

  factory ProductQuestion.fromJson(Map<String, dynamic> json) => ProductQuestion(
    id: json['id'] ?? '',
    productId: json['productId'] ?? '',
    question: json['question'] ?? '',
    answer: json['answer'],
    askedBy: json['askedBy'] ?? '',
    answeredBy: json['answeredBy'],
    helpfulCount: json['helpfulCount'] ?? 0,
    createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    answeredAt: json['answeredAt'] != null ? DateTime.parse(json['answeredAt']) : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'productId': productId,
    'question': question,
    if (answer != null) 'answer': answer,
    'askedBy': askedBy,
    if (answeredBy != null) 'answeredBy': answeredBy,
    'helpfulCount': helpfulCount,
    'createdAt': createdAt.toIso8601String(),
    if (answeredAt != null) 'answeredAt': answeredAt!.toIso8601String(),
  };
}
