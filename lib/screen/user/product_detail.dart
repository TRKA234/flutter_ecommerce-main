import 'package:flutter/material.dart';
import 'package:frontend_ecommerce/model/ModelProduct.dart';
import 'package:frontend_ecommerce/screen/user/review.dart';
import 'package:frontend_ecommerce/services/cart_services.dart';
import 'package:frontend_ecommerce/services/user_services.dart';

class ProductDetailPage extends StatelessWidget {
  final Product product;
  ProductDetailPage({required this.product});

  final CartService _cartService = CartService();
  final AuthService _authService = AuthService();

  // --- PALET WARNA MODERN EMERALD ---
  final Color primaryEmerald = const Color(0xFF004D40);
  final Color accentMint = const Color(0xFF26A69A);
  final Color softBg = const Color(0xFFF4F7F6);

  // Fungsi Tambah ke Keranjang
  void _handleAddToCart(BuildContext context) async {
    final user = await _authService.getProfile();
    if (user != null) {
      await _cartService.addToCart(user.id, product.id!, 1);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Berhasil ditambah ke keranjang"),
          backgroundColor: primaryEmerald,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: softBg,
      body: Stack(
        children: [
          // 1. AREA GAMBAR (BACKGROUND LAYER)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenHeight * 0.45,
            child: Container(
              color: softBg,
              child: Hero(
                tag: 'product-${product.id}', // Animasi transisi dari Home
                child: Center(
                  child: Icon(
                    Icons.inventory_2_outlined,
                    size: 140,
                    color: accentMint.withOpacity(0.3),
                  ),
                ),
              ),
            ),
          ),

          // 2. AREA KONTEN (FOREGROUND LAYER)
          Positioned(
            top: screenHeight * 0.38,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
                boxShadow: [
                  BoxShadow(
                    color: primaryEmerald.withOpacity(0.08),
                    blurRadius: 30,
                    offset: const Offset(0, -10),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25.0),
                child: Column(
                  children: [
                    const SizedBox(height: 15),
                    Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 25),

                    // KONTEN SCROLLABLE
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header: Nama & Harga
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    product.name,
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: primaryEmerald,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Text(
                                  "Rp ${product.price}",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: accentMint,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),
                            Divider(color: Colors.grey[100], thickness: 1.5),
                            const SizedBox(height: 20),

                            // Judul Deskripsi
                            Text(
                              "Informasi Produk",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: primaryEmerald,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              product.description.isEmpty
                                  ? "Detail produk belum tersedia untuk saat ini."
                                  : product.description,
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.6,
                                color: Colors.grey[600],
                              ),
                            ),

                            const SizedBox(height: 30),

                            // Ulasan Section
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Ulasan Pembeli",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: primaryEmerald,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (c) => ReviewPage(
                                          productId: product.id,
                                          productName: product.name,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    "Semua",
                                    style: TextStyle(
                                      color: accentMint,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Tombol Tulis Review (Premium Style)
                            InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (c) => ReviewPage(
                                      productId: product.id,
                                      productName: product.name,
                                    ),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(15),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 15,
                                ),
                                decoration: BoxDecoration(
                                  color: softBg,
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: accentMint.withOpacity(0.1),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.edit_note_rounded,
                                      color: accentMint,
                                    ),
                                    const SizedBox(width: 15),
                                    const Expanded(
                                      child: Text(
                                        "Tulis pengalaman belanja Anda",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 14,
                                      color: primaryEmerald,
                                    ),
                                  ],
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
            ),
          ),

          // 3. CUSTOM APP BAR
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildTopCircleButton(
                      context,
                      Icons.arrow_back_ios_new_rounded,
                      () => Navigator.pop(context),
                    ),
                    _buildTopCircleButton(
                      context,
                      Icons.favorite_border_rounded,
                      () {}, // Fungsi Wishlist (opsional)
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // 4. BOTTOM BAR
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () => _handleAddToCart(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryEmerald,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: const Text(
            "TAMBAH KE KERANJANG",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopCircleButton(
    BuildContext context,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
          ],
        ),
        child: Icon(icon, size: 18, color: primaryEmerald),
      ),
    );
  }
}
