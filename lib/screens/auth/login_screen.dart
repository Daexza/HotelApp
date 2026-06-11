
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../services/api_service.dart';
import '../../services/auth_session.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
  });

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends State<LoginScreen> {
  late TextEditingController
      _usernameController;

  late TextEditingController
      _passwordController;

  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _usernameController =
        TextEditingController();

    _passwordController =
        TextEditingController();
  }

  @override
  void dispose() {
    _usernameController.dispose();

    _passwordController.dispose();

    super.dispose();
  }

  // LOGIN
  Future<void> _login() async {
    // VALIDATION
    if (_usernameController.text
            .trim()
            .isEmpty ||
        _passwordController.text
            .trim()
            .isEmpty) {
      _showSnackBar(
        'Please fill all fields',
      );

      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result =
          await ApiService.login(
        _usernameController.text
            .trim(),
        _passwordController.text
            .trim(),
      );

      print(result);

      if (!mounted) return;

      // LOGIN SUCCESS
      if (result['status'] == 'ok') {
        final userData =
            result['data'];

        final username =
            userData['username'] ??
                _usernameController
                    .text;

        final role =
            userData['role'] ??
                'user';

        // SAVE SESSION
        await AuthSession()
            .saveSession(
          username,
          role,
        );

        _showSnackBar(
          'Login successful',
          success: true,
        );

        // ROLE REDIRECT
        Future.delayed(
          const Duration(
            milliseconds: 700,
          ),
          () {
            if (!mounted) return;

            // ADMIN
            if (role == 'admin') {
              Navigator.of(context)
                  .pushReplacementNamed(
                '/dashboard-admin',
              );
            }

            // USER
            else {
              Navigator.of(context)
                  .pushReplacementNamed(
                '/dashboard-user',
              );
            }
          },
        );
      }

      // LOGIN FAILED
      else {
        _showSnackBar(
          result['message'] ??
              'Invalid username or password',
        );
      }
    } catch (e) {
      print(e);

      _showSnackBar(
        'Failed to connect to server',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // SNACKBAR
  void _showSnackBar(
    String message, {
    bool success = false,
  }) {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(message),

        backgroundColor: success
            ? Colors.green
            : Colors.red.shade400,

        behavior:
            SnackBarBehavior.floating,

        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
                  14),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // BACKGROUND IMAGE
          SizedBox(
            width: double.infinity,
            height:
                MediaQuery.of(context)
                    .size
                    .height,

            child: Image.asset(
              'assets/images/login_bg.jpg',
              fit: BoxFit.cover,
            ),
          ),

          // DARK OVERLAY
          Container(
            color: Colors.black
                .withOpacity(0.18),
          ),

          // CONTENT
          SafeArea(
            child: SingleChildScrollView(
              child: Container(
                height:
                    MediaQuery.of(context)
                        .size
                        .height,

                alignment:
                    Alignment.bottomCenter,

                child: ClipRRect(
                  borderRadius:
                      const BorderRadius
                          .only(
                    topLeft:
                        Radius.circular(
                            40),

                    topRight:
                        Radius.circular(
                            40),
                  ),

                  child: BackdropFilter(
                    filter:
                        ImageFilter.blur(
                      sigmaX: 22,
                      sigmaY: 22,
                    ),

                    child: Container(
                      width:
                          double.infinity,

                      decoration:
                          BoxDecoration(
                        gradient:
                            LinearGradient(
                          begin: Alignment
                              .topCenter,
                          end: Alignment
                              .bottomCenter,
                          colors: [
                            Colors.white
                                .withOpacity(
                                    0.16),

                            Colors.white
                                .withOpacity(
                                    0.22),

                            Colors.white
                                .withOpacity(
                                    0.32),
                          ],
                        ),

                        borderRadius:
                            const BorderRadius
                                .only(
                          topLeft:
                              Radius.circular(
                                  40),

                          topRight:
                              Radius.circular(
                                  40),
                        ),

                        border: Border.all(
                          color: Colors
                              .white
                              .withOpacity(
                                  0.18),
                        ),
                      ),

                      child: Padding(
                        padding:
                            const EdgeInsets
                                .fromLTRB(
                          28,
                          42,
                          28,
                          40,
                        ),

                        child: Column(
                          mainAxisSize:
                              MainAxisSize
                                  .min,

                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [
                            // TITLE
                            const Text(
                              'Sign In',
                              style:
                                  TextStyle(
                                fontSize:
                                    34,

                                fontWeight:
                                    FontWeight
                                        .w700,

                                color: Colors
                                    .white,
                              ),
                            ),

                            const SizedBox(
                                height: 8),

                            Text(
                              'Welcome back to StayMap',
                              style:
                                  TextStyle(
                                color: Colors
                                    .white70,

                                fontSize:
                                    15,
                              ),
                            ),

                            const SizedBox(
                                height: 34),

                            // USERNAME
                            _buildTextField(
                              controller:
                                  _usernameController,

                              hintText:
                                  'Username',

                              icon: Icons
                                  .person_outline,
                            ),

                            const SizedBox(
                                height: 18),

                            // PASSWORD
                            _buildPasswordField(),

                            const SizedBox(
                                height: 14),

                            Align(
                              alignment:
                                  Alignment
                                      .centerRight,

                              child:
                                  GestureDetector(
                                child:
                                    const Text(
                                  'Forgot Password?',
                                  style:
                                      TextStyle(
                                    color:
                                        Colors.white,
                                    fontWeight:
                                        FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(
                                height: 28),

                            // BUTTON
                            SizedBox(
                              width: double
                                  .infinity,

                              height: 58,

                              child:
                                  ElevatedButton(
                                style:
                                    ElevatedButton.styleFrom(
                                  backgroundColor:
                                      cornflowerBlue,

                                  elevation:
                                      0,

                                  shape:
                                      RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                            40),
                                  ),
                                ),

                                onPressed:
                                    _isLoading
                                        ? null
                                        : _login,

                                child: _isLoading
                                    ? const CircularProgressIndicator(
                                        color:
                                            Colors.white,
                                      )
                                    : const Text(
                                        'Sign In',
                                        style:
                                            TextStyle(
                                          color:
                                              Colors.white,

                                          fontSize:
                                              16,

                                          fontWeight:
                                              FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),

                            const SizedBox(
                                height: 30),

                            // SOCIAL TEXT
                            const Center(
                              child: Text(
                                'Or sign in with',
                                style:
                                    TextStyle(
                                  color: Colors
                                      .white70,
                                ),
                              ),
                            ),

                            const SizedBox(
                                height: 20),

                            // SOCIAL BUTTONS
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment
                                      .center,

                              children: [
                                _buildSocialButton(
                                  Icons
                                      .g_mobiledata,
                                ),

                                const SizedBox(
                                    width:
                                        14),

                                _buildSocialButton(
                                  Icons
                                      .facebook,
                                ),

                                const SizedBox(
                                    width:
                                        14),

                                _buildSocialButton(
                                  Icons.apple,
                                ),
                              ],
                            ),

                            const SizedBox(
                                height: 28),

                            // SIGN UP
                            Center(
                              child:
                                  GestureDetector(
                                onTap: () {
                                  Navigator.of(
                                          context)
                                      .pushNamed(
                                          '/register');
                                },

                                child:
                                    RichText(
                                  text:
                                      const TextSpan(
                                    children: [
                                      TextSpan(
                                        text:
                                            "Don't have an account? ",

                                        style:
                                            TextStyle(
                                          color:
                                              Colors.white70,
                                        ),
                                      ),

                                      TextSpan(
                                        text:
                                            'Sign Up',

                                        style:
                                            TextStyle(
                                          color:
                                              Colors.white,

                                          fontWeight:
                                              FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // TEXT FIELD
  Widget _buildTextField({
    required TextEditingController
        controller,

    required String hintText,

    required IconData icon,
  }) {
    return TextField(
      controller: controller,

      style: const TextStyle(
        color: Colors.white,
      ),

      decoration: InputDecoration(
        hintText: hintText,

        hintStyle: TextStyle(
          color: Colors.white
              .withOpacity(0.7),
        ),

        filled: true,

        fillColor:
            Colors.white.withOpacity(
                0.14),

        prefixIcon: Icon(
          icon,

          color: Colors.white
              .withOpacity(0.75),
        ),

        enabledBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
                  18),

          borderSide: BorderSide(
            color: Colors.white
                .withOpacity(0.35),

            width: 1,
          ),
        ),

        focusedBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
                  18),

          borderSide:
              const BorderSide(
            color: Colors.white,
            width: 1.4,
          ),
        ),

        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
                  18),
        ),

        contentPadding:
            const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
      ),
    );
  }

  // PASSWORD FIELD
  Widget _buildPasswordField() {
    return TextField(
      controller:
          _passwordController,

      obscureText:
          _obscurePassword,

      style: const TextStyle(
        color: Colors.white,
      ),

      decoration: InputDecoration(
        hintText: 'Password',

        hintStyle: TextStyle(
          color: Colors.white
              .withOpacity(0.7),
        ),

        filled: true,

        fillColor:
            Colors.white.withOpacity(
                0.14),

        prefixIcon: Icon(
          Icons.lock_outline,

          color: Colors.white
              .withOpacity(0.75),
        ),

        suffixIcon:
            GestureDetector(
          onTap: () {
            setState(() {
              _obscurePassword =
                  !_obscurePassword;
            });
          },

          child: Icon(
            _obscurePassword
                ? Icons
                    .visibility_off_outlined
                : Icons
                    .visibility_outlined,

            color: Colors.white
                .withOpacity(0.75),
          ),
        ),

        enabledBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
                  18),

          borderSide: BorderSide(
            color: Colors.white
                .withOpacity(0.35),

            width: 1,
          ),
        ),

        focusedBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
                  18),

          borderSide:
              const BorderSide(
            color: Colors.white,
            width: 1.4,
          ),
        ),

        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
                  18),
        ),

        contentPadding:
            const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
      ),
    );
  }

  // SOCIAL BUTTON
  Widget _buildSocialButton(
      IconData icon) {
    return Container(
      width: 56,
      height: 56,

      decoration: BoxDecoration(
        color:
            Colors.white.withOpacity(
                0.12),

        borderRadius:
            BorderRadius.circular(
                18),

        border: Border.all(
          color: Colors.white
              .withOpacity(0.18),
        ),
      ),

      child: Icon(
        icon,
        color: Colors.white,
      ),
    );
  }
}

