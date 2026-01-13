import 'package:flutter/material.dart';
import 'package:frontend_ecommerce/model/ModelUser.dart';
import 'package:frontend_ecommerce/screen/admin/list_user.dart';
import 'package:frontend_ecommerce/screen/admin/products.dart';
import 'package:frontend_ecommerce/screen/login.dart';
import 'package:frontend_ecommerce/screen/user/review.dart';
import 'package:frontend_ecommerce/services/user_services.dart';

class AdminProfilePage extends StatelessWidget {
  final AuthService _authService = AuthService();

  // --- PALET WARNA MODERN EMERALD ---
  final Color primaryColor = const Color(0xFF004D40); // Deep Emerald
  final Color accentColor = const Color(0xFF26A69A); // Mint Green
  final Color bgColor = const Color(0xFFF4F7F6);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: FutureBuilder<User?>(
        future: _authService.getProfile(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: primaryColor),
            );
          }

          final user = snapshot.data;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 25, 20, 120),
            children: [
              // 1. PREMIUM ID CARD
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryColor, const Color(0xFF00695C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Elemen Dekoratif Lingkaran
                    Positioned(
                      right: -20,
                      top: -20,
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.white.withOpacity(0.05),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(25),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.admin_panel_settings,
                              size: 45,
                              color: primaryColor,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.name ?? "Administrator",
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  user?.email ?? "admin@system.com",
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accentColor,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    "VERIFIED ADMIN",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              // 2. SYSTEM MANAGEMENT SECTION
              _buildSectionHeader("SYSTEM MANAGEMENT"),

              _buildAdminTile(
                icon: Icons.group_add_outlined,
                title: "User Control",
                subtitle: "Manage customer accounts and access",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => AdminUsersPage()),
                ),
              ),

              _buildAdminTile(
                icon: Icons.inventory_2_outlined,
                title: "Inventory",
                subtitle: "Product catalog and stock levels",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => AdminProductsPage()),
                ),
              ),

              _buildAdminTile(
                icon: Icons.rate_review_outlined,
                title: "Moderation",
                subtitle: "Manage and filter customer reviews",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => ReviewPage()),
                ),
              ),

              const SizedBox(height: 25),

              // 3. ACCOUNT SECTION
              _buildSectionHeader("SESSION"),

              _buildAdminTile(
                icon: Icons.power_settings_new_rounded,
                title: "Sign Out",
                subtitle: "Securely end your admin session",
                isDanger: true,
                onTap: () async {
                  await _authService.logout();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (c) => LoginPage()),
                    (route) => false,
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  // --- WIDGET HELPERS ---

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 5, bottom: 15),
      child: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          color: primaryColor.withOpacity(0.4),
          letterSpacing: 1.5,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildAdminTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDanger
                ? Colors.red.withOpacity(0.1)
                : accentColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            icon,
            color: isDanger ? Colors.redAccent : primaryColor,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isDanger ? Colors.redAccent : primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey[500], fontSize: 12),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          color: Colors.grey[300],
          size: 16,
        ),
      ),
    );
  }
}
