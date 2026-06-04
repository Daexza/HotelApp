class HotelModel {
  final int id;
  final String name;
  final String category;
  final String location;
  final String province;
  final double rating;
  final int reviewCount;
  final String pricePerDay;
  final String description;
  final List<String> images;
  final List<String> amenities;

  HotelModel({
    required this.id,
    required this.name,
    required this.category,
    required this.location,
    required this.province,
    required this.rating,
    required this.reviewCount,
    required this.pricePerDay,
    required this.description,
    required this.images,
    required this.amenities,
  });

  factory HotelModel.fromJson(Map<String, dynamic> json) {
    return HotelModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      location: json['location'] ?? '',
      province: json['province'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      reviewCount: json['review_count'] ?? 0,
      pricePerDay: json['price_per_day'] ?? '0',
      description: json['description'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      amenities: List<String>.from(json['amenities'] ?? []),
    );
  }
}

class UserModel {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String address;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
    );
  }
}

class BookingModel {
  final int id;
  final int hotelId;
  final String hotelName;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final String status;
  final double totalPrice;

  BookingModel({
    required this.id,
    required this.hotelId,
    required this.hotelName,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.status,
    required this.totalPrice,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] ?? 0,
      hotelId: json['hotel_id'] ?? 0,
      hotelName: json['hotel_name'] ?? '',
      checkIn: DateTime.parse(json['check_in'] ?? DateTime.now().toString()),
      checkOut: DateTime.parse(json['check_out'] ?? DateTime.now().toString()),
      guests: json['guests'] ?? 0,
      status: json['status'] ?? '',
      totalPrice: (json['total_price'] ?? 0).toDouble(),
    );
  }
}

class ReviewModel {
  final int id;
  final String userName;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final String userImage;

  ReviewModel({
    required this.id,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    required this.userImage,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] ?? 0,
      userName: json['user_name'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      comment: json['comment'] ?? '',
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
      userImage: json['user_image'] ?? '',
    );
  }
}