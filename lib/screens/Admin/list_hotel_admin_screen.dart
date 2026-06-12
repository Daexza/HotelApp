import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../services/auth_session.dart';
import '../../services/favorite_service.dart';

import 'detail_hotel_admin_screen.dart';

class ListHotelAdminScreen extends StatefulWidget {
  const ListHotelAdminScreen({super.key});

  @override
  State<ListHotelAdminScreen> createState() =>
      _ListHotelAdminScreenState();
}

class _ListHotelAdminScreenState
    extends State<ListHotelAdminScreen> {

  final auth = AuthSession();

  final favoriteService = FavoriteService();

  final searchController = TextEditingController();

  List hotels = [];
  List filteredHotels = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    favoriteService.addListener(_favoriteListener);
    loadHotels();
  }

  @override
  void dispose() {
    favoriteService.removeListener(_favoriteListener);
    searchController.dispose();
    super.dispose();
  }

  void _favoriteListener() {
    if (mounted) setState(() {});
  }

  Future<void> loadHotels() async {
    setState(() => isLoading = true);

    try {
      await favoriteService.init(auth.currentUser!);

      final response = await ApiService.getAllPlaces();

      if (response['status'] == 'ok') {
        hotels = List.from(response['data'] ?? []);
        filteredHotels = List.from(hotels);
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    if (!mounted) return;
    setState(() => isLoading = false);
  }

  void searchHotel(String keyword) {
    setState(() {
      filteredHotels = hotels.where((hotel) {
        final name =
            hotel['name']?.toString().toLowerCase() ?? '';
        return name.contains(keyword.toLowerCase());
      }).toList();
    });
  }

  Future<void> toggleFavorite(int placeId) async {
    await favoriteService.toggle(
      placeId: placeId,
      username: auth.currentUser!,
    );
  }

  Widget hotelCard(dynamic hotel) {
    final placeId =
        int.tryParse(hotel['id'].toString()) ?? 0;

    final image = hotel['photo_url']?.toString() ?? '';
    final name = hotel['name']?.toString() ?? '-';
    final address = hotel['address']?.toString() ?? '-';
    final rating = hotel['rating']?.toString() ?? '0';
    final priceMin = hotel['price_min']?.toString() ?? '0';
    final beds = hotel['beds']?.toString() ?? '2';
    final baths = hotel['baths']?.toString() ?? '1';
    final guests = hotel['guests']?.toString() ?? '2';

    final isFav = favoriteService.isFavorite(placeId);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailHotelAdminScreen(hotel: hotel),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              blurRadius: 16,
              offset: Offset(0, 4),
              color: Color(0x14000000),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Image with overlays ──
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  child: Image.network(
                    image,
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 200,
                      color: const Color(0xFFEEEEEE),
                      child: const Icon(Icons.image_not_supported,
                          size: 48, color: Colors.grey),
                    ),
                  ),
                ),

                // Edit button — top left
                Positioned(
                  top: 12,
                  left: 12,
                  child: _circleButton(
                    icon: Icons.edit,
                    iconColor: const Color(0xFF333333),
                    onTap: () {
                      // TODO: edit hotel
                    },
                  ),
                ),

                // Favorite button — top right
                Positioned(
                  top: 12,
                  right: 12,
                  child: _circleButton(
                    icon: isFav
                        ? Icons.favorite
                        : Icons.favorite_border,
                    iconColor:
                        isFav ? Colors.blue : const Color(0xFF333333),
                    onTap: () => toggleFavorite(placeId),
                  ),
                ),

                // Rating badge — bottom left
                Positioned(
                  bottom: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star,
                            color: Colors.amber, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          rating,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // ── Card body ──
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Name & price row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '\$$priceMin',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A2E),
                              ),
                            ),
                            const TextSpan(
                              text: ' /night',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF888888),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  // Address
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 14, color: Color(0xFF888888)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF888888),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Amenities row
                  Row(
                    children: [
                      _amenityChip(
                          Icons.bed_outlined, '$beds Beds'),
                      const SizedBox(width: 12),
                      _amenityChip(
                          Icons.bathtub_outlined, '$baths Baths'),
                      const SizedBox(width: 12),
                      _amenityChip(
                          Icons.group_outlined, '$guests Guests'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
    );
  }

  Widget _amenityChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: const Color(0xFF555555)),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF555555),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [

            // ── App bar ──
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 20, 0),
              child: Row(
                children: [
                  // Back button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            blurRadius: 8,
                            offset: Offset(0, 2),
                            color: Color(0x10000000),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        size: 18,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  const Expanded(
                    child: Text(
                      'Hotel List',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Search bar ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: TextField(
                controller: searchController,
                onChanged: searchHotel,
                decoration: InputDecoration(
                  hintText: 'Search your destination',
                  hintStyle: const TextStyle(
                    color: Color(0xFFAAAAAA),
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFFAAAAAA),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: Color(0xFF4A90E2),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),

            // ── Hotel list ──
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: loadHotels,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                            20, 8, 20, 24),
                        itemCount: filteredHotels.length,
                        itemBuilder: (context, index) {
                          return hotelCard(filteredHotels[index]);
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}