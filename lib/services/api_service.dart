// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/foundation.dart';
// import 'package:http/http.dart' as http;

// import 'web_helper.dart';

// class ApiService {
//   static const String baseUrl =
//       'https://script.google.com/macros/s/AKfycbw53aOLJOxS59zlITZMofbEJiUpuc29cFK4at34Kpt5vtNDHnzkDNvnQrCWfZ8kzTba_A/exec';

//   // =========================
//   // UNIVERSAL GET
//   // Google Apps Script selalu redirect (302) sebelum return data.
//   // http.get() bawaan Flutter tidak follow redirect secara otomatis
//   // di semua platform, sehingga response body kosong.
//   // Solusi: follow redirect manual dengan HttpClient (mobile)
//   // atau http.get biasa (web, karena browser handle redirect sendiri).
//   // =========================
//   static Future<Map<String, dynamic>> get(String url) async {
//     try {
//       if (kIsWeb) {
//         // Web: browser otomatis follow redirect
//         final response = await http
//             .get(Uri.parse(url))
//             .timeout(const Duration(seconds: 15));
//         return jsonDecode(response.body);
//       } else {
//         // Mobile: follow redirect manual via HttpClient
//         final httpClient = HttpClient();

//         final request = await httpClient
//             .getUrl(Uri.parse(url))
//             .timeout(const Duration(seconds: 15));
//         request.followRedirects = true;
//         request.maxRedirects = 5;

//         request.headers.set(
//           HttpHeaders.contentTypeHeader,
//           'application/json',
//         );

//         final response = await request.close();
//         final body = await response.transform(utf8.decoder).join();

//         httpClient.close();
//         return jsonDecode(body);
//       }
//     } catch (e) {
//       return {
//         'status': 'error',
//         'message': e.toString(),
//       };
//     }
//   }

//   // =========================
//   // WEB POST
//   // =========================
//   static Future<Map<String, dynamic>> _webPost(
//     String path,
//     Map<String, dynamic> body,
//   ) async {
//     try {
//       final response = await webPost(
//         '$baseUrl?path=$path',
//         body,
//       );
//       return jsonDecode(response);
//     } catch (e) {
//       return {
//         'status': 'error',
//         'message': 'Web Error: ${e.toString()}',
//       };
//     }
//   }

//   // =========================
//   // MOBILE POST
//   // =========================
//   static Future<Map<String, dynamic>> _mobilePost(
//     String path,
//     Map<String, dynamic> body,
//   ) async {
//     try {
//       final response = await http
//           .post(
//             Uri.parse('$baseUrl?path=$path'),
//             headers: {'Content-Type': 'application/json'},
//             body: jsonEncode(body),
//           )
//           .timeout(const Duration(seconds: 15));
//       return jsonDecode(response.body);
//     } catch (e) {
//       return {
//         'status': 'error',
//         'message': 'Mobile Error: ${e.toString()}',
//       };
//     }
//   }

//   // =========================
//   // UNIVERSAL POST
//   // =========================
//   static Future<Map<String, dynamic>> post(
//     String path,
//     Map<String, dynamic> body,
//   ) async {
//     if (kIsWeb) {
//       return await _webPost(path, body);
//     } else {
//       return await _mobilePost(path, body);
//     }
//   }

//   // =========================
//   // LOGIN
//   // =========================
//   static Future<Map<String, dynamic>> login(
//     String username,
//     String password,
//   ) async {
//     return await post('login', {
//       'username': username,
//       'password': password,
//     });
//   }

//   // =========================
//   // REGISTER
//   // =========================
//   static Future<Map<String, dynamic>> register(
//     String username,
//     String password,
//   ) async {
//     return await post('register', {
//       'username': username,
//       'password': password,
//     });
//   }

//   // =========================
//   // UPDATE USERNAME
//   // =========================
//   static Future<Map<String, dynamic>> updateUsername(
//     String oldUsername,
//     String newUsername,
//   ) async {
//     return await post('update_username', {
//       'old_username': oldUsername,
//       'new_username': newUsername,
//     });
//   }

//   // =========================
//   // UPDATE PASSWORD
//   // =========================
//   static Future<Map<String, dynamic>> updatePassword({
//     required String username,
//     required String oldPassword,
//     required String newPassword,
//   }) async {
//     return await post('update_password', {
//       'username': username,
//       'old_password': oldPassword,
//       'new_password': newPassword,
//     });
//   }

//   // =========================
//   // GET ALL PLACES
//   // =========================
//   static Future<Map<String, dynamic>> getAllPlaces() async {
//     return await get('$baseUrl?path=places');
//   }

//   // =========================
//   // FILTER PLACES BY CATEGORY
//   // GET ?path=places&category=Hotel
//   // =========================
//   static Future<Map<String, dynamic>> getPlacesByCategory(
//     String category,
//   ) async {
//     return await get('$baseUrl?path=places&category=$category');
//   }

//   // =========================
//   // PLACE DETAIL
//   // =========================
//   static Future<Map<String, dynamic>> getPlaceDetail(int id) async {
//     return await get('$baseUrl?path=place&id=$id');
//   }

//   // =========================
//   // GET CATEGORIES
//   // =========================
//   static Future<Map<String, dynamic>> getCategories() async {
//     return await get('$baseUrl?path=categories');
//   }

//   // =========================
//   // ADD PLACE
//   // =========================
//   static Future<Map<String, dynamic>> addPlace({
//     required String name,
//     required String category,
//     required String stars,
//     required String address,
//     required String lat,
//     required String lng,
//     required String rating,
//     required String priceMin,
//     required String priceMax,
//     required String description,
//     required String photoUrl,
//     required String phone,
//     required String website,
//     required String workingHours,
//   }) async {
//     return await post('add_place', {
//       'name': name,
//       'category': category,
//       'stars': stars,
//       'address': address,
//       'lat': lat,
//       'lng': lng,
//       'rating': rating,
//       'price_min': priceMin,
//       'price_max': priceMax,
//       'description': description,
//       'photo_url': photoUrl,
//       'phone': phone,
//       'website': website,
//       'working_hours': workingHours,
//     });
//   }
// // =========================
// // ADD HOTEL
// // Wrapper khusus UI hotel
// // =========================
// static Future<Map<String, dynamic>>
//     addHotel({
//   required String name,
//   required String address,
//   required String district,
//   required String latitude,
//   required String longitude,
//   required String rating,
//   required String photoUrl,
//   required String description,
// }) async {
//   return await addPlace(
//     name: name,

//     // otomatis category hotel
//     category: district,

//     // default
//     stars: '5',

//     address: address,

//     lat: latitude,
//     lng: longitude,

//     rating:
//         rating.isEmpty
//             ? '4.5'
//             : rating,

//     // default price
//     priceMin: '450000',
//     priceMax: '1500000',

//     description: description,

//     photoUrl: photoUrl,

//     phone: '-',
//     website: '-',

//     workingHours: '24 Hours',
//   );
// }


//   // =========================
//   // EDIT PLACE
//   // =========================
//   static Future<Map<String, dynamic>> editPlace({
//     required int id,
//     required String name,
//     required String category,
//     required String stars,
//     required String address,
//     required String lat,
//     required String lng,
//     required String rating,
//     required String priceMin,
//     required String priceMax,
//     required String description,
//     required String photoUrl,
//     required String phone,
//     required String website,
//     required String workingHours,
//   }) async {
//     return await post('edit_place', {
//       'id': id,
//       'name': name,
//       'category': category,
//       'stars': stars,
//       'address': address,
//       'lat': lat,
//       'lng': lng,
//       'rating': rating,
//       'price_min': priceMin,
//       'price_max': priceMax,
//       'description': description,
//       'photo_url': photoUrl,
//       'phone': phone,
//       'website': website,
//       'working_hours': workingHours,
//     });
//   }

//   // =========================
//   // DELETE PLACE
//   // =========================
//   static Future<Map<String, dynamic>> deletePlace(int id) async {
//     return await post('delete_place', {'id': id});
//   }

//   // =========================
//   // ADD REVIEW
//   // =========================
//   static Future<Map<String, dynamic>> addReview({
//     required int placeId,
//     required String username,
//     required int rating,
//     required String comment,
//   }) async {
//     return await post('add_review', {
//       'place_id': placeId,
//       'username': username,
//       'rating': rating,
//       'comment': comment,
//     });
//   }

//   // =========================
//   // GET REVIEWS
//   // =========================
//   static Future<Map<String, dynamic>> getReviews(int placeId) async {
//     return await post('get_reviews', {'place_id': placeId});
//   }

//   // =========================
//   // GET USER REVIEWS
//   // =========================
//   static Future<Map<String, dynamic>> getUserReviews(
//       String username) async {
//     return await post('get_user_reviews', {'username': username});
//   }

//   // =========================
//   // TOGGLE FAVORITE
//   // =========================
//   static Future<Map<String, dynamic>> toggleFavorite({
//     required int placeId,
//     required String username,
//   }) async {
//     return await post('toggle_favorite', {
//       'place_id': placeId,
//       'username': username,
//     });
//   }

//   // =========================
//   // GET FAVORITES
//   // =========================
//   static Future<Map<String, dynamic>> getFavorites(
//       String username) async {
//     return await post('get_favorites', {'username': username});
//   }
// }
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'web_helper.dart';

class ApiService {
  static const String baseUrl =
      'https://script.google.com/macros/s/AKfycbw53aOLJOxS59zlITZMofbEJiUpuc29cFK4at34Kpt5vtNDHnzkDNvnQrCWfZ8kzTba_A/exec';

  // =========================
  // UNIVERSAL GET
  // Google Apps Script selalu redirect (302) sebelum return data.
  // http.get() bawaan Flutter tidak follow redirect secara otomatis
  // di semua platform, sehingga response body kosong.
  // Solusi: follow redirect manual dengan HttpClient (mobile)
  // atau http.get biasa (web, karena browser handle redirect sendiri).
  // =========================
  static Future<Map<String, dynamic>> get(String url) async {
    try {
      if (kIsWeb) {
        final response = await http
            .get(Uri.parse(url))
            .timeout(const Duration(seconds: 15));
        return jsonDecode(response.body);
      } else {
        final httpClient = HttpClient();
        final request = await httpClient
            .getUrl(Uri.parse(url))
            .timeout(const Duration(seconds: 15));
        request.followRedirects = true;
        request.maxRedirects = 5;
        request.headers.set(
          HttpHeaders.contentTypeHeader,
          'application/json',
        );
        final response = await request.close();
        final body = await response.transform(utf8.decoder).join();
        httpClient.close();
        return jsonDecode(body);
      }
    } catch (e) {
      return {'status': 'error', 'message': e.toString()};
    }
  }

  // =========================
  // WEB POST
  // =========================
  static Future<Map<String, dynamic>> _webPost(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await webPost('$baseUrl?path=$path', body);
      return jsonDecode(response);
    } catch (e) {
      return {'status': 'error', 'message': 'Web Error: ${e.toString()}'};
    }
  }

  // =========================
  // MOBILE POST — follow redirect manual
  // Google Apps Script redirect POST ke GET setelah diproses (302).
  // http.post() tidak follow redirect, jadi harus pakai HttpClient
  // dengan method override: kirim POST, lalu follow redirect sebagai GET.
  // =========================
  static Future<Map<String, dynamic>> _mobilePost(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final httpClient = HttpClient();
      httpClient.maxConnectionsPerHost = 5;

      final uri = Uri.parse('$baseUrl?path=$path');

      // Step 1: Kirim POST request
      final request = await httpClient
          .postUrl(uri)
          .timeout(const Duration(seconds: 15));

      request.followRedirects = false; // handle redirect manual
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');

      final encoded = jsonEncode(body);
      request.contentLength = utf8.encode(encoded).length;
      request.write(encoded);

      final response = await request.close();

      // Step 2: Jika redirect (302/301), follow ke URL baru sebagai GET
      if (response.statusCode == 301 ||
          response.statusCode == 302 ||
          response.statusCode == 303 ||
          response.statusCode == 307) {
        final redirectUrl = response.headers.value(HttpHeaders.locationHeader);

        if (redirectUrl == null) {
          httpClient.close();
          return {'status': 'error', 'message': 'Redirect tanpa Location header'};
        }

        // Drain response body lama
        await response.drain();

        // Follow redirect sebagai GET
        final redirectRequest = await httpClient
            .getUrl(Uri.parse(redirectUrl))
            .timeout(const Duration(seconds: 15));
        redirectRequest.followRedirects = true;
        redirectRequest.maxRedirects = 5;

        final redirectResponse = await redirectRequest.close();
        final redirectBody =
            await redirectResponse.transform(utf8.decoder).join();

        httpClient.close();
        return jsonDecode(redirectBody);
      }

      // Step 3: Tidak ada redirect, baca response langsung
      final responseBody = await response.transform(utf8.decoder).join();
      httpClient.close();
      return jsonDecode(responseBody);
    } catch (e) {
      return {'status': 'error', 'message': 'Mobile Error: ${e.toString()}'};
    }
  }

  // =========================
  // UNIVERSAL POST
  // =========================
  static Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    if (kIsWeb) {
      return await _webPost(path, body);
    } else {
      return await _mobilePost(path, body);
    }
  }

  // =========================
  // LOGIN
  // =========================
  static Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    return await post('login', {
      'username': username,
      'password': password,
    });
  }

  // =========================
  // REGISTER
  // =========================
  static Future<Map<String, dynamic>> register(
    String username,
    String password,
  ) async {
    return await post('register', {
      'username': username,
      'password': password,
    });
  }

  // =========================
  // UPDATE USERNAME
  // =========================
  static Future<Map<String, dynamic>> updateUsername(
    String oldUsername,
    String newUsername,
  ) async {
    return await post('update_username', {
      'old_username': oldUsername,
      'new_username': newUsername,
    });
  }

  // =========================
  // UPDATE PASSWORD
  // =========================
  static Future<Map<String, dynamic>> updatePassword({
    required String username,
    required String oldPassword,
    required String newPassword,
  }) async {
    return await post('update_password', {
      'username': username,
      'old_password': oldPassword,
      'new_password': newPassword,
    });
  }

  // =========================
  // GET ALL PLACES
  // =========================
  static Future<Map<String, dynamic>> getAllPlaces() async {
    return await get('$baseUrl?path=places');
  }

  // =========================
  // FILTER PLACES BY CATEGORY
  // =========================
  static Future<Map<String, dynamic>> getPlacesByCategory(
    String category,
  ) async {
    return await get('$baseUrl?path=places&category=$category');
  }

  // =========================
  // PLACE DETAIL
  // =========================
  static Future<Map<String, dynamic>> getPlaceDetail(int id) async {
    return await get('$baseUrl?path=place&id=$id');
  }

  // =========================
  // GET CATEGORIES
  // =========================
  static Future<Map<String, dynamic>> getCategories() async {
    return await get('$baseUrl?path=categories');
  }

  // =========================
  // ADD PLACE
  // =========================
  static Future<Map<String, dynamic>> addPlace({
    required String name,
    required String category,
    required String stars,
    required String address,
    required String lat,
    required String lng,
    required String rating,
    required String priceMin,
    required String priceMax,
    required String description,
    required String photoUrl,
    required String phone,
    required String website,
    required String workingHours,
  }) async {
    return await post('add_place', {
      'name': name,
      'category': category,
      'stars': stars,
      'address': address,
      'lat': lat,
      'lng': lng,
      'rating': rating,
      'price_min': priceMin,
      'price_max': priceMax,
      'description': description,
      'photo_url': photoUrl,
      'phone': phone,
      'website': website,
      'working_hours': workingHours,
    });
  }

  // =========================
  // ADD HOTEL (wrapper)
  // =========================
  static Future<Map<String, dynamic>> addHotel({
    required String name,
    required String address,
    required String district,
    required String latitude,
    required String longitude,
    required String rating,
    required String photoUrl,
    required String description,
  }) async {
    return await addPlace(
      name: name,
      category: district,
      stars: '5',
      address: address,
      lat: latitude,
      lng: longitude,
      rating: rating.isEmpty ? '4.5' : rating,
      priceMin: '450000',
      priceMax: '1500000',
      description: description,
      photoUrl: photoUrl,
      phone: '-',
      website: '-',
      workingHours: '24 Hours',
    );
  }

  // =========================
  // EDIT PLACE
  // =========================
  static Future<Map<String, dynamic>> editPlace({
    required int id,
    required String name,
    required String category,
    required String stars,
    required String address,
    required String lat,
    required String lng,
    required String rating,
    required String priceMin,
    required String priceMax,
    required String description,
    required String photoUrl,
    required String phone,
    required String website,
    required String workingHours,
  }) async {
    return await post('edit_place', {
      'id': id,
      'name': name,
      'category': category,
      'stars': stars,
      'address': address,
      'lat': lat,
      'lng': lng,
      'rating': rating,
      'price_min': priceMin,
      'price_max': priceMax,
      'description': description,
      'photo_url': photoUrl,
      'phone': phone,
      'website': website,
      'working_hours': workingHours,
    });
  }

  // =========================
  // DELETE PLACE
  // =========================
  static Future<Map<String, dynamic>> deletePlace(int id) async {
    return await post('delete_place', {'id': id});
  }

  // =========================
  // ADD REVIEW
  // =========================
  static Future<Map<String, dynamic>> addReview({
    required int placeId,
    required String username,
    required int rating,
    required String comment,
  }) async {
    return await post('add_review', {
      'place_id': placeId,
      'username': username,
      'rating': rating,
      'comment': comment,
    });
  }

  // =========================
  // GET REVIEWS
  // =========================
  static Future<Map<String, dynamic>> getReviews(int placeId) async {
    return await post('get_reviews', {'place_id': placeId});
  }

  // =========================
  // GET USER REVIEWS
  // =========================
  static Future<Map<String, dynamic>> getUserReviews(String username) async {
    return await post('get_user_reviews', {'username': username});
  }

  // =========================
  // TOGGLE FAVORITE
  // =========================
  static Future<Map<String, dynamic>> toggleFavorite({
    required int placeId,
    required String username,
  }) async {
    return await post('toggle_favorite', {
      'place_id': placeId,
      'username': username,
    });
  }

  // =========================
  // GET FAVORITES
  // =========================
  static Future<Map<String, dynamic>> getFavorites(String username) async {
    return await post('get_favorites', {'username': username});
  }
}