// lib/models/place.dart
class Place {
  final int id;
  final String name;
  final String category;
  final int stars;
  final String address;
  final double lat;
  final double lng;
  final double rating;
  final int priceMin;
  final int priceMax;
  final String description;
  final String photoUrl;
  final String phone;
  final String website;
  final String workingHours;

  Place({
    required this.id,
    required this.name,
    required this.category,
    required this.stars,
    required this.address,
    required this.lat,
    required this.lng,
    required this.rating,
    required this.priceMin,
    required this.priceMax,
    required this.description,
    required this.photoUrl,
    required this.phone,
    required this.website,
    required this.workingHours,
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      stars: json['stars'] as int? ?? 0,
      address: json['address'] as String? ?? '',
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      priceMin: json['price_min'] as int? ?? 0,
      priceMax: json['price_max'] as int? ?? 0,
      description: json['description'] as String? ?? '',
      photoUrl: json['photo_url'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      website: json['website'] as String? ?? '',
      workingHours: json['working_hours'] as String? ?? '',
    );
  }
}