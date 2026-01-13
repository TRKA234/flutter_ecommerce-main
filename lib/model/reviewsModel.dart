class ReviewModel {
  final int productId;
  final String review;
  final int rating;

  ReviewModel({required this.productId, required this.review, required this.rating});

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      // Sesuai key di Flask: "product_id"
      productId: json['product_id'] ?? 0,
      review: json['review'] ?? '',
      rating: json['rating'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "product_id": productId,
      "review": review,
      "rating": rating,
    };
  }
}