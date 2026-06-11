
import 'package:flutter/material.dart';

import 'screens/auth/welcome_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';

import 'screens/Admin/dashboard_admin_screen.dart';
import 'screens/Admin/add_hotel_screen.dart';
import 'screens/Admin/favorites_admin_screen.dart';
import 'screens/Admin/profile_admin_screen.dart';

// import 'screens/users/dashboard_user_screen.dart';

import 'services/auth_session.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AuthSession().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthSession();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StayMap',

      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Poppins',

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6495ED),
        ),

        scaffoldBackgroundColor: Colors.white,
      ),

      // AUTO LOGIN
      initialRoute: auth.isLoggedIn
          ? auth.isAdmin
              ? '/dashboard-admin'
              : '/dashboard-user'
          : '/welcome',

      routes: {
        // AUTH
        '/welcome': (context) =>
            const WelcomeScreen(),

        '/login': (context) =>
            const LoginScreen(),

        '/register': (context) =>
            const RegisterScreen(),

        // ADMIN
        '/dashboard-admin': (context) =>
            const DashboardAdminScreen(),

        '/add-hotel': (context) =>
            const AddHotelScreen(),

        '/favorites-admin': (context) =>
            const FavoritesAdminScreen(),

        '/profile-admin': (context) =>
            const ProfileAdminScreen(),

        // USER
        // '/dashboard-user': (context) =>
        //     const DashboardUserScreen(),
      },

      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) {
            return Scaffold(
              appBar: AppBar(
                title: const Text(
                  'Page Not Found',
                ),
              ),

              body: const Center(
                child: Text(
                  'Page not found',
                ),
              ),
            );
          },
        );
      },
    );
  }
}
