import 'package:flutter/material.dart';
import 'package:frontend_ecommerce/model/ModelProduct.dart';
import 'package:frontend_ecommerce/services/product_services.dart';

import 'product_form.dart';
import 'product_detail.dart';

class AdminProductsPage extends StatefulWidget {
  const AdminProductsPage({super.key}); // Ditambahkan Key

  @override
  _AdminProductsPageState createState() => _AdminProductsPageState();
}

class _AdminProductsPageState extends State<AdminProductsPage> {
  final ProductService _service = ProductService();

  // --- PALET WARNA ---
  final Color kCreamBg = const Color(0xFFF5F2EB);
  final Color kNavyPrimary = const Color(0xFF2C365A);
  final Color kGoldAccent = const Color(0xFFC4BC80);

  void _refresh() {
    if (mounted) setState(() {});
  }

  // DIALOG KONFIRMASI (Custom Design)
  void _confirmDelete(int id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red[50],
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.delete_outline, color: Colors.red),
            ),
            const SizedBox(width: 10),
            Text(
              "Hapus Produk",
              style: TextStyle(
                color: kNavyPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: Text(
          "Apakah Anda yakin ingin menghapus '$name'?\nData yang dihapus tidak dapat dikembalikan.",
          style: TextStyle(color: Colors.grey[600]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            onPressed: () async {
              Navigator.pop(context);
              bool ok = await _service.deleteProduct(id);

              if (!mounted) return; // Pengaman async gap

              if (ok) {
                _refresh();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text("Produk berhasil dihapus"),
                    backgroundColor: kNavyPrimary,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCreamBg,
      appBar: AppBar(
        title: const Text(
          "Inventory Produk",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: kNavyPrimary,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 130.0),
        child: FloatingActionButton.extended(
          backgroundColor: kGoldAccent,
          elevation: 5,
          icon: Icon(Icons.add, color: kNavyPrimary),
          label: Text(
            "Tambah Produk",
            style: TextStyle(color: kNavyPrimary, fontWeight: FontWeight.bold),
          ),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => ProductFormPage()),
          ).then((_) => _refresh()),
        ),
      ),

      body: FutureBuilder<List<Product>>(
        future: _service.getProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: kNavyPrimary),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.inventory_2_outlined,
                      size: 60,
                      color: kGoldAccent,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    "Inventory Kosong",
                    style: TextStyle(
                      color: kNavyPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Text(
                    "Mulai tambahkan produk jualanmu",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final p = snapshot.data![index];
              return _buildProductCard(p);
            },
          );
        },
      ),
    );
  }

  Widget _buildProductCard(Product p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: kNavyPrimary.withValues(alpha: 0.08), // Perbaikan deprecated
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (c) => ProductDetailPage(productId: p.id!),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: kCreamBg,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.shopping_bag_outlined,
                      color: kNavyPrimary,
                      size: 30,
                    ),
                  ),
                ),
                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: kNavyPrimary,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Rp ${p.price}",
                        style: TextStyle(
                          color: kGoldAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                Row(
                  children: [
                    _actionButton(
                      icon: Icons.edit,
                      color: Colors.blueAccent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (c) => ProductFormPage(product: p),
                        ),
                      ).then((_) => _refresh()),
                    ),
                    const SizedBox(width: 8),
                    _actionButton(
                      icon: Icons.delete_outline,
                      color: Colors.redAccent,
                      onTap: () => _confirmDelete(p.id!, p.name),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1), // Perbaikan deprecated
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}
