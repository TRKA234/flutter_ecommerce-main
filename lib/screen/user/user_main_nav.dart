import 'package:flutter/material.dart';
import 'package:frontend_ecommerce/screen/user/home_customer.dart';
import 'package:frontend_ecommerce/screen/user/profile.dart';
import 'package:frontend_ecommerce/screen/user/review.dart';

class CustomerMainNav extends StatefulWidget {
  @override
  _CustomerMainNavState createState() => _CustomerMainNavState();
}

class _CustomerMainNavState extends State<CustomerMainNav> {
  int _currentIndex = 0;

  // --- PALET WARNA MODERN EMERALD ---
  final Color primaryEmerald = const Color(0xFF004D40);
  final Color accentMint = const Color(0xFF26A69A);
  final Color softBg = const Color(0xFFF4F7F6);

  final List<Widget> _pages = [
    CustomerHomePage(),
    ReviewPage(),
    CustomerProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softBg,
      body: _pages[_currentIndex],

      // Bottom Navigation Bar dengan desain melengkung dan bayangan lembut
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: primaryEmerald.withOpacity(0.08),
              blurRadius: 25,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },

            backgroundColor: Colors.white,
            selectedItemColor: primaryEmerald,
            unselectedItemColor: Colors.grey[300],
            selectedFontSize: 12,
            unselectedFontSize: 12,
            type: BottomNavigationBarType.fixed,
            elevation: 0,

            selectedLabelStyle: TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              color: primaryEmerald,
            ),

            items: [
              BottomNavigationBarItem(
                icon: _buildIcon(
                  Icons.grid_view_outlined,
                  Icons.grid_view_rounded,
                  0,
                ),
                label: 'Beranda',
              ),
              BottomNavigationBarItem(
                icon: _buildIcon(
                  Icons.chat_bubble_outline_rounded,
                  Icons.chat_bubble_rounded,
                  1,
                ),
                label: 'Ulasan',
              ),
              BottomNavigationBarItem(
                icon: _buildIcon(
                  Icons.person_outline_rounded,
                  Icons.person_rounded,
                  2,
                ),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper untuk icon dengan animasi indikator bulat yang halus
  Widget _buildIcon(IconData unselectedIcon, IconData selectedIcon, int index) {
    bool isSelected = _currentIndex == index;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      padding: EdgeInsets.all(isSelected ? 10 : 0),
      decoration: BoxDecoration(
        color: isSelected ? accentMint.withOpacity(0.12) : Colors.transparent,
        shape: BoxShape.circle,
      ),
      child: Icon(
        isSelected ? selectedIcon : unselectedIcon,
        size: isSelected ? 26 : 24,
        color: isSelected ? primaryEmerald : Colors.grey[400],
      ),
    );
  }
}
