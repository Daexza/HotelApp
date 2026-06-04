// // lib/screens/place_detail_screen.dart
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../services/api_service.dart';
// import '../models/place.dart';
// import '../models/review.dart';


// class PlaceDetailScreen extends StatefulWidget {
//   final int placeId;
//   const PlaceDetailScreen({super.key, required this.placeId});

//   @override
//   State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
// }

// class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
//   Place? _place;
//   List<Review> _reviews = [];
//   bool _isLoading = true;
//   bool _isFavorite = false;
//   String? _username;
//   final TextEditingController _reviewController = TextEditingController();
//   double _rating = 5;

//   @override
//   void initState() {
//     super.initState();
//     _loadUserAndData();
//   }

//   Future<void> _loadUserAndData() async {
//     final prefs = await SharedPreferences.getInstance();
//     _username = prefs.getString('username');
//     await _loadPlaceDetail();
//     await _loadReviews();
//     if (_username != null) {
//       await _checkFavorite();
//     }
//     setState(() => _isLoading = false);
//   }

//   Future<void> _loadPlaceDetail() async {
//     try {
//       final response = await ApiService.getPlaceDetail(widget.placeId);
//       if (response['status'] == 'ok' && response['data'] != null) {
//         setState(() => _place = Place.fromJson(response['data']));
//       }
//     } catch (e) {
//       print('Error loading place detail: $e');
//     }
//   }

//   Future<void> _loadReviews() async {
//     try {
//       final response = await ApiService.getReviews(widget.placeId);
//       if (response['status'] == 'ok' && response['data'] != null) {
//         final reviewsData = List<dynamic>.from(response['data']);
//         setState(() => _reviews = reviewsData.map((json) => Review.fromJson(json)).toList());
//       }
//     } catch (e) {
//       print('Error loading reviews: $e');
//     }
//   }

//   Future<void> _checkFavorite() async {
//     try {
//       final favorites = await ApiService.getFavorites(_username!);
//       if (favorites['status'] == 'ok' && favorites['data'] != null) {
//         final favPlaces = List<dynamic>.from(favorites['data']);
//         setState(() {
//           _isFavorite = favPlaces.any((fav) => fav['id'] == widget.placeId);
//         });
//       }
//     } catch (e) {
//       print('Error checking favorite: $e');
//     }
//   }

//   Future<void> _toggleFavorite() async {
//     if (_username == null) return;
    
//     try {
//       final response = await ApiService.toggleFavorite(widget.placeId, _username!);
//       if (response['status'] == 'ok') {
//         setState(() => _isFavorite = response['favorited'] ?? false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(response['message'] ?? ''), backgroundColor: Colors.green),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
//       );
//     }
//   }

//   Future<void> _addReview() async {
//     if (_username == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Silakan login terlebih dahulu'), backgroundColor: Colors.red),
//       );
//       return;
//     }
//     if (_reviewController.text.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Review tidak boleh kosong'), backgroundColor: Colors.red),
//       );
//       return;
//     }

//     try {
//       final response = await ApiService.addReview(
//         widget.placeId,
//         _username!,
//         _rating.toInt(),
//         _reviewController.text.trim(),
//       );
//       if (response['status'] == 'ok') {
//         _reviewController.clear();
//         setState(() => _rating = 5);
//         await _loadReviews();
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Review berhasil ditambahkan'), backgroundColor: Colors.green),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : CustomScrollView(
//               slivers: [
//                 // App Bar with Image
//                 SliverAppBar(
//                   expandedHeight: 250,
//                   pinned: true,
//                   floating: true,
//                   backgroundColor: Colors.transparent,
//                   flexibleSpace: FlexibleSpaceBar(
//                     background: Stack(
//                       fit: StackFit.expand,
//                       children: [
//                         Image.network(
//                           _place?.photoUrl ?? 'https://via.placeholder.com/400x250',
//                           fit: BoxFit.cover,
//                           errorBuilder: (context, error, stackTrace) {
//                             return Container(
//                               color: Colors.blue,
//                               child: const Center(
//                                 child: Icon(Icons.hotel, size: 80, color: Colors.white),
//                               ),
//                             );
//                           },
//                         ),
//                         Container(
//                           decoration: BoxDecoration(
//                             gradient: LinearGradient(
//                               begin: Alignment.topCenter,
//                               end: Alignment.bottomCenter,
//                               colors: [
//                                 Colors.transparent,
//                                 Colors.black.withOpacity(0.6),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   actions: [
//                     IconButton(
//                       icon: Icon(
//                         _isFavorite ? Icons.favorite : Icons.favorite_border,
//                         color: Colors.red,
//                       ),
//                       onPressed: _toggleFavorite,
//                     ),
//                   ],
//                 ),
//                 // Content
//                 SliverToBoxAdapter(
//                   child: Padding(
//                     padding: const EdgeInsets.all(16),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           _place?.name ?? '',
//                           style: const TextStyle(
//                             fontSize: 24,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         Row(
//                           children: [
//                             Container(
//                               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                               decoration: BoxDecoration(
//                                 color: Colors.blue.withOpacity(0.1),
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                               child: Text(
//                                 _place?.category ?? '',
//                                 style: const TextStyle(color: Colors.blue),
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             Row(
//                               children: [
//                                 const Icon(Icons.star, size: 16, color: Colors.amber),
//                                 const SizedBox(width: 4),
//                                 Text(_place?.rating.toString() ?? '0.0'),
//                               ],
//                             ),
//                             const SizedBox(width: 8),
//                             Text(
//                               '${_place?.stars ?? 0} ★',
//                               style: const TextStyle(color: Colors.grey),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 16),
//                         // Price Range
//                         Container(
//                           padding: const EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFF6495ED).withOpacity(0.1),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               const Text(
//                                 'Harga per malam',
//                                 style: TextStyle(fontSize: 16),
//                               ),
//                               Text(
//                                 'Rp ${_place?.priceMin} - Rp ${_place?.priceMax}',
//                                 style: const TextStyle(
//                                   fontSize: 18,
//                                   fontWeight: FontWeight.bold,
//                                   color: Color(0xFF6495ED),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(height: 16),
//                         // Address
//                         if (_place?.address.isNotEmpty ?? false) ...[
//                           const Text(
//                             'Alamat',
//                             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                           ),
//                           const SizedBox(height: 8),
//                           Row(
//                             children: [
//                               const Icon(Icons.location_on, size: 20, color: Colors.grey),
//                               const SizedBox(width: 8),
//                               Expanded(child: Text(_place?.address ?? '')),
//                             ],
//                           ),
//                           const SizedBox(height: 16),
//                         ],
//                         // Phone & Website
//                         if (_place?.phone.isNotEmpty ?? false) ...[
//                           Row(
//                             children: [
//                               const Icon(Icons.phone, size: 20, color: Colors.grey),
//                               const SizedBox(width: 8),
//                               Text(_place?.phone ?? ''),
//                             ],
//                           ),
//                           const SizedBox(height: 8),
//                         ],
//                         if (_place?.website.isNotEmpty ?? false) ...[
//                           Row(
//                             children: [
//                               const Icon(Icons.language, size: 20, color: Colors.grey),
//                               const SizedBox(width: 8),
//                               Text(_place?.website ?? ''),
//                             ],
//                           ),
//                           const SizedBox(height: 16),
//                         ],
//                         // Description
//                         if (_place?.description.isNotEmpty ?? false) ...[
//                           const Text(
//                             'Deskripsi',
//                             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                           ),
//                           const SizedBox(height: 8),
//                           Text(_place?.description ?? ''),
//                           const SizedBox(height: 16),
//                         ],
//                         // Reviews Section
//                         const Text(
//                           'Reviews',
//                           style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                         ),
//                         const SizedBox(height: 8),
//                         // Add Review
//                         Container(
//                           padding: const EdgeInsets.all(16),
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(12),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.grey.withOpacity(0.1),
//                                 blurRadius: 10,
//                               ),
//                             ],
//                           ),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const Text('Tulis Review', style: TextStyle(fontWeight: FontWeight.bold)),
//                               const SizedBox(height: 8),
//                               Row(
//                                 children: List.generate(5, (index) {
//                                   return IconButton(
//                                     icon: Icon(
//                                       index < _rating ? Icons.star : Icons.star_border,
//                                       color: Colors.amber,
//                                     ),
//                                     onPressed: () {
//                                       setState(() => _rating = index + 1);
//                                     },
//                                   );
//                                 }),
//                               ),
//                               TextField(
//                                 controller: _reviewController,
//                                 decoration: const InputDecoration(
//                                   hintText: 'Tulis review Anda...',
//                                   border: OutlineInputBorder(),
//                                 ),
//                                 maxLines: 3,
//                               ),
//                               const SizedBox(height: 8),
//                               Align(
//                                 alignment: Alignment.centerRight,
//                                 child: ElevatedButton(
//                                   onPressed: _addReview,
//                                   style: ElevatedButton.styleFrom(
//                                     minimumSize: const Size(100, 40),
//                                   ),
//                                   child: const Text('Kirim'),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(height: 16),
//                         // Reviews List
//                         if (_reviews.isEmpty)
//                           const Center(
//                             child: Padding(
//                               padding: EdgeInsets.all(32),
//                               child: Text('Belum ada review'),
//                             ),
//                           )
//                         else
//                           ListView.builder(
//                             shrinkWrap: true,
//                             physics: const NeverScrollableScrollPhysics(),
//                             itemCount: _reviews.length,
//                             itemBuilder: (context, index) {
//                               final review = _reviews[index];
//                               return Card(
//                                 margin: const EdgeInsets.only(bottom: 8),
//                                 child: Padding(
//                                   padding: const EdgeInsets.all(12),
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Row(
//                                         children: [
//                                           const CircleAvatar(
//                                             radius: 16,
//                                             child: Icon(Icons.person, size: 16),
//                                           ),
//                                           const SizedBox(width: 8),
//                                           Text(
//                                             review.username,
//                                             style: const TextStyle(fontWeight: FontWeight.bold),
//                                           ),
//                                           const Spacer(),
//                                           Row(
//                                             children: List.generate(5, (i) => Icon(
//                                               Icons.star,
//                                               size: 14,
//                                               color: i < review.rating ? Colors.amber : Colors.grey.shade300,
//                                             )),
//                                           ),
//                                         ],
//                                       ),
//                                       const SizedBox(height: 8),
//                                       Text(review.comment),
//                                     ],
//                                   ),
//                                 ),
//                               );
//                             },
//                           ),
//                         const SizedBox(height: 32),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//     );
//   }
// }