import 'dart:ui';
import 'package:flutter/material.dart';
import '../constants/colors.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final bool isAdmin;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    this.isAdmin = false,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 24,
      right: 24,
      bottom: 24,

      child: ClipRRect(
        borderRadius:
            BorderRadius.circular(40),

        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 18,
            sigmaY: 18,
          ),

          child: Container(
            height: 78,

            decoration: BoxDecoration(
              color: cornflowerBlue
                  .withOpacity(0.82),

              borderRadius:
                  BorderRadius.circular(40),

              border: Border.all(
                color:
                    Colors.white.withOpacity(
                  0.15,
                ),
              ),

              boxShadow: [
                BoxShadow(
                  color: Colors.black
                      .withOpacity(0.08),

                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),

            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceAround,

              children: [
                _navItem(
                  context,
                  Icons.home_rounded,
                  0,
                  isAdmin
                      ? '/dashboard-admin'
                      : '/dashboard-user',
                ),

                if (isAdmin)
                  _navItem(
                    context,
                    Icons.add_business_rounded,
                    1,
                    '/add-hotel',
                  ),

                _navItem(
                  context,
                  Icons.favorite_rounded,
                  isAdmin ? 2 : 1,
                  isAdmin
                      ? '/favorites-admin'
                      : '/favorites-user',
                ),

                _navItem(
                  context,
                  Icons.person_rounded,
                  isAdmin ? 3 : 2,
                  isAdmin
                      ? '/profile-admin'
                      : '/profile-user',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    BuildContext context,
    IconData icon,
    int index,
    String route,
  ) {
    final isSelected =
        currentIndex == index;

    return GestureDetector(
      onTap: () {
        if (!isSelected) {
          Navigator.pushReplacementNamed(
            context,
            route,
          );
        }
      },

      child: AnimatedContainer(
        duration:
            const Duration(milliseconds: 250),

        width: 54,
        height: 54,

        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white
              : Colors.white.withOpacity(
                  0.15,
                ),

          shape: BoxShape.circle,
        ),

        child: Icon(
          icon,

          color: isSelected
              ? cornflowerBlue
              : Colors.white,

          size: 28,
        ),
      ),
    );
  }
}