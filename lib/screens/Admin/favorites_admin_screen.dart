import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'maps_screen.dart';
import '../../services/api_service.dart';
import '../../services/auth_session.dart';
import '../../services/favorite_service.dart';

import '../../widgets/bottom_nav_bar.dart';

class FavoritesAdminScreen
    extends StatefulWidget {

  const FavoritesAdminScreen({
    super.key,
  });

  @override
  State<FavoritesAdminScreen>
      createState() =>
          _FavoritesAdminScreenState();
}

class _FavoritesAdminScreenState
    extends State<
        FavoritesAdminScreen> {

  final auth = AuthSession();

  final favoriteService =
      FavoriteService();

  List allHotels = [];

  bool isLoading = true;

  String selectedFilter =
      'Default';

  @override
  void initState() {
    super.initState();

    favoriteService.addListener(
      _onFavoriteChanged,
    );

    loadData();
  }

  @override
  void dispose() {

    favoriteService.removeListener(
      _onFavoriteChanged,
    );

    super.dispose();
  }

  void _onFavoriteChanged() {

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> loadData() async {

    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    try {

      await favoriteService.init(
        auth.currentUser!,
      );

      final response =
          await ApiService.getAllPlaces();

      if (!mounted) return;

      if (response['status'] == 'ok') {

        allHotels = List.from(
          response['data'] ?? [],
        );
      }

    } catch (_) {}

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  List get favoriteHotels {

    List favs = allHotels.where(
      (hotel) {

        return favoriteService
            .isFavorite(
          hotel['id'],
        );
      },
    ).toList();

    if (selectedFilter ==
        'Highest Rating') {

      favs.sort(
        (a, b) {

          return double.parse(
            b['rating'].toString(),
          ).compareTo(
            double.parse(
              a['rating'].toString(),
            ),
          );
        },
      );
    }

    if (selectedFilter ==
        'A-Z') {

      favs.sort(
        (a, b) {

          return a['name']
              .toString()
              .compareTo(
                b['name']
                    .toString(),
              );
        },
      );
    }

    return favs;
  }

  Future<void> removeFavorite(
    int placeId,
  ) async {

    await favoriteService.toggle(
      placeId: placeId,

      username:
          auth.currentUser!,
    );

    if (mounted) {
      setState(() {});
    }
  }

  Widget _buildHeader() {

    return SizedBox(
      height: 320,

      child: Stack(
        fit: StackFit.expand,

        children: [

          Image.asset(
            'assets/images/header_hotel.jpg',

            fit: BoxFit.cover,
          ),

          Container(
            decoration: BoxDecoration(
              gradient:
                  LinearGradient(
                begin:
                    Alignment.topCenter,

                end:
                    Alignment.bottomCenter,

                colors: [

                  Colors.black
                      .withValues(
                    alpha: 0.15,
                  ),

                  Colors.black
                      .withValues(
                    alpha: 0.82,
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            top: 60,
            left: 24,

            child: GestureDetector(
              onTap: () {

                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/dashboard-admin',
                  (route) => false,
                );
              },

              child: Container(
                width: 46,
                height: 46,

                decoration:
                    BoxDecoration(
                  color: Colors.white
                      .withValues(
                    alpha: 0.18,
                  ),

                  shape:
                      BoxShape.circle,
                ),

                child: const Icon(
                  Icons.arrow_back_ios_new,

                  color:
                      Colors.white,

                  size: 20,
                ),
              ),
            ),
          ),

          Positioned(
            left: 24,
            right: 24,
            bottom: 120,

            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,

              children: [

                const Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [

                    Text(
                      'Saved Hotels',

                      style: TextStyle(
                        color:
                            Colors.white70,

                        fontSize: 16,
                      ),
                    ),

                    SizedBox(height: 8),

                    Text(
                      'Your Favorites',

                      style: TextStyle(
                        color:
                            Colors.white,

                        fontSize: 34,

                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                PopupMenuButton<String>(
                  onSelected:
                      (value) {

                    setState(() {

                      selectedFilter =
                          value;
                    });
                  },

                  itemBuilder:
                      (context) => [

                    const PopupMenuItem(
                      value:
                          'Default',

                      child:
                          Text(
                        'Default',
                      ),
                    ),

                    const PopupMenuItem(
                      value:
                          'Highest Rating',

                      child:
                          Text(
                        'Highest Rating',
                      ),
                    ),

                    const PopupMenuItem(
                      value:
                          'A-Z',

                      child:
                          Text(
                        'A-Z',
                      ),
                    ),
                  ],

                  child: Container(
                    width: 52,
                    height: 52,

                    decoration:
                        BoxDecoration(
                      color:
                          Colors.white24,

                      shape:
                          BoxShape.circle,
                    ),

                    child: const Icon(
                      Icons.tune,

                      color:
                          Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {

    return Center(
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [

          Icon(
            Icons.favorite_border,

            size: 90,

            color:
                Colors.grey.shade400,
          ),

          const SizedBox(
            height: 20,
          ),

          const Text(
            'No favorite hotels yet',

            style: TextStyle(
              fontSize: 22,

              fontWeight:
                  FontWeight.bold,

              color:
                  Colors.black54,
            ),
          ),

          const SizedBox(
            height: 10,
          ),

          Text(
            'Hotels you save will appear here.',

            style: TextStyle(
              color:
                  Colors.grey.shade500,

              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHotelCard(
    dynamic hotel,
  ) {

    final image =
        hotel['photo_url']
                ?.toString() ??
            '';

    final placeId =
        int.tryParse(
              hotel['id']
                  .toString(),
            ) ??
            0;

    final address =
        hotel['address']
                ?.toString() ??
            'Unknown location';

    final mapsUrl =
        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}';

    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 18,
      ),

      padding:
          const EdgeInsets.all(10),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          22,
        ),

        boxShadow: [

          BoxShadow(
            color:
                Colors.black
                    .withValues(
              alpha: 0.05,
            ),

            blurRadius: 14,

            offset:
                const Offset(
              0,
              6,
            ),
          ),
        ],
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          ClipRRect(
            borderRadius:
                BorderRadius.circular(
              16,
            ),

            child: image.isNotEmpty

                ? Image.network(
                    image,

                    width: 110,
                    height: 110,

                    fit: BoxFit.cover,

                    errorBuilder:
                        (
                      _,
                      __,
                      ___,
                    ) {

                      return Container(
                        width: 110,
                        height: 110,

                        color:
                            Colors.grey
                                .shade300,

                        child:
                            const Icon(
                          Icons.hotel,

                          color:
                              Colors.grey,

                          size: 34,
                        ),
                      );
                    },
                  )

                : Container(
                    width: 110,
                    height: 110,

                    color:
                        Colors.grey
                            .shade300,

                    child:
                        const Icon(
                      Icons.hotel,

                      color:
                          Colors.grey,

                      size: 34,
                    ),
                  ),
          ),

          const SizedBox(
            width: 14,
          ),

          Expanded(
            child: SizedBox(
              height: 110,

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [

                  Row(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [

                      Expanded(
                        child: Text(
                          hotel['name']
                                  ?.toString() ??
                              '-',

                          maxLines: 1,

                          overflow:
                              TextOverflow
                                  .ellipsis,

                          style:
                              const TextStyle(
                            fontSize: 16,

                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                      
                      GestureDetector(
                        onTap: () {

                          removeFavorite(
                            placeId,
                          );
                        },

                        child: Padding(
                          padding: const EdgeInsets.only(
                            right: 6,
                            top: 2,
                          ),
                          child: Icon(
                            Icons.favorite,
                            color: Colors.red,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  Row(
                    children: [

                      Icon(
                        Icons.location_on,

                        size: 15,

                        color:
                            Colors.grey
                                .shade500,
                      ),

                      const SizedBox(
                        width: 4,
                      ),

                      SizedBox(
                        width: 150,

                        child: Text(
                          address,

                          maxLines: 2,

                          overflow:
                              TextOverflow
                                  .ellipsis,

                          style: TextStyle(
                            fontSize: 12,

                            color:
                                Colors.grey
                                    .shade600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  Row(
                    children: [

                      const Icon(
                        Icons.star,

                        color:
                            Colors.amber,

                        size: 16,
                      ),

                      const SizedBox(
                        width: 4,
                      ),

                      Text(
                        hotel['rating']
                                ?.toString() ??
                            '0',

                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight.w600,

                          fontSize: 13,
                        ),
                      ),

                      const Spacer(),

                      GestureDetector(
                        onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MapsScreen(
                              initialLat: double.tryParse(hotel['lat']?.toString() ?? ''),
                              initialLng: double.tryParse(hotel['lng']?.toString() ?? ''),
                              initialPlaceName: hotel['name']?.toString(),
                              initialAddress: address,
                            ),
                          ),
                        );
                          
                        },
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F1FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: const Icon(
                              Icons.location_on,
                              color: Color(0xFF4285F4),
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(
      backgroundColor:
          Colors.white,

      extendBody: true,

      body: Stack(
        children: [

          _buildHeader(),

          DraggableScrollableSheet(
            initialChildSize: 0.72,
            minChildSize: 0.72,
            maxChildSize: 0.95,

            builder: (
              context,
              scrollController,
            ) {

              return Container(
                decoration:
                    const BoxDecoration(
                  color:
                      Color(
                    0xFFF5F7FA,
                  ),

                  borderRadius:
                      BorderRadius.only(
                    topLeft:
                        Radius.circular(
                      40,
                    ),

                    topRight:
                        Radius.circular(
                      40,
                    ),
                  ),
                ),

                child: Column(
                  children: [

                    const SizedBox(
                      height: 14,
                    ),

                    Container(
                      width: 70,
                      height: 5,

                      decoration:
                          BoxDecoration(
                        color: Colors
                            .grey.shade300,

                        borderRadius:
                            BorderRadius.circular(
                          20,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 24,
                    ),

                    Expanded(
                      child: isLoading

                          ? const Center(
                              child:
                                  CircularProgressIndicator(),
                            )

                          : favoriteHotels
                                      .isEmpty

                                  ? _buildEmptyState()

                                  : ListView.builder(
                                      controller:
                                          scrollController,

                                      physics:
                                          const BouncingScrollPhysics(),

                                      padding:
                                          const EdgeInsets.only(
                                        left: 24,
                                        right: 24,
                                        bottom: 140,
                                      ),

                                      itemCount:
                                          favoriteHotels
                                              .length,

                                      itemBuilder:
                                          (
                                        context,
                                        index,
                                      ) {

                                        return _buildHotelCard(
                                          favoriteHotels[
                                              index],
                                        );
                                      },
                                    ),
                    ),
                  ],
                ),
              );
            },
          ),

          const BottomNavBar(
            currentIndex: 2,
            isAdmin: true,
          ),
        ],
      ),
    );
  }
}
