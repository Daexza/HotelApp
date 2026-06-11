import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../services/auth_session.dart';

class DetailHotelAdminScreen
    extends StatefulWidget {

  final Map<String, dynamic> hotel;

  const DetailHotelAdminScreen({
    super.key,
    required this.hotel,
  });

  @override
  State<DetailHotelAdminScreen>
      createState() =>
          _DetailHotelAdminScreenState();
}

class _DetailHotelAdminScreenState
    extends State<
        DetailHotelAdminScreen> {

  bool isFavorite = false;

  final auth = AuthSession();

  @override
  void initState() {
    super.initState();

    loadFavoriteState();
  }

  // =========================
  // LOAD FAVORITE
  // =========================
  Future<void>
      loadFavoriteState() async {

    final response =
        await ApiService.getFavorites(
      auth.currentUser!,
    );

    if (!mounted) return;

    if (response['status'] == 'ok') {

      final favorites =
          List.from(
        response['data'] ?? [],
      );

      setState(() {

        isFavorite = favorites.any(
          (item) =>
              item['place_id']
                  .toString() ==
              widget.hotel['id']
                  .toString(),
        );
      });
    }
  }

  // =========================
  // TOGGLE FAVORITE
  // =========================
  Future<void> toggleFavorite()
  async {

    setState(() {
      isFavorite = !isFavorite;
    });

    final result =
        await ApiService
            .toggleFavorite(
      placeId: int.parse(
        widget.hotel['id']
            .toString(),
      ),

      username:
          auth.currentUser!,
    );

    if (!mounted) return;

    if (result['status'] != 'ok') {

      setState(() {
        isFavorite = !isFavorite;
      });
    }
  }

  // =========================
  // BUILD
  // =========================
  @override
  Widget build(
    BuildContext context,
  ) {

    final hotel =
        widget.hotel;

    final image =
        hotel['photo_url']
                ?.toString() ??
            '';

    return Scaffold(
      backgroundColor:
          Colors.white,

      body: Stack(
        children: [

          // CONTENT
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [

                // HEADER IMAGE
                SizedBox(
                  height: 360,

                  child: Stack(
                    fit: StackFit.expand,

                    children: [

                      image.isNotEmpty

                          ? Image.network(
                              image,
                              fit: BoxFit.cover,

                              errorBuilder:
                                  (
                                _,
                                __,
                                ___,
                              ) {

                                return Container(
                                  color:
                                      Colors.grey
                                          .shade300,

                                  child:
                                      const Icon(
                                    Icons.hotel,
                                    size: 70,
                                    color:
                                        Colors.grey,
                                  ),
                                );
                              },
                            )

                          : Container(
                              color: Colors
                                  .grey
                                  .shade300,

                              child:
                                  const Icon(
                                Icons.hotel,
                                size: 70,
                                color:
                                    Colors.grey,
                              ),
                            ),

                      // OVERLAY
                      Container(
                        decoration:
                            BoxDecoration(
                          gradient:
                              LinearGradient(
                            begin:
                                Alignment
                                    .topCenter,

                            end:
                                Alignment
                                    .bottomCenter,

                            colors: [

                              Colors.black
                                  .withOpacity(
                                0.15,
                              ),

                              Colors.black
                                  .withOpacity(
                                0.75,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // BACK
                      Positioned(
                        left: 24,
                        top: 60,

                        child:
                            GestureDetector(
                          onTap: () {
                            Navigator.pop(
                              context,
                            );
                          },

                          child: Container(
                            width: 46,
                            height: 46,

                            decoration:
                                BoxDecoration(
                              color: Colors
                                  .white
                                  .withOpacity(
                                0.18,
                              ),

                              shape: BoxShape
                                  .circle,

                              border:
                                  Border.all(
                                color: Colors
                                    .white,
                              ),
                            ),

                            child:
                                const Icon(
                              Icons
                                  .arrow_back,
                              color: Colors
                                  .white,
                            ),
                          ),
                        ),
                      ),

                      // FAVORITE
                      Positioned(
                        right: 24,
                        top: 60,

                        child:
                            GestureDetector(
                          onTap:
                              toggleFavorite,

                          child: Container(
                            width: 50,
                            height: 50,

                            decoration:
                                const BoxDecoration(
                              color:
                                  Colors.white,

                              shape:
                                  BoxShape.circle,
                            ),

                            child: Icon(
                              isFavorite

                                  ? Icons
                                      .favorite

                                  : Icons
                                      .favorite_border,

                              color:
                                  isFavorite

                                      ? Colors
                                          .red

                                      : Colors
                                          .grey,

                              size: 28,
                            ),
                          ),
                        ),
                      ),

                      // TITLE
                      Positioned(
                        left: 24,
                        right: 24,
                        bottom: 34,

                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            Text(
                              hotel['name']
                                      ?.toString() ??
                                  '-',

                              style:
                                  const TextStyle(
                                color:
                                    Colors.white,

                                fontSize: 30,

                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),

                            const SizedBox(
                              height: 10,
                            ),

                            Row(
                              children: [

                                const Icon(
                                  Icons.star,
                                  color:
                                      Colors.amber,
                                  size: 20,
                                ),

                                const SizedBox(
                                  width: 6,
                                ),

                                Text(
                                  hotel['rating']
                                          ?.toString() ??
                                      '0',

                                  style:
                                      const TextStyle(
                                    color: Colors
                                        .white,

                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // BODY
                Container(
                  transform:
                      Matrix4.translationValues(
                    0,
                    -30,
                    0,
                  ),

                  padding:
                      const EdgeInsets.all(
                    24,
                  ),

                  decoration:
                      const BoxDecoration(
                    color: Colors.white,

                    borderRadius:
                        BorderRadius.only(
                      topLeft:
                          Radius.circular(
                        36,
                      ),

                      topRight:
                          Radius.circular(
                        36,
                      ),
                    ),
                  ),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [

                      // PRICE
                      Text(
                        'Rp ${hotel['price_min'] ?? '0'}',

                        style:
                            const TextStyle(
                          fontSize: 30,

                          fontWeight:
                              FontWeight.bold,

                          color:
                              Color(
                            0xFF6495ED,
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 22,
                      ),

                      // ADDRESS
                      const Text(
                        'Address',

                        style: TextStyle(
                          fontSize: 20,

                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      Text(
                        hotel['address']
                                ?.toString() ??
                            'Unknown location',

                        style: TextStyle(
                          fontSize: 15,

                          color:
                              Colors.grey
                                  .shade700,

                          height: 1.5,
                        ),
                      ),

                      const SizedBox(
                        height: 28,
                      ),

                      // DESCRIPTION
                      const Text(
                        'Description',

                        style: TextStyle(
                          fontSize: 20,

                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      Text(
                        hotel['description']
                                ?.toString() ??
                            '-',

                        style: TextStyle(
                          fontSize: 15,

                          color:
                              Colors.grey
                                  .shade700,

                          height: 1.7,
                        ),
                      ),

                      const SizedBox(
                        height: 120,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

