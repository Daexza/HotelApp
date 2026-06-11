// import 'package:flutter/material.dart';

// import '../../services/api_service.dart';
// import '../../services/auth_session.dart';
// import '../../services/favorite_service.dart';

// import '../../widgets/bottom_nav_bar.dart';

// class DashboardAdminScreen extends StatefulWidget {
//   const DashboardAdminScreen({super.key});

//   @override
//   State<DashboardAdminScreen> createState() =>
//       _DashboardAdminScreenState();
// }

// class _DashboardAdminScreenState
//     extends State<DashboardAdminScreen> {

//   bool isLoading = true;

//   List hotels = [];

//   List filteredHotels = [];

//   final _favService =
//       FavoriteService();

//   List filters = ['All'];

//   int selectedFilter = 0;

//   final searchController =
//       TextEditingController();

//   final auth = AuthSession();

//   static const double headerHeight =
//       230.0;

//   static const double searchOverlap =
//       34.0;

//   static const double searchHeight =
//       62.0;

//   static const double filterHeight =
//       74.0;

//   static double get searchTop =>
//       headerHeight - searchOverlap;

//   static double get filterTop =>
//       searchTop + searchHeight + 4;

//   static double get fixedAreaBottom =>
//       filterTop + filterHeight;

//   @override
//   void initState() {
//     super.initState();

//     loadInitialData();
//   }

//   @override
//   void dispose() {

//     _favService.removeListener(
//       _onFavoriteChanged,
//     );

//     searchController.dispose();

//     super.dispose();
//   }

//   void _onFavoriteChanged() {

//     if (mounted) {
//       setState(() {});
//     }
//   }

//   Future<void> loadInitialData() async {

//     if (!mounted) return;

//     setState(() {
//       isLoading = true;
//     });

//     await Future.wait([
//       loadHotels(),

//       _favService.init(
//         auth.currentUser!,
//       ),

//       loadCategories(),
//     ]);

//     _favService.addListener(
//       _onFavoriteChanged,
//     );

//     if (!mounted) return;

//     setState(() {
//       isLoading = false;
//     });
//   }

//   Future<void> loadHotels() async {

//     final response =
//         await ApiService.getAllPlaces();

//     if (!mounted) return;

//     if (response['status'] == 'ok') {

//       final data =
//           response['data'] ?? [];

//       setState(() {

//         hotels = data;

//         filteredHotels = data;
//       });
//     }
//   }

//   Future<void> loadCategories() async {

//     final response =
//         await ApiService.getCategories();

//     if (!mounted) return;

//     if (response['status'] == 'ok') {

//       final data =
//           response['data'] ?? [];

//       filters = ['All'];

//       for (var item in data) {

//         filters.add(
//           item['name'].toString(),
//         );
//       }
//     }
//   }

//   void searchHotels(
//     String query,
//   ) {

//     if (query.isEmpty) {

//       setState(() {
//         filteredHotels = hotels;
//       });

//       return;
//     }

//     final result = hotels.where(
//       (hotel) {

//         return hotel['name']
//             .toString()
//             .toLowerCase()
//             .contains(
//               query.toLowerCase(),
//             );
//       },
//     ).toList();

//     setState(() {
//       filteredHotels = result;
//     });
//   }

//   Future<void> applyFilter(
//     int index,
//   ) async {

//     if (!mounted) return;

//     setState(() {
//       selectedFilter = index;
//     });

//     if (index == 0) {

//       setState(() {
//         filteredHotels = hotels;
//       });

//       return;
//     }

//     final category =
//         filters[index];

//     final response =
//         await ApiService
//             .getPlacesByCategory(
//       category,
//     );

//     if (!mounted) return;

//     if (response['status'] == 'ok') {

//       setState(() {

//         filteredHotels =
//             response['data'] ?? [];
//       });
//     }
//   }

//   bool isFavorite(
//     int placeId,
//   ) {

//     return _favService
//         .isFavorite(
//       placeId,
//     );
//   }

//   Future<void> toggleFavorite(
//     int placeId,
//   ) async {

//     await _favService.toggle(
//       placeId: placeId,

//       username:
//           auth.currentUser!,
//     );

//     if (mounted) {
//       setState(() {});
//     }
//   }

//   @override
//   Widget build(
//     BuildContext context,
//   ) {

//     return Scaffold(
//       backgroundColor:
//           Colors.white,

//       extendBody: true,

//       body: isLoading

//           ? const Center(
//               child:
//                   CircularProgressIndicator(),
//             )

//           : Stack(
//               fit: StackFit.expand,

//               children: [

//                 SingleChildScrollView(
//                   physics:
//                       const AlwaysScrollableScrollPhysics(),

//                   padding:
//                       EdgeInsets.only(
//                     top:
//                         fixedAreaBottom +
//                             16,

//                     bottom: 120,
//                   ),

//                   child: Column(
//                     crossAxisAlignment:
//                         CrossAxisAlignment
//                             .start,

//                     children: [

//                       _sectionTitle(
//                         'The most relevant',
//                       ),

//                       const SizedBox(
//                         height: 20,
//                       ),

//                       SizedBox(
//                         height: 280,

//                         child:
//                             filteredHotels
//                                     .isEmpty

//                                 ? _emptyState()

//                                 : ListView.builder(
//                                     scrollDirection:
//                                         Axis.horizontal,

//                                     padding:
//                                         const EdgeInsets.symmetric(
//                                       horizontal:
//                                           24,
//                                     ),

//                                     itemCount:
//                                         filteredHotels
//                                             .length,

//                                     itemBuilder:
//                                         (
//                                       context,
//                                       index,
//                                     ) {

//                                       return Padding(
//                                         padding:
//                                             const EdgeInsets.only(
//                                           right:
//                                               18,
//                                         ),

//                                         child:
//                                             _mainCard(
//                                           filteredHotels[
//                                               index],
//                                         ),
//                                       );
//                                     },
//                                   ),
//                       ),

//                       const SizedBox(
//                         height: 34,
//                       ),

//                       _sectionTitle(
//                         'Discover new places',
//                       ),

//                       const SizedBox(
//                         height: 20,
//                       ),

//                       SizedBox(
//                         height: 205,

//                         child:
//                             filteredHotels
//                                     .isEmpty

//                                 ? _emptyState()

//                                 : ListView.builder(
//                                     scrollDirection:
//                                         Axis.horizontal,

//                                     padding:
//                                         const EdgeInsets.symmetric(
//                                       horizontal:
//                                           24,
//                                     ),

//                                     itemCount:
//                                         filteredHotels
//                                             .length,

//                                     itemBuilder:
//                                         (
//                                       context,
//                                       index,
//                                     ) {

//                                       return Padding(
//                                         padding:
//                                             const EdgeInsets.only(
//                                           right:
//                                               16,
//                                         ),

//                                         child:
//                                             _discoverCard(
//                                           filteredHotels[
//                                               index],
//                                         ),
//                                       );
//                                     },
//                                   ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 Positioned(
//                   top: headerHeight,
//                   left: 0,
//                   right: 0,

//                   height:
//                       fixedAreaBottom -
//                           headerHeight,

//                   child: Container(
//                     color: Colors.white,
//                   ),
//                 ),

//                 _header(),

//                 Positioned(
//                   top: searchTop,
//                   left: 24,
//                   right: 24,

//                   child: _searchBar(),
//                 ),

//                 Positioned(
//                   top: filterTop,
//                   left: 0,
//                   right: 0,

//                   child: _filters(),
//                 ),

//                 const BottomNavBar(
//                   currentIndex: 0,
//                   isAdmin: true,
//                 ),
//               ],
//             ),
//     );
//   }

//   Widget _header() {

//     return Positioned(
//       top: 0,
//       left: 0,
//       right: 0,

//       height: headerHeight,

//       child: Stack(
//         fit: StackFit.expand,

//         children: [

//           ClipRRect(
//             borderRadius:
//                 const BorderRadius.only(
//               bottomLeft:
//                   Radius.circular(34),

//               bottomRight:
//                   Radius.circular(34),
//             ),

//             child: Image.asset(
//               'assets/images/header_hotel.jpg',

//               fit: BoxFit.cover,
//             ),
//           ),

//           Container(
//             decoration: BoxDecoration(
//               borderRadius:
//                   const BorderRadius.only(
//                 bottomLeft:
//                     Radius.circular(
//                   34,
//                 ),

//                 bottomRight:
//                     Radius.circular(
//                   34,
//                 ),
//               ),

//               gradient:
//                   LinearGradient(
//                 begin:
//                     Alignment.topCenter,

//                 end:
//                     Alignment.bottomCenter,

//                 colors: [

//                   Colors.black
//                       .withValues(
//                     alpha: 0.1,
//                   ),

//                   Colors.black
//                       .withValues(
//                     alpha: 0.75,
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           Positioned(
//             top: 70,
//             left: 24,
//             right: 24,

//             child: Row(
//               children: [

//                 Container(
//                   width: 56,
//                   height: 56,

//                   decoration:
//                       BoxDecoration(
//                     shape:
//                         BoxShape.circle,

//                     border: Border.all(
//                       color:
//                           Colors.white,

//                       width: 2,
//                     ),
//                   ),

//                   child: const Icon(
//                     Icons.person,

//                     color:
//                         Colors.white,

//                     size: 28,
//                   ),
//                 ),

//                 const SizedBox(
//                   width: 14,
//                 ),

//                 const Expanded(
//                   child: Column(
//                     crossAxisAlignment:
//                         CrossAxisAlignment
//                             .start,

//                     children: [

//                       Text(
//                         'Hey Admin,',

//                         style: TextStyle(
//                           color:
//                               Colors.white70,

//                           fontSize: 15,
//                         ),
//                       ),

//                       SizedBox(
//                         height: 2,
//                       ),

//                       Text(
//                         'Welcome back!',

//                         style: TextStyle(
//                           color:
//                               Colors.white,

//                           fontSize: 26,

//                           fontWeight:
//                               FontWeight.bold,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _searchBar() {
//     return Container(
//       height: searchHeight,
//       padding:
//           const EdgeInsets.symmetric(
//         horizontal: 20,
//       ),

//       decoration: BoxDecoration(
//         color: Colors.white,

//         borderRadius:
//             BorderRadius.circular(50),

//         boxShadow: [

//           BoxShadow(
//             color:
//                 Colors.black
//                     .withValues(
//               alpha: 0.08,
//             ),

//             blurRadius: 20,

//             offset:
//                 const Offset(0, 8),
//           ),
//         ],
//       ),

//       child: Row(
//         children: [

//           Expanded(
//             child: TextField(
//               controller:
//                   searchController,

//               onChanged:
//                   searchHotels,

//               decoration:
//                   InputDecoration(
//                 border:
//                     InputBorder.none,

//                 hintText:
//                     'Search hotels',

//                 hintStyle:
//                     TextStyle(
//                   color:
//                       Colors.grey
//                           .shade500,
//                 ),
//               ),
//             ),
//           ),

//           Icon(
//             Icons.search,

//             color:
//                 Colors.grey.shade600,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _filters() {
//     return Container(
//       color: Colors.white,

//       padding:
//           const EdgeInsets.only(
//         top: 14,
//         bottom: 18,
//       ),

//       child: SizedBox(
//         height: 42,

//         child: ListView.builder(
//           scrollDirection:
//               Axis.horizontal,

//           padding:
//               const EdgeInsets.symmetric(
//             horizontal: 24,
//           ),

//           itemCount:
//               filters.length,

//           itemBuilder:
//               (context, index) {

//             final selected =
//                 selectedFilter ==
//                     index;

//             return GestureDetector(
//               onTap: () =>
//                   applyFilter(index),

//               child: Container(
//                 margin:
//                     const EdgeInsets.only(
//                   right: 12,
//                 ),

//                 padding:
//                     const EdgeInsets.symmetric(
//                   horizontal: 18,
//                   vertical: 10,
//                 ),

//                 decoration:
//                     BoxDecoration(
//                   color: selected

//                       ? const Color(
//                           0xFF6495ED,
//                         )

//                       : Colors.grey
//                           .shade100,

//                   borderRadius:
//                       BorderRadius.circular(
//                     18,
//                   ),
//                 ),

//                 child: Text(
//                   filters[index],

//                   style: TextStyle(
//                     color: selected

//                         ? Colors.white

//                         : Colors.black87,

//                     fontWeight:
//                         FontWeight.w600,
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Widget _sectionTitle(
//     String title,
//   ) {

//     return Padding(
//       padding:
//           const EdgeInsets.symmetric(
//         horizontal: 24,
//       ),

//       child: Row(
//         mainAxisAlignment:
//             MainAxisAlignment
//                 .spaceBetween,

//         children: [

//           Text(
//             title,

//             style: const TextStyle(
//               fontSize: 28,
//               fontWeight:
//                   FontWeight.bold,
//             ),
//           ),

//           Text(
//             'View all',

//             style: TextStyle(
//               color:
//                   Colors.grey.shade600,

//               fontSize: 16,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _emptyState() {

//     return Center(
//       child: Column(
//         mainAxisAlignment:
//             MainAxisAlignment.center,

//         children: [

//           Icon(
//             Icons.hotel,

//             size: 60,

//             color:
//                 Colors.grey.shade400,
//           ),

//           const SizedBox(
//             height: 14,
//           ),

//           Text(
//             'No hotels found',

//             style: TextStyle(
//               color:
//                   Colors.grey.shade600,

//               fontSize: 16,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _mainCard(
//       dynamic hotel,
//     ) {

//       final image =
//           hotel['photo_url']
//                   ?.toString() ??
//               '';

//       final placeId =
//           int.tryParse(
//                 hotel['id']
//                     .toString(),
//               ) ??
//               0;

//       return Container(
//         width: 295,

//         decoration: BoxDecoration(
//           borderRadius:
//               BorderRadius.circular(
//             34,
//           ),
//         ),

//         child: Stack(
//           children: [

//             ClipRRect(
//               borderRadius:
//                   BorderRadius.circular(
//                 34,
//               ),

//               child: image.isNotEmpty

//                   ? Image.network(
//                       image,

//                       width: 295,
//                       height: 280,

//                       fit: BoxFit.cover,

//                       errorBuilder:
//                           (
//                         _,
//                         __,
//                         ___,
//                       ) {

//                         return Container(
//                           width: 295,
//                           height: 280,

//                           color:
//                               Colors.grey
//                                   .shade300,
//                         );
//                       },
//                     )

//                   : Container(
//                       width: 295,
//                       height: 280,

//                       color:
//                           Colors.grey
//                               .shade300,
//                     ),
//             ),

//             Container(
//               width: 295,
//               height: 280,

//               decoration: BoxDecoration(
//                 borderRadius:
//                     BorderRadius.circular(
//                   34,
//                 ),

//                 gradient:
//                     LinearGradient(
//                   begin:
//                       Alignment.topCenter,

//                   end:
//                       Alignment.bottomCenter,

//                   colors: [

//                     Colors.transparent,

//                     Colors.black
//                         .withValues(
//                       alpha: 0.75,
//                     ),
//                   ],
//                 ),
//               ),
//             ),

//             Positioned(
//               top: 18,
//               right: 18,

//               child: GestureDetector(
//                 onTap: () {

//                   toggleFavorite(
//                     placeId,
//                   );
//                 },

//                 child: Container(
//                   width: 44,
//                   height: 44,

//                   decoration:
//                       const BoxDecoration(
//                     color:
//                         Colors.white,

//                     shape:
//                         BoxShape.circle,
//                   ),

//                   child: Icon(
//                     isFavorite(
//                       placeId,
//                     )

//                         ? Icons.favorite

//                         : Icons
//                             .favorite_border,

//                     color:
//                         isFavorite(
//                       placeId,
//                     )

//                             ? Colors.red

//                             : Colors.grey,
//                   ),
//                 ),
//               ),
//             ),

//             Positioned(
//               left: 22,
//               right: 22,
//               bottom: 22,

//               child: Column(
//                 crossAxisAlignment:
//                     CrossAxisAlignment
//                         .start,

//                 children: [

//                   Text(
//                     hotel['name']
//                             ?.toString() ??
//                         '-',

//                     maxLines: 1,

//                     overflow:
//                         TextOverflow
//                             .ellipsis,

//                     style:
//                         const TextStyle(
//                       color:
//                           Colors.white,

//                       fontSize: 20,

//                       fontWeight:
//                           FontWeight.bold,
//                     ),
//                   ),

//                   const SizedBox(
//                     height: 8,
//                   ),

//                   Text(
//                     hotel['address']
//                             ?.toString() ??
//                         'Unknown location',

//                     maxLines: 1,

//                     overflow:
//                         TextOverflow
//                             .ellipsis,

//                     style:
//                         const TextStyle(
//                       color:
//                           Colors.white70,

//                       fontSize: 14,
//                     ),
//                   ),

//                   const SizedBox(
//                     height: 8,
//                   ),

//                   Row(
//                     children: [

//                       const Icon(
//                         Icons.star,

//                         color:
//                             Colors.amber,

//                         size: 18,
//                       ),

//                       const SizedBox(
//                         width: 5,
//                       ),

//                       Text(
//                         hotel['rating']
//                                 ?.toString() ??
//                             '0',

//                         style:
//                             const TextStyle(
//                           color:
//                               Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       );
//     }



  
//   Widget _discoverCard(
//     dynamic hotel,
//   ) {

//     final image =
//         hotel['photo_url']
//                 ?.toString() ??
//             '';

//     return Container(
//       width: 170,

//       decoration: BoxDecoration(
//         color: Colors.white,

//         borderRadius:
//             BorderRadius.circular(
//           26,
//         ),

//         boxShadow: [

//           BoxShadow(
//             color:
//                 Colors.black
//                     .withValues(
//               alpha: 0.05,
//             ),

//             blurRadius: 14,

//             offset:
//                 const Offset(0, 8),
//           ),
//         ],
//       ),

//       child: Column(
//         crossAxisAlignment:
//             CrossAxisAlignment
//                 .start,

//         children: [

//           ClipRRect(
//             borderRadius:
//                 const BorderRadius.only(
//               topLeft:
//                   Radius.circular(
//                 26,
//               ),

//               topRight:
//                   Radius.circular(
//                 26,
//               ),
//             ),

//             child: image.isNotEmpty

//                 ? Image.network(
//                     image,

//                     width: 170,
//                     height: 120,

//                     fit: BoxFit.cover,

//                     errorBuilder:
//                         (
//                       _,
//                       __,
//                       ___,
//                     ) {

//                       return Container(
//                         width: 170,
//                         height: 120,

//                         color:
//                             Colors.grey
//                                 .shade300,
//                       );
//                     },
//                   )

//                 : Container(
//                     width: 170,
//                     height: 120,

//                     color:
//                         Colors.grey
//                             .shade300,
//                   ),
//           ),

//           Expanded(
//             child: Padding(
//               padding:
//                   const EdgeInsets.all(
//                 14,
//               ),

//               child: Column(
//                 crossAxisAlignment:
//                     CrossAxisAlignment
//                         .start,

//                 children: [

//                   Text(
//                     hotel['name']
//                             ?.toString() ??
//                         '-',

//                     maxLines: 2,

//                     overflow:
//                         TextOverflow
//                             .ellipsis,

//                     style:
//                         const TextStyle(
//                       fontWeight:
//                           FontWeight.bold,

//                       fontSize: 16,
//                     ),
//                   ),

//                   const Spacer(),

//                   Text(
//                     hotel['address']
//                             ?.toString() ??
//                         'Unknown location',

//                     maxLines: 1,

//                     overflow:
//                         TextOverflow
//                             .ellipsis,

//                     style:
//                         TextStyle(
//                       color:
//                           Colors.grey
//                               .shade600,

//                       fontSize: 13,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../services/auth_session.dart';
import '../../services/favorite_service.dart';

import '../../widgets/bottom_nav_bar.dart';

import 'detail_hotel_admin_screen.dart';

class DashboardAdminScreen
    extends StatefulWidget {

  const DashboardAdminScreen({
    super.key,
  });

  @override
  State<DashboardAdminScreen>
      createState() =>
          _DashboardAdminScreenState();
}

class _DashboardAdminScreenState
    extends State<
        DashboardAdminScreen> {

  bool isLoading = true;

  List hotels = [];

  List filteredHotels = [];

  final _favService =
      FavoriteService();

  List filters = ['All'];

  int selectedFilter = 0;

  final searchController =
      TextEditingController();

  final auth = AuthSession();

  static const double headerHeight =
      230.0;

  static const double searchOverlap =
      34.0;

  static const double searchHeight =
      62.0;

  static const double filterHeight =
      74.0;

  static double get searchTop =>
      headerHeight - searchOverlap;

  static double get filterTop =>
      searchTop + searchHeight + 4;

  static double get fixedAreaBottom =>
      filterTop + filterHeight;

  @override
  void initState() {
    super.initState();

    loadInitialData();
  }

  @override
  void dispose() {

    _favService.removeListener(
      _onFavoriteChanged,
    );

    searchController.dispose();

    super.dispose();
  }

  void _onFavoriteChanged() {

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> loadInitialData() async {

    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    await Future.wait([

      loadHotels(),

      _favService.init(
        auth.currentUser!,
      ),

      loadCategories(),
    ]);

    _favService.addListener(
      _onFavoriteChanged,
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  Future<void> loadHotels() async {

    final response =
        await ApiService.getAllPlaces();

    if (!mounted) return;

    if (response['status'] == 'ok') {

      final data =
          response['data'] ?? [];

      setState(() {

        hotels = data;

        filteredHotels = data;
      });
    }
  }

  Future<void> loadCategories() async {

    final response =
        await ApiService.getCategories();

    if (!mounted) return;

    if (response['status'] == 'ok') {

      final data =
          response['data'] ?? [];

      filters = ['All'];

      for (var item in data) {

        filters.add(
          item['name'].toString(),
        );
      }
    }
  }

  void searchHotels(
    String query,
  ) {

    if (query.isEmpty) {

      setState(() {
        filteredHotels = hotels;
      });

      return;
    }

    final result = hotels.where(
      (hotel) {

        return hotel['name']
            .toString()
            .toLowerCase()
            .contains(
              query.toLowerCase(),
            );
      },
    ).toList();

    setState(() {
      filteredHotels = result;
    });
  }

  Future<void> applyFilter(
    int index,
  ) async {

    if (!mounted) return;

    setState(() {
      selectedFilter = index;
    });

    if (index == 0) {

      setState(() {
        filteredHotels = hotels;
      });

      return;
    }

    final category =
        filters[index];

    final response =
        await ApiService
            .getPlacesByCategory(
      category,
    );

    if (!mounted) return;

    if (response['status'] == 'ok') {

      setState(() {

        filteredHotels =
            response['data'] ?? [];
      });
    }
  }

  bool isFavorite(
    int placeId,
  ) {

    return _favService
        .isFavorite(
      placeId,
    );
  }

  Future<void> toggleFavorite(
    int placeId,
  ) async {

    await _favService.toggle(
      placeId: placeId,

      username:
          auth.currentUser!,
    );

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(
      backgroundColor:
          const Color(
        0xFFF5F7FA,
      ),

      extendBody: true,

      body: isLoading

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : Stack(
              fit: StackFit.expand,

              children: [

                SingleChildScrollView(
                  physics:
                      const AlwaysScrollableScrollPhysics(),

                  padding:
                      EdgeInsets.only(
                    top:
                        fixedAreaBottom +
                            16,

                    bottom: 120,
                  ),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [

                      _sectionTitle(
                        'The most relevant',
                      ),

                      const SizedBox(
                        height: 20,
                      ),

                      SizedBox(
                        height: 280,

                        child:
                            filteredHotels
                                    .isEmpty

                                ? _emptyState()

                                : ListView.builder(
                                    scrollDirection:
                                        Axis.horizontal,

                                    padding:
                                        const EdgeInsets.symmetric(
                                      horizontal:
                                          24,
                                    ),

                                    itemCount:
                                        filteredHotels.length > 5
                                            ? 5
                                            : filteredHotels.length,

                                    itemBuilder:
                                        (
                                      context,
                                      index,
                                    ) {

                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(
                                          right:
                                              18,
                                        ),

                                        child:
                                            _mainCard(
                                          filteredHotels[
                                              index],
                                        ),
                                      );
                                    },
                                  ),
                      ),

                      const SizedBox(
                        height: 34,
                      ),

                      _sectionTitle(
                        'Discover new places',
                      ),

                      const SizedBox(
                        height: 20,
                      ),

                      SizedBox(
                        height: 205,

                        child:
                            filteredHotels
                                    .isEmpty

                                ? _emptyState()

                                : ListView.builder(
                                    scrollDirection:
                                        Axis.horizontal,

                                    padding:
                                        const EdgeInsets.symmetric(
                                      horizontal:
                                          24,
                                    ),

                                    itemCount:
                                        filteredHotels.length > 6
                                            ? 6
                                            : filteredHotels.length,

                                    itemBuilder:
                                        (
                                      context,
                                      index,
                                    ) {

                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(
                                          right:
                                              16,
                                        ),

                                        child:
                                            _discoverCard(
                                          filteredHotels[
                                              index],
                                        ),
                                      );
                                    },
                                  ),
                      ),
                    ],
                  ),
                ),

                Positioned(
                  top: headerHeight,
                  left: 0,
                  right: 0,

                  height:
                      fixedAreaBottom -
                          headerHeight,

                  child: Container(
                    color: const Color(
                      0xFFF5F7FA,
                    ),
                  ),
                ),

                _header(),

                Positioned(
                  top: searchTop,
                  left: 24,
                  right: 24,

                  child: _searchBar(),
                ),

                Positioned(
                  top: filterTop,
                  left: 0,
                  right: 0,

                  child: _filters(),
                ),

                const BottomNavBar(
                  currentIndex: 0,
                  isAdmin: true,
                ),
              ],
            ),
    );
  }

  Widget _header() {

    return Positioned(
      top: 0,
      left: 0,
      right: 0,

      height: headerHeight,

      child: Stack(
        fit: StackFit.expand,

        children: [

          ClipRRect(
            borderRadius:
                const BorderRadius.only(
              bottomLeft:
                  Radius.circular(34),

              bottomRight:
                  Radius.circular(34),
            ),

            child: Image.asset(
              'assets/images/header_hotel.jpg',

              fit: BoxFit.cover,
            ),
          ),

          Container(
            decoration: BoxDecoration(
              borderRadius:
                  const BorderRadius.only(
                bottomLeft:
                    Radius.circular(
                  34,
                ),

                bottomRight:
                    Radius.circular(
                  34,
                ),
              ),

              gradient:
                  LinearGradient(
                begin:
                    Alignment.topCenter,

                end:
                    Alignment.bottomCenter,

                colors: [

                  Colors.black
                      .withValues(
                    alpha: 0.1,
                  ),

                  Colors.black
                      .withValues(
                    alpha: 0.75,
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            top: 70,
            left: 24,
            right: 24,

            child: Row(
              children: [

                Container(
                  width: 56,
                  height: 56,

                  decoration:
                      BoxDecoration(
                    shape:
                        BoxShape.circle,

                    border: Border.all(
                      color:
                          Colors.white,

                      width: 2,
                    ),
                  ),

                  child: const Icon(
                    Icons.person,

                    color:
                        Colors.white,

                    size: 28,
                  ),
                ),

                const SizedBox(
                  width: 14,
                ),

                const Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      Text(
                        'Hey Admin,',

                        style: TextStyle(
                          color:
                              Colors.white70,

                          fontSize: 15,
                        ),
                      ),

                      SizedBox(
                        height: 2,
                      ),

                      Text(
                        'Welcome back!',

                        style: TextStyle(
                          color:
                              Colors.white,

                          fontSize: 26,

                          fontWeight:
                              FontWeight.bold,
                        ),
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

  Widget _searchBar() {
    return Container(
      height: searchHeight,
      padding:
          const EdgeInsets.symmetric(
        horizontal: 20,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(50),

        boxShadow: [

          BoxShadow(
            color:
                Colors.black
                    .withValues(
              alpha: 0.08,
            ),

            blurRadius: 20,

            offset:
                const Offset(0, 8),
          ),
        ],
      ),

      child: Row(
        children: [

          Expanded(
            child: TextField(
              controller:
                  searchController,

              onChanged:
                  searchHotels,

              decoration:
                  InputDecoration(
                border:
                    InputBorder.none,

                hintText:
                    'Search hotels',

                hintStyle:
                    TextStyle(
                  color:
                      Colors.grey
                          .shade500,
                ),
              ),
            ),
          ),

          Icon(
            Icons.search,

            color:
                Colors.grey.shade600,
          ),
        ],
      ),
    );
  }

  Widget _filters() {
    return Container(
      color: Colors.white,

      padding:
          const EdgeInsets.only(
        top: 14,
        bottom: 18,
      ),

      child: SizedBox(
        height: 42,

        child: ListView.builder(
          scrollDirection:
              Axis.horizontal,

          padding:
              const EdgeInsets.symmetric(
            horizontal: 24,
          ),

          itemCount:
              filters.length,

          itemBuilder:
              (context, index) {

            final selected =
                selectedFilter ==
                    index;

            return GestureDetector(
              onTap: () =>
                  applyFilter(index),

              child: Container(
                margin:
                    const EdgeInsets.only(
                  right: 12,
                ),

                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),

                decoration:
                    BoxDecoration(
                  color: selected

                      ? const Color(
                          0xFF6495ED,
                        )

                      : Colors.grey
                          .shade100,

                  borderRadius:
                      BorderRadius.circular(
                    18,
                  ),
                ),

                child: Text(
                  filters[index],

                  style: TextStyle(
                    color: selected

                        ? Colors.white

                        : Colors.black87,

                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _sectionTitle(
    String title,
  ) {

    return Padding(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 24,
      ),

      child: Row(
        mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,

        children: [

          Text(
            title,

            style: const TextStyle(
              fontSize: 28,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          Text(
            'View all',

            style: TextStyle(
              color:
                  Colors.grey.shade600,

              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {

    return Center(
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [

          Icon(
            Icons.hotel,

            size: 60,

            color:
                Colors.grey.shade400,
          ),

          const SizedBox(
            height: 14,
          ),

          Text(
            'No hotels found',

            style: TextStyle(
              color:
                  Colors.grey.shade600,

              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _mainCard(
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

      return Container(
        width: 295,

        decoration: BoxDecoration(
          borderRadius:
              BorderRadius.circular(
            34,
          ),
        ),

        child: Stack(
          children: [

            ClipRRect(
              borderRadius:
                  BorderRadius.circular(
                34,
              ),

              child: image.isNotEmpty

                  ? Image.network(
                      image,

                      width: 295,
                      height: 280,

                      fit: BoxFit.cover,

                      errorBuilder:
                          (
                        _,
                        __,
                        ___,
                      ) {

                        return Container(
                          width: 295,
                          height: 280,

                          color:
                              Colors.grey
                                  .shade300,
                        );
                      },
                    )

                  : Container(
                      width: 295,
                      height: 280,

                      color:
                          Colors.grey
                              .shade300,
                    ),
            ),

            Container(
              width: 295,
              height: 280,

              decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.circular(
                  34,
                ),

                gradient:
                    LinearGradient(
                  begin:
                      Alignment.topCenter,

                  end:
                      Alignment.bottomCenter,

                  colors: [

                    Colors.transparent,

                    Colors.black
                        .withValues(
                      alpha: 0.75,
                    ),
                  ],
                ),
              ),
            ),

            Positioned(
              top: 18,
              right: 18,

              child: GestureDetector(
                onTap: () {

                  toggleFavorite(
                    placeId,
                  );
                },

                child: Container(
                  width: 44,
                  height: 44,

                  decoration:
                      const BoxDecoration(
                    color:
                        Colors.white,

                    shape:
                        BoxShape.circle,
                  ),

                  child: Icon(
                    isFavorite(
                      placeId,
                    )

                        ? Icons.favorite

                        : Icons
                            .favorite_border,

                    color:
                        isFavorite(
                      placeId,
                    )

                            ? Colors.red

                            : Colors.grey,
                  ),
                ),
              ),
            ),

            Positioned(
              left: 22,
              right: 22,
              bottom: 22,

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [

                  Text(
                    hotel['name']
                            ?.toString() ??
                        '-',

                    maxLines: 1,

                    overflow:
                        TextOverflow
                            .ellipsis,

                    style:
                        const TextStyle(
                      color:
                          Colors.white,

                      fontSize: 20,

                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  Text(
                    hotel['address']
                            ?.toString() ??
                        'Unknown location',

                    maxLines: 1,

                    overflow:
                        TextOverflow
                            .ellipsis,

                    style:
                        const TextStyle(
                      color:
                          Colors.white70,

                      fontSize: 14,
                    ),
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

                        size: 18,
                      ),

                      const SizedBox(
                        width: 5,
                      ),

                      Text(
                        hotel['rating']
                                ?.toString() ??
                            '0',

                        style:
                            const TextStyle(
                          color:
                              Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

  Widget _discoverCard(
    dynamic hotel,
  ) {

    final image =
        hotel['photo_url']
                ?.toString() ??
            '';

    return Container(
      width: 170,

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          26,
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
                const Offset(0, 8),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment
                .start,

        children: [

          ClipRRect(
            borderRadius:
                const BorderRadius.only(
              topLeft:
                  Radius.circular(
                26,
              ),

              topRight:
                  Radius.circular(
                26,
              ),
            ),

            child: image.isNotEmpty

                ? Image.network(
                    image,

                    width: 170,
                    height: 120,

                    fit: BoxFit.cover,

                    errorBuilder:
                        (
                      _,
                      __,
                      ___,
                    ) {

                      return Container(
                        width: 170,
                        height: 120,

                        color:
                            Colors.grey
                                .shade300,
                      );
                    },
                  )

                : Container(
                    width: 170,
                    height: 120,

                    color:
                        Colors.grey
                            .shade300,
                  ),
          ),

          Expanded(
            child: Padding(
              padding:
                  const EdgeInsets.all(
                14,
              ),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [

                  Text(
                    hotel['name']
                            ?.toString() ??
                        '-',

                    maxLines: 2,

                    overflow:
                        TextOverflow
                            .ellipsis,

                    style:
                        const TextStyle(
                      fontWeight:
                          FontWeight.bold,

                      fontSize: 16,
                    ),
                  ),

                  const Spacer(),

                  Text(
                    hotel['address']
                            ?.toString() ??
                        'Unknown location',

                    maxLines: 1,

                    overflow:
                        TextOverflow
                            .ellipsis,

                    style:
                        TextStyle(
                      color:
                          Colors.grey
                              .shade600,

                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
