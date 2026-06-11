import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../constants/colors.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() =>
      _WelcomeScreenState();
}

class _WelcomeScreenState
    extends State<WelcomeScreen> {

  late PageController _pageController;

  int _currentPage = 0;

  final List<WelcomePage> welcomePages = [

    WelcomePage(
      image:
          'assets/images/onboarding1.jpg',

      title:
          'Explore Your Destination',

      subtitle:
          'We Provide the Best Accommodation',

      description:
          'Jelajahi ribuan akomodasi terbaik dengan harga terjangkau dan kualitas terjamin',
    ),

    WelcomePage(
      image:
          'assets/images/onboarding2.jpg',

      title:
          'Pesan dengan Mudah',

      subtitle:
          'Proses Booking yang Cepat',

      description:
          'Pesan akomodasi impian Anda hanya dalam beberapa klik',
    ),

    WelcomePage(
      image:
          'assets/images/onboarding3.jpg',

      title:
          'Nikmati Kenyamanan',

      subtitle:
          'Pengalaman Menginap Terbaik',

      description:
          'Kualitas layanan terjamin dengan ribuan review positif dari tamu',
    ),
  ];

  @override
  void initState() {
    super.initState();

    _pageController =
        PageController();
  }

  @override
  void dispose() {

    _pageController.dispose();

    super.dispose();
  }

  void _navigateToLogin() {

    Navigator.of(context)
        .pushReplacementNamed(
      '/login',
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    final size =
        MediaQuery.of(context).size;

    return Scaffold(
      body: SafeArea(

        top: false,
        bottom: false,

        child: Stack(
          children: [

            // PAGE VIEW
            PageView.builder(
              controller:
                  _pageController,

              itemCount:
                  welcomePages.length,

              onPageChanged:
                  (index) {

                setState(() {
                  _currentPage =
                      index;
                });
              },

              itemBuilder:
                  (
                context,
                index,
              ) {

                final page =
                    welcomePages[index];

                return _buildWelcomePage(
                  page,
                  size,
                );
              },
            ),

            // TOP BAR
            Positioned(
              top: 55,
              left: 24,
              right: 24,

              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment
                        .spaceBetween,

                children: [

                  SmoothPageIndicator(
                    controller:
                        _pageController,

                    count:
                        welcomePages
                            .length,

                    effect:
                        WormEffect(

                      dotColor:
                          Colors.white
                              .withOpacity(
                        0.45,
                      ),

                      activeDotColor:
                          Colors.white,

                      dotHeight: 8,
                      dotWidth: 8,
                      spacing: 8,
                    ),
                  ),

                  GestureDetector(
                    onTap:
                        _navigateToLogin,

                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),

                      decoration:
                          BoxDecoration(
                        color: Colors.white
                            .withOpacity(
                          0.18,
                        ),

                        borderRadius:
                            BorderRadius.circular(
                          20,
                        ),

                        border: Border.all(
                          color:
                              Colors.white,
                        ),
                      ),

                      child: const Text(
                        'Lewati',

                        style: TextStyle(
                          color:
                              Colors.white,

                          fontSize: 12,

                          fontWeight:
                              FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // BOTTOM BUTTON
            Positioned(
              left: 24,
              right: 24,
              bottom: 50,

              child: Container(
                height: 58,

                decoration:
                    BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(
                    30,
                  ),

                  border: Border.all(
                    color:
                        cornflowerBlue
                            .withOpacity(
                      0.7,
                    ),

                    width: 2,
                  ),

                  color:
                      cornflowerBlue
                          .withOpacity(
                    0.18,
                  ),

                  boxShadow: [

                    BoxShadow(
                      color:
                          cornflowerBlue
                              .withOpacity(
                        0.22,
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

                child: Material(
                  color: Colors.transparent,

                  child: InkWell(
                    borderRadius:
                        BorderRadius.circular(
                      30,
                    ),

                    onTap: () {

                      if (_currentPage <
                          welcomePages
                                  .length -
                              1) {

                        _pageController
                            .nextPage(
                          duration:
                              const Duration(
                            milliseconds:
                                300,
                          ),

                          curve:
                              Curves.easeInOut,
                        );

                      } else {

                        _navigateToLogin();
                      }
                    },

                    child: Padding(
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
                            _currentPage <
                                    welcomePages
                                            .length -
                                        1

                                ? 'Next'

                                : 'Get Started',

                            style:
                                const TextStyle(
                              color:
                                  Colors.white,

                              fontSize: 16,

                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),

                          const Icon(
                            Icons.arrow_forward,
                            color:
                                Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // PAGE
  // =========================
  Widget _buildWelcomePage(
    WelcomePage page,
    Size size,
  ) {

    return Stack(
      fit: StackFit.expand,

      children: [

        // IMAGE
        Image.asset(
          page.image,

          fit: BoxFit.cover,
        ),

        // OVERLAY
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
                    .withOpacity(
                  0.12,
                ),

                Colors.black
                    .withOpacity(
                  0.45,
                ),

                Colors.black
                    .withOpacity(
                  0.82,
                ),
              ],
            ),
          ),
        ),

        // CONTENT
        Positioned(
          left: 24,
          right: 24,
          bottom: 160,

          child: ConstrainedBox(
            constraints:
                BoxConstraints(
              maxWidth: size.width,
            ),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              mainAxisSize:
                  MainAxisSize.min,

              children: [

                Text(
                  page.title,

                  style:
                      const TextStyle(
                    fontSize: 40,

                    fontWeight:
                        FontWeight.bold,

                    color:
                        Colors.white,

                    height: 1.15,
                  ),
                ),

                const SizedBox(
                  height: 10,
                ),

                Text(
                  page.subtitle,

                  style:
                      const TextStyle(
                    fontSize: 22,

                    fontWeight:
                        FontWeight.w600,

                    color:
                        Colors.white,
                  ),
                ),

                const SizedBox(
                  height: 18,
                ),

                Text(
                  page.description,

                  style: TextStyle(
                    fontSize: 15,

                    height: 1.5,

                    color: Colors.white
                        .withOpacity(
                      0.9,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// =========================
// MODEL
// =========================
class WelcomePage {

  final String image;
  final String title;
  final String subtitle;
  final String description;

  WelcomePage({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.description,
  });
}

