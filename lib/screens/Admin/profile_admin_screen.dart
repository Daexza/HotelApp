import 'dart:ui';
import 'package:flutter/material.dart';
import '../../services/auth_session.dart';
import '../../services/favorite_service.dart';

class ProfileAdminScreen extends StatefulWidget {
  const ProfileAdminScreen({super.key});

  @override
  State<ProfileAdminScreen> createState() =>
      _ProfileAdminScreenState();
}

class _ProfileAdminScreenState
    extends State<ProfileAdminScreen> {
  final usernameController =
      TextEditingController(text: 'Admin');

  final emailController =
      TextEditingController(
    text: 'admin@staymap.com',
  );

  String profileImage =
      'https://i.pravatar.cc/300';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),

            Transform.translate(
              offset: const Offset(0, -30),

              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),

                decoration: const BoxDecoration(
                  color: Colors.white,

                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                ),

                child: Column(
                  children: [
                    Center(
                      child: Container(
                        width: 70,
                        height: 5,

                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,

                          borderRadius:
                              BorderRadius.circular(
                            20,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 58,
                          backgroundImage:
                              NetworkImage(
                            profileImage,
                          ),
                        ),

                        Positioned(
                          right: 0,
                          bottom: 0,

                          child: GestureDetector(
                            onTap: () {},

                            child: Container(
                              width: 38,
                              height: 38,

                              decoration:
                                  const BoxDecoration(
                                color: Color(
                                  0xFF6495ED,
                                ),

                                shape:
                                    BoxShape.circle,
                              ),

                              child: const Icon(
                                Icons.edit,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Administrator',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Manage StayMap Hotels',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 30),

                    _buildInfoCard(),

                    const SizedBox(height: 24),

                    _buildField(
                      controller:
                          usernameController,
                      hint: 'Username',
                      icon: Icons.person_outline,
                    ),

                    const SizedBox(height: 18),

                    _buildField(
                      controller: emailController,
                      hint: 'Email',
                      icon: Icons.email_outlined,
                    ),

                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      height: 60,

                      child: ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Profile updated',
                              ),
                            ),
                          );
                        },

                        style:
                            ElevatedButton.styleFrom(
                          elevation: 0,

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

                        child: const Text(
                          'Save Changes',

                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      height: 60,

                      child: OutlinedButton(
                        onPressed: () async {

                        FavoriteService().clear();

                        await AuthSession().clearSession();

                        if (!context.mounted) {
                          return;
                        }

                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/login',
                          (route) => false,
                        );
                      },

                        style:
                            OutlinedButton.styleFrom(
                          side: BorderSide(
                            color:
                                Colors.red.shade300,
                          ),

                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(
                              40,
                            ),
                          ),
                        ),

                        child: Text(
                          'Logout',

                          style: TextStyle(
                            color:
                                Colors.red.shade400,
                            fontSize: 18,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 300,

      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(34),
                bottomRight: Radius.circular(34),
              ),

              image: DecorationImage(
                image: AssetImage(
                  'assets/images/header_hotel.jpg',
                ),

                fit: BoxFit.cover,
              ),
            ),
          ),

          Container(
            decoration: BoxDecoration(
              borderRadius:
                  const BorderRadius.only(
                bottomLeft: Radius.circular(34),
                bottomRight: Radius.circular(34),
              ),

              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,

                colors: [
                  Colors.black.withOpacity(0.2),
                  Colors.black.withOpacity(0.65),
                ],
              ),
            ),
          ),

          Positioned(
            top: 60,
            left: 24,
            right: 24,

            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },

                  child: Container(
                    width: 46,
                    height: 46,

                    decoration: BoxDecoration(
                      color:
                          Colors.white.withOpacity(
                        0.18,
                      ),

                      shape: BoxShape.circle,
                    ),

                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),

                const Spacer(),

                ClipRRect(
                  borderRadius:
                      BorderRadius.circular(24),

                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: 10,
                      sigmaY: 10,
                    ),

                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),

                      decoration: BoxDecoration(
                        color:
                            Colors.white.withOpacity(
                          0.12,
                        ),

                        borderRadius:
                            BorderRadius.circular(
                          24,
                        ),
                      ),

                      child: const Text(
                        'Admin Profile',

                        style: TextStyle(
                          color: Colors.white,
                          fontWeight:
                              FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Positioned(
            left: 24,
            bottom: 55,

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  'Profile Settings',

                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 8),

                Text(
                  'Manage your admin account',

                  style: TextStyle(
                    color: Colors.white70,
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

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FB),

        borderRadius:
            BorderRadius.circular(28),
      ),

      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,

            decoration: BoxDecoration(
              color: const Color(0xFF6495ED)
                  .withOpacity(0.15),

              shape: BoxShape.circle,
            ),

            child: const Icon(
              Icons.admin_panel_settings,
              color: Color(0xFF6495ED),
              size: 30,
            ),
          ),

          const SizedBox(width: 16),

          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  'Administrator',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 4),

                Text(
                  'Full access to hotel management',
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,

      decoration: InputDecoration(
        hintText: hint,

        filled: true,
        fillColor: const Color(0xFFF5F7FB),

        prefixIcon: Icon(
          icon,
          color: Colors.grey.shade600,
        ),

        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),

        contentPadding:
            const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
      ),
    );
  }
}

