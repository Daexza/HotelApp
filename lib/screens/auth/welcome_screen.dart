import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../constants/colors.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late PageController _pageController;
  int _currentPage = 0;

final List<WelcomePage> welcomePages = [
  WelcomePage(
    image: 'assets/images/onboarding1.jpg',
    title: 'Explore Your Destination',
    subtitle: 'We Provide the Best Accommodation',
    description:
        'Jelajahi ribuan akomodasi terbaik dengan harga terjangkau dan kualitas terjamin',
  ),

  WelcomePage(
    image: 'assets/images/onboarding2.jpg',
    title: 'Pesan dengan Mudah',
    subtitle: 'Proses Booking yang Cepat',
    description:
        'Pesan akomodasi impian Anda hanya dalam beberapa klik',
  ),

  WelcomePage(
    image: 'assets/images/onboarding3.jpg',
    title: 'Nikmati Kenyamanan',
    subtitle: 'Pengalaman Menginap Terbaik',
    description:
        'Kualitas layanan terjamin dengan ribuan review positif dari tamu',
  ),
];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToLogin() {
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. PageView Carousel
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: welcomePages.length,
            itemBuilder: (context, index) {
              final page = welcomePages[index];
              return _buildWelcomePage(page);
            },
          ),

          // 2. Header dengan Page Indicator & Skip Button
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Page indicator dots
                    SmoothPageIndicator(
                      controller: _pageController,
                      count: welcomePages.length,
                      effect: WormEffect(
                        dotColor: Colors.white.withValues(alpha: 0.5),
                        activeDotColor: Colors.white,
                        dotHeight: 8,
                        dotWidth: 8,
                        spacing: 8,
                      ),
                    ),
                    // Skip button
                    GestureDetector(
                      onTap: _navigateToLogin,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white,
                            width: 1,
                          ),
                        ),
                        child: const Text(
                          'Lewati',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. Bottom CTA Buttons - Lanjut & Lewati
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: cornflowerBlue.withValues(alpha: 0.7),
                      width: 2,
                    ),
                    color: cornflowerBlue.withValues(alpha: 0.15),
                    boxShadow: [
                      BoxShadow(
                        color: cornflowerBlue.withValues(alpha: 0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        if (_currentPage < welcomePages.length - 1) {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        } else {
                          _navigateToLogin();
                        }
                      },
                      borderRadius: BorderRadius.circular(30),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _currentPage < welcomePages.length - 1 ? 'Next' : 'Get Started',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                              size: 24,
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
  // Widget untuk membangun setiap halaman welcome
  Widget _buildWelcomePage(WelcomePage page) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background Image
        Positioned.fill(
          child: Image.network(
            page.image,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                color: const Color(0xFF6495ED),
                child: const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: const Color(0xFF6495ED),
                child: const Center(
                  child: Icon(
                    Icons.hotel_outlined,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
              );
            },
          ),
        ),

        // Dark Gradient Overlay untuk readability
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.1),
                Colors.black.withValues(alpha: 0.4),
                Colors.black.withValues(alpha: 0.7),
              ],
            ),
          ),
        ),

        // Text Content
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),
              
              // Title - Besar & Bold
              Text(
                page.title,
                style: const TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.2,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              
              // Subtitle
              Text(
                page.subtitle,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 20),
              
              // Description
              Text(
                page.description,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
              
              // Space untuk bottom button
              const SizedBox(height: 140),
            ],
          ),
        ),
      ],
    );
  }
}

// Model untuk data welcome page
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