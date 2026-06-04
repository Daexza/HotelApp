import 'dart:ui';

import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../services/api_service.dart';
import '../../services/auth_session.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() =>
      _RegisterScreenState();
}

class _RegisterScreenState
    extends State<RegisterScreen> {
  late TextEditingController
      _usernameController;

  late TextEditingController
      _passwordController;

  late TextEditingController
      _confirmPasswordController;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword =
      true;

  bool _agreeTerms = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _usernameController =
        TextEditingController();

    _passwordController =
        TextEditingController();

    _confirmPasswordController =
        TextEditingController();
  }

  @override
  void dispose() {
    _usernameController.dispose();

    _passwordController.dispose();

    _confirmPasswordController
        .dispose();

    super.dispose();
  }

  // REGISTER
  void _register() async {
    if (_usernameController.text
            .isEmpty ||
        _passwordController.text
            .isEmpty ||
        _confirmPasswordController
            .text
            .isEmpty) {
      _showSnackBar(
        'Please fill all fields',
      );
      return;
    }

    if (_passwordController.text !=
        _confirmPasswordController
            .text) {
      _showSnackBar(
        'Password does not match',
      );
      return;
    }

    if (_passwordController
            .text.length <
        6) {
      _showSnackBar(
        'Password must be at least 6 characters',
      );
      return;
    }

    if (!_agreeTerms) {
      _showSnackBar(
        'Please agree to terms',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result =
          await ApiService.register(
        _usernameController.text,
        _passwordController.text,
      );

      print(result);

      if (!mounted) return;

      if (result['status'] == 'ok') {
        final userData =
            result['data'];

        await AuthSession().saveSession(
          userData['username'],
          userData['role'],
        );

        _showSnackBar(
          'Register successful',
          success: true,
        );

        Future.delayed(
          const Duration(
            milliseconds: 700,
          ),
          () {
            Navigator.of(context)
                .pushReplacementNamed(
                    '/home');
          },
        );
      } else {
        _showSnackBar(
          result['message'] ??
              'Register failed',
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
          // FULL BACKGROUND IMAGE
          SizedBox(
            width: double.infinity,
            height:
                MediaQuery.of(context)
                    .size
                    .height,

            child: Image.asset(
              'assets/images/register_bg.jpg',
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
                              'Sign Up',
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
                              'Create your StayMap account',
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
                            _buildPasswordField(
                              controller:
                                  _passwordController,

                              hintText:
                                  'Password',

                              obscureText:
                                  _obscurePassword,

                              onToggle: () {
                                setState(() {
                                  _obscurePassword =
                                      !_obscurePassword;
                                });
                              },
                            ),

                            const SizedBox(
                                height: 18),

                            // CONFIRM PASSWORD
                            _buildPasswordField(
                              controller:
                                  _confirmPasswordController,

                              hintText:
                                  'Confirm Password',

                              obscureText:
                                  _obscureConfirmPassword,

                              onToggle: () {
                                setState(() {
                                  _obscureConfirmPassword =
                                      !_obscureConfirmPassword;
                                });
                              },
                            ),

                            const SizedBox(
                                height: 20),

                            // TERMS
                            Row(
                              children: [
                                SizedBox(
                                  width:
                                      24,
                                  height:
                                      24,

                                  child:
                                      Checkbox(
                                    value:
                                        _agreeTerms,

                                    activeColor:
                                        cornflowerBlue,

                                    checkColor:
                                        Colors.white,

                                    side:
                                        BorderSide(
                                      color: Colors
                                          .white
                                          .withOpacity(
                                              0.7),
                                    ),

                                    shape:
                                        RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(
                                              6),
                                    ),

                                    onChanged:
                                        (
                                      value,
                                    ) {
                                      setState(
                                          () {
                                        _agreeTerms =
                                            value ??
                                                false;
                                      });
                                    },
                                  ),
                                ),

                                const SizedBox(
                                    width:
                                        12),

                                const Expanded(
                                  child:
                                      Text(
                                    'I agree to the Terms & Conditions',

                                    style:
                                        TextStyle(
                                      color: Colors
                                          .white70,

                                      fontSize:
                                          14,
                                    ),
                                  ),
                                ),
                              ],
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
                                        : _register,

                                child: _isLoading
                                    ? const CircularProgressIndicator(
                                        color:
                                            Colors.white,
                                      )
                                    : const Text(
                                        'Create Account',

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
                                'Or sign up with',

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

                            // LOGIN
                            Center(
                              child:
                                  GestureDetector(
                                onTap: () {
                                  Navigator.pop(
                                      context);
                                },

                                child:
                                    RichText(
                                  text:
                                      const TextSpan(
                                    children: [
                                      TextSpan(
                                        text:
                                            'Already have an account? ',

                                        style:
                                            TextStyle(
                                          color:
                                              Colors.white70,
                                        ),
                                      ),

                                      TextSpan(
                                        text:
                                            'Sign In',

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
  Widget _buildPasswordField({
    required TextEditingController
        controller,

    required String hintText,

    required bool obscureText,

    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,

      obscureText: obscureText,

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
          Icons.lock_outline,

          color: Colors.white
              .withOpacity(0.75),
        ),

        suffixIcon:
            GestureDetector(
          onTap: onToggle,

          child: Icon(
            obscureText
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

