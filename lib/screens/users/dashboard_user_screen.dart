// // lib/screens/dashboard_screen.dart
// import 'package:flutter/material.dart';
// import '../../widgets/bottom_nav_bar.dart';
// import 'favorites_user_screen.dart';

// class DashboardUserScreen extends StatefulWidget {
//   const DashboardUserScreen({super.key});

//   @override
//   State<DashboardUserScreen> createState() => _DashboardScreenState();
// }

// class _DashboardScreenState extends State<DashboardUserScreen> {
//   int _currentIndex = 0;
//   late final List<Widget> _screens;

//   @override
//   void initState() {
//     super.initState();
//     _screens = [
//       //const HomeScreen(),
//       const FavoritesScreen(),
//       // const ProfileScreen(),
//     ];
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _screens[_currentIndex],
//       bottomNavigationBar: BottomNavBar(
//         currentIndex: _currentIndex,
//         onTap: (index) {
//           setState(() {
//             _currentIndex = index;
//           });
//         },
//       ),
//     );
//   }
// }