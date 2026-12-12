class ReviewModel {
  final int? id;
  final int productId;
  final String subject;
  final String review;
  final double rating;
  final DateTime createdAt;

  /// Reviewer display name from the API (e.g. "Amaka O."), if provided.
  final String? userName;

  /// Shopper photo URLs (up to 3).
  final List<String> photos;

  ReviewModel({
    this.id,
    required this.productId,
    required this.subject,
    required this.review,
    required this.rating,
    required this.createdAt,
    this.userName,
    this.photos = const [],
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as int?,
      productId: json['product'] as int,
      subject: json['subject'] as String? ?? '',
      review: json['review'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(json['created_date'] as String),
      userName: json['user_name'] as String?,
      photos: (json['photos'] as List? ?? []).map((p) => '$p').toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': productId,
      'subject': subject,
      'review': review,
      'rating': rating,
      'created_date': createdAt.toIso8601String(),
    };
  }
}