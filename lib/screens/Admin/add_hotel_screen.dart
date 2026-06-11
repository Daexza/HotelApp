import 'package:flutter/material.dart';

import '../../widgets/bottom_nav_bar.dart';
import '../../services/api_service.dart';

class AddHotelScreen extends StatefulWidget {
  const AddHotelScreen({super.key});

  @override
  State<AddHotelScreen> createState() =>
      _AddHotelScreenState();
}

class _AddHotelScreenState
    extends State<AddHotelScreen> {
  final hotelController =
      TextEditingController();

  final categoryController =
      TextEditingController();

  final starsController =
      TextEditingController();

  final addressController =
      TextEditingController();

  final latitudeController =
      TextEditingController();

  final longitudeController =
      TextEditingController();

  final ratingController =
      TextEditingController();

  final priceMinController =
      TextEditingController();

  final priceMaxController =
      TextEditingController();

  final imageController =
      TextEditingController();

  final descriptionController =
      TextEditingController();

  final phoneController =
      TextEditingController();

  final websiteController =
      TextEditingController();

  final workingHoursController =
      TextEditingController();

  bool isLoading = false;

  final DraggableScrollableController
      sheetController =
      DraggableScrollableController();

  // =========================
  // SAVE HOTEL
  // =========================
  Future<void> saveHotel() async {
    if (hotelController.text.isEmpty ||
        categoryController.text.isEmpty ||
        addressController.text.isEmpty) {
      showTopMessage(
        'Please fill required fields',
      );

      return;
    }

    setState(() {
      isLoading = true;
    });

    final response =
        await ApiService.addPlace(
      name: hotelController.text,

      category:
          categoryController.text,

      stars:
          starsController.text,

      address:
          addressController.text,

      lat:
          latitudeController.text,

      lng:
          longitudeController.text,

      rating:
          ratingController.text,

      priceMin:
          priceMinController.text,

      priceMax:
          priceMaxController.text,

      description:
          descriptionController.text,

      photoUrl:
          imageController.text,

      phone:
          phoneController.text,

      website:
          websiteController.text,

      workingHours:
          workingHoursController.text,
    );

    setState(() {
      isLoading = false;
    });

    if (response['status'] == 'ok') {
      showTopMessage(
        'Hotel successfully added',
      );

      Future.delayed(
        const Duration(
          milliseconds: 900,
        ),
        () {
          Navigator.pushReplacementNamed(
            context,
            '/dashboard-admin',
          );
        },
      );
    } else {
      showTopMessage(
        'Failed to add hotel',
      );
    }
  }

  // =========================
  // TOP MESSAGE
  // =========================
  void showTopMessage(
    String message,
  ) {
    final overlay =
        Overlay.of(context);

    final entry = OverlayEntry(
      builder: (context) {
        return Positioned(
          top: 58,
          left: 24,
          right: 24,

          child: Material(
            color: Colors.transparent,

            child: Container(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 16,
              ),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(
                  24,
                ),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black
                        .withOpacity(0.08),

                    blurRadius: 18,

                    offset:
                        const Offset(0, 8),
                  ),
                ],
              ),

              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,

                    decoration:
                        BoxDecoration(
                      color: const Color(
                        0xFF6495ED,
                      ).withOpacity(0.12),

                      shape:
                          BoxShape.circle,
                    ),

                    child: const Icon(
                      Icons.check,
                      color:
                          Color(0xFF6495ED),
                    ),
                  ),

                  const SizedBox(width: 14),

                  Expanded(
                    child: Text(
                      message,

                      style: const TextStyle(
                        fontWeight:
                            FontWeight.w600,

                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(entry);

    Future.delayed(
      const Duration(seconds: 2),
      () {
        entry.remove();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,

      body: Stack(
        children: [
          // =========================
          // HEADER
          // =========================
          _buildHeader(),

          // =========================
          // FORM
          // =========================
          DraggableScrollableSheet(
            controller: sheetController,

            initialChildSize: 0.68,
            minChildSize: 0.68,
            maxChildSize: 0.96,

            snap: true,

            snapSizes: const [
              0.68,
              0.96,
            ],

            builder: (
              context,
              scrollController,
            ) {
              return Container(
                decoration:
                    const BoxDecoration(
                  color: Colors.white,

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
                    const SizedBox(height: 14),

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

                    const SizedBox(height: 24),

                    Expanded(
                      child:
                          SingleChildScrollView(
                        controller:
                            scrollController,

                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 24,
                        ),

                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [
                            const Text(
                              'Add New Hotel',

                              style: TextStyle(
                                fontSize: 32,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),

                            const SizedBox(
                                height: 8),

                            Text(
                              'Add Surabaya hotel destination',

                              style:
                                  TextStyle(
                                color: Colors
                                    .grey
                                    .shade600,

                                fontSize:
                                    16,
                              ),
                            ),

                            const SizedBox(
                                height: 32),

                            // HOTEL NAME
                            _field(
                              hotelController,
                              'Hotel Name',
                              Icons
                                  .hotel_outlined,
                            ),

                            const SizedBox(
                                height: 18),

                            // CATEGORY + STARS
                            Row(
                              children: [
                                Expanded(
                                  child: _field(
                                    categoryController,
                                    'Category',
                                    Icons
                                        .category_outlined,
                                  ),
                                ),

                                const SizedBox(
                                    width: 16),

                                Expanded(
                                  child: _field(
                                    starsController,
                                    'Stars',
                                    Icons
                                        .hotel_class_outlined,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(
                                height: 18),

                            // ADDRESS
                            _field(
                              addressController,
                              'Address',
                              Icons
                                  .location_on_outlined,
                            ),

                            const SizedBox(
                                height: 18),

                            // LAT LNG
                            Row(
                              children: [
                                Expanded(
                                  child: _field(
                                    latitudeController,
                                    'Latitude',
                                    Icons
                                        .gps_fixed,
                                  ),
                                ),

                                const SizedBox(
                                    width: 16),

                                Expanded(
                                  child: _field(
                                    longitudeController,
                                    'Longitude',
                                    Icons
                                        .public,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(
                                height: 18),

                            // RATING
                            _field(
                              ratingController,
                              'Rating',
                              Icons
                                  .star_outline,
                            ),

                            const SizedBox(
                                height: 18),

                            // PRICE
                            Row(
                              children: [
                                Expanded(
                                  child: _field(
                                    priceMinController,
                                    'Price Min',
                                    Icons
                                        .payments_outlined,
                                  ),
                                ),

                                const SizedBox(
                                    width: 16),

                                Expanded(
                                  child: _field(
                                    priceMaxController,
                                    'Price Max',
                                    Icons
                                        .wallet_outlined,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(
                                height: 18),

                            // IMAGE
                            _field(
                              imageController,
                              'Photo URL',
                              Icons
                                  .image_outlined,
                            ),

                            const SizedBox(
                                height: 18),

                            // PHONE
                            _field(
                              phoneController,
                              'Phone',
                              Icons
                                  .phone_outlined,
                            ),

                            const SizedBox(
                                height: 18),

                            // WEBSITE
                            _field(
                              websiteController,
                              'Website',
                              Icons
                                  .language_outlined,
                            ),

                            const SizedBox(
                                height: 18),

                            // WORKING HOURS
                            _field(
                              workingHoursController,
                              'Working Hours',
                              Icons
                                  .access_time_outlined,
                            ),

                            const SizedBox(
                                height: 18),

                            // DESCRIPTION
                            _descriptionField(),

                            const SizedBox(
                                height: 34),

                            // BUTTON
                            SizedBox(
                              width:
                                  double.infinity,

                              height: 62,

                              child:
                                  ElevatedButton(
                                onPressed:
                                    isLoading
                                        ? null
                                        : saveHotel,

                                style:
                                    ElevatedButton.styleFrom(
                                  elevation:
                                      0,

                                  backgroundColor:
                                      const Color(
                                    0xFF6495ED,
                                  ),

                                  shape:
                                      RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                      40,
                                    ),
                                  ),
                                ),

                                child: isLoading
                                    ? const SizedBox(
                                        width:
                                            24,
                                        height:
                                            24,

                                        child:
                                            CircularProgressIndicator(
                                          color:
                                              Colors.white,

                                          strokeWidth:
                                              2,
                                        ),
                                      )
                                    : const Text(
                                        'Save Hotel',

                                        style:
                                            TextStyle(
                                          color:
                                              Colors.white,

                                          fontSize:
                                              18,

                                          fontWeight:
                                              FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),

                            const SizedBox(
                                height: 140),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // =========================
          // NAVBAR
          // =========================
          const BottomNavBar(
            currentIndex: 1,
            isAdmin: true,
          ),
        ],
      ),
    );
  }

  // =========================
  // HEADER
  // =========================
  Widget _buildHeader() {
    return SizedBox(
      height: 360,

      child: Stack(
        children: [
          Image.asset(
            'assets/images/header_hotel.jpg',

            width: double.infinity,
            height: 360,

            fit: BoxFit.cover,
          ),

          Container(
            width: double.infinity,
            height: 360,

            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin:
                    Alignment.topCenter,

                end:
                    Alignment.bottomCenter,

                colors: [
                  Colors.black
                      .withOpacity(0.15),

                  Colors.black
                      .withOpacity(0.72),
                ],
              ),
            ),
          ),

          Positioned(
            top: 60,
            left: 24,

            child: GestureDetector(
              onTap: () {
                Navigator.pushReplacementNamed(
                  context,
                  '/dashboard-admin',
                );
              },

              child: Container(
                width: 46,
                height: 46,

                decoration:
                    BoxDecoration(
                  color: Colors.white
                      .withOpacity(0.15),

                  shape:
                      BoxShape.circle,
                ),

                child: const Icon(
                  Icons.arrow_back_ios_new,

                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),

          const Positioned(
            left: 24,
            bottom: 120,

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  'Create Hotel',

                  style: TextStyle(
                    color: Colors.white,

                    fontSize: 38,

                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                SizedBox(height: 8),

                Text(
                  'Add Surabaya hotel destination',

                  style: TextStyle(
                    color:
                        Colors.white70,

                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // FIELD
  // =========================
  Widget _field(
    TextEditingController controller,
    String hint,
    IconData icon,
  ) {
    return TextField(
      controller: controller,

      decoration: InputDecoration(
        hintText: hint,

        hintStyle: TextStyle(
          color: Colors.grey.shade500,
        ),

        filled: true,
        fillColor: Colors.white,

        prefixIcon: Icon(
          icon,
          color: Colors.grey.shade500,
          size: 22,
        ),

        enabledBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            26,
          ),

          borderSide: BorderSide(
            color:
                Colors.grey.shade300,
          ),
        ),

        focusedBorder:
            const OutlineInputBorder(
          borderRadius:
              BorderRadius.all(
            Radius.circular(26),
          ),

          borderSide: BorderSide(
            color:
                Color(0xFF6495ED),
          ),
        ),

        contentPadding:
            const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
      ),
    );
  }

  // =========================
  // DESCRIPTION
  // =========================
  Widget _descriptionField() {
    return TextField(
      controller:
          descriptionController,

      maxLines: 5,

      decoration: InputDecoration(
        hintText:
            'Hotel Description',

        hintStyle: TextStyle(
          color: Colors.grey.shade500,
        ),

        filled: true,
        fillColor: Colors.white,

        prefixIcon: Padding(
          padding:
              const EdgeInsets.only(
            bottom: 88,
          ),

          child: Icon(
            Icons.description_outlined,

            color:
                Colors.grey.shade500,
          ),
        ),

        enabledBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            26,
          ),

          borderSide: BorderSide(
            color:
                Colors.grey.shade300,
          ),
        ),

        focusedBorder:
            const OutlineInputBorder(
          borderRadius:
              BorderRadius.all(
            Radius.circular(26),
          ),

          borderSide: BorderSide(
            color:
                Color(0xFF6495ED),
          ),
        ),
      ),
    );
  }
}

