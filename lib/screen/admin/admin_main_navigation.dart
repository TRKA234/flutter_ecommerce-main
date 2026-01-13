import 'package:flutter/material.dart';
import 'package:frontend_ecommerce/screen/admin/list_user.dart';
import 'package:frontend_ecommerce/screen/admin/products.dart';
import 'package:frontend_ecommerce/screen/admin/profile.dart';

class AdminMainNavigation extends StatefulWidget {
  const AdminMainNavigation({super.key}); // Ditambahkan Key

  @override
  _AdminMainNavigationState createState() => _AdminMainNavigationState();
}

class _AdminMainNavigationState extends State<AdminMainNavigation> {
  int _selectedIndex = 0;

  // --- PALET WARNA ---
  final Color kNavyPrimary = const Color(0xFF2C365A);
  final Color kGoldAccent = const Color(0xFFC4BC80);

  // Daftar Halaman - Pastikan AdminProductsPage, AdminUsersPage, dan AdminProfilePage sudah ada
  final List<Widget> _pages = [
    const AdminProductsPage(),
    AdminUsersPage(),
    AdminProfilePage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Membuat konten mengalir di belakang navbar floating

      body: _pages[_selectedIndex],

      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: kNavyPrimary,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: kNavyPrimary.withValues(alpha: 0.4), // Fix deprecated
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildCustomNavItem(
                index: 0,
                icon: Icons.inventory_2_rounded,
                label: "Produk",
              ),
              _buildCustomNavItem(
                index: 1,
                icon: Icons.group_rounded,
                label: "Users",
              ),
              _buildCustomNavItem(
                index: 2,
                icon: Icons.account_circle_rounded,
                label: "Profil",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    bool isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 20 : 10,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white.withValues(alpha: 0.15)
              : Colors.transparent, // Fix deprecated
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? kGoldAccent
                  : Colors.white.withValues(alpha: 0.5), // Fix deprecated
              size: 24,
            ),
            if (isSelected) ...[
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
