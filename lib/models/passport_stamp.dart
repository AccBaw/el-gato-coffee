class PassportStamp {
  final String userId;
  final int productId;
  final DateTime collectedAt;
  final int totalPurchased;

  const PassportStamp({
    required this.userId,
    required this.productId,
    required this.collectedAt,
    required this.totalPurchased,
  });

  factory PassportStamp.fromJson(Map<String, dynamic> json) {
    return PassportStamp(
      userId: json['user_id'] as String,
      productId: (json['product_id'] as num).toInt(),
      collectedAt: DateTime.parse(json['collected_at'] as String).toLocal(),
      totalPurchased: (json['total_purchased'] as num).toInt(),
    );
  }
}
