// lib/models/review.dart
class Review {
  final String username;
  final int rating;
  final String comment;
  final int? placeId;
  final String? placeName;

  Review({
    required this.username,
    required this.rating,
    required this.comment,
    this.placeId,
    this.placeName,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      username: json['username'] as String? ?? '',
      rating: json['rating'] as int? ?? 0,
      comment: json['comment'] as String? ?? '',
      placeId: json['place_id'] as int?,
      placeName: json['place_name'] as String?,
    );
  }
}