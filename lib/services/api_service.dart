import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'https://script.google.com/macros/s/AKfycbw53aOLJOxS59zlITZMofbEJiUpuc29cFK4at34Kpt5vtNDHnzkDNvnQrCWfZ8kzTba_A/exec';

  // Login
  static Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl?path=login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        return {
          'status': 'ok',
          'data': data['data'],
          'message': 'Login berhasil',
        };
      } else {
        return {
          'status': 'error',
          'message': data['message'] ?? 'Login gagal',
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Gagal terhubung ke server: ${e.toString()}',
      };
    }
  }

  // Register
  static Future<Map<String, dynamic>> register(
    String username,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl?path=register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        return {
          'status': 'ok',
          'data': data['data'],
          'message': 'Registrasi berhasil',
        };
      } else {
        return {
          'status': 'error',
          'message': data['message'] ?? 'Registrasi gagal',
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Gagal terhubung ke server: ${e.toString()}',
      };
    }
  }

  // Get all places
  static Future<Map<String, dynamic>> getAllPlaces() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl?path=places'),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        return {
          'status': 'ok',
          'data': data['data'] ?? [],
          'count': data['count'] ?? 0,
        };
      } else {
        return {
          'status': 'error',
          'message': 'Gagal mengambil data',
          'data': [],
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Gagal terhubung ke server: ${e.toString()}',
        'data': [],
      };
    }
  }

  // Get places by category
  static Future<Map<String, dynamic>> getPlacesByCategory(
    String category,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl?path=places&category=$category'),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        return {
          'status': 'ok',
          'data': data['data'] ?? [],
          'count': data['count'] ?? 0,
        };
      } else {
        return {
          'status': 'error',
          'message': 'Gagal mengambil data',
          'data': [],
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Gagal terhubung ke server: ${e.toString()}',
        'data': [],
      };
    }
  }

  // Get place detail
  static Future<Map<String, dynamic>> getPlaceDetail(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl?path=place&id=$id'),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        return {
          'status': 'ok',
          'data': data['data'],
        };
      } else {
        return {
          'status': 'error',
          'message': 'Gagal mengambil detail',
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Gagal terhubung ke server: ${e.toString()}',
      };
    }
  }

  // Get reviews
  static Future<Map<String, dynamic>> getReviews(int placeId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl?path=get_reviews'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'place_id': placeId}),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        return {
          'status': 'ok',
          'data': data['data'] ?? [],
        };
      } else {
        return {
          'status': 'error',
          'message': 'Gagal mengambil review',
          'data': [],
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Gagal terhubung ke server: ${e.toString()}',
        'data': [],
      };
    }
  }

  // Add review
  static Future<Map<String, dynamic>> addReview({
    required int placeId,
    required String username,
    required int rating,
    required String comment,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl?path=add_review'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'place_id': placeId,
          'username': username,
          'rating': rating,
          'comment': comment,
        }),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        return {
          'status': 'ok',
          'message': 'Review berhasil ditambahkan',
        };
      } else {
        return {
          'status': 'error',
          'message': data['message'] ?? 'Gagal menambah review',
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Gagal terhubung ke server: ${e.toString()}',
      };
    }
  }

  // Toggle favorite
  static Future<Map<String, dynamic>> toggleFavorite({
    required int placeId,
    required String username,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl?path=toggle_favorite'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'place_id': placeId,
          'username': username,
        }),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        return {
          'status': 'ok',
          'favorited': data['favorited'] ?? false,
          'message': data['message'] ?? 'Berhasil update favorit',
        };
      } else {
        return {
          'status': 'error',
          'message': data['message'] ?? 'Gagal update favorit',
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Gagal terhubung ke server: ${e.toString()}',
      };
    }
  }

  // Get favorites
  static Future<Map<String, dynamic>> getFavorites(String username) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl?path=get_favorites'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username}),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        return {
          'status': 'ok',
          'data': data['data'] ?? [],
        };
      } else {
        return {
          'status': 'error',
          'message': 'Gagal mengambil favorit',
          'data': [],
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Gagal terhubung ke server: ${e.toString()}',
        'data': [],
      };
    }
  }
}