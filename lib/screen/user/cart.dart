import 'package:flutter/material.dart';
import 'package:frontend_ecommerce/model/ModelCart.dart';
import 'package:frontend_ecommerce/services/cart_services.dart';
import 'package:intl/intl.dart';

class CartScreen extends StatefulWidget {
  final int userId;
  const CartScreen({super.key, required this.userId});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartService _cartService = CartService();

  // --- PALET WARNA MODERN EMERALD ---
  final Color primaryEmerald = const Color(0xFF004D40); // Hijau Tua
  final Color accentMint = const Color(0xFF26A69A); // Mint
  final Color softBg = const Color(0xFFF4F7F6); // Abu-abu Hijau Sangat Muda

  late Future<ModelCart> _cartFuture;
  bool _isLoadingAction = false;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  void _loadCart() {
    setState(() {
      _cartFuture = _cartService.getCart(widget.userId);
    });
  }

  String rupiah(num value) {
    return NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  Future<void> _updateQty(CartItem item, int newQty) async {
    if (newQty < 1) return;
    setState(() => _isLoadingAction = true);
    final success = await _cartService.updateQty(
      widget.userId,
      item.productId,
      newQty,
    );
    if (success) _loadCart();
    if (mounted) setState(() => _isLoadingAction = false);
  }

  Future<void> _confirmDelete(CartItem item) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Hapus Item?",
          style: TextStyle(color: primaryEmerald, fontWeight: FontWeight.bold),
        ),
        content: Text("Keluarkan '${item.name}' dari keranjang belanja Anda?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoadingAction = true);
      final success = await _cartService.deleteItem(
        widget.userId,
        item.productId,
      );
      if (mounted) {
        setState(() => _isLoadingAction = false);
        if (success) {
          _loadCart();
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Gagal menghapus item")));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: primaryEmerald, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Keranjang Saya",
          style: TextStyle(color: primaryEmerald, fontWeight: FontWeight.bold),
        ),
      ),
      body: Stack(
        children: [
          FutureBuilder<ModelCart>(
            future: _cartFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: CircularProgressIndicator(color: accentMint),
                );
              }
              if (snapshot.hasError) {
                return const Center(child: Text("Gagal memuat keranjang"));
              }

              final cart = snapshot.data!;
              if (cart.items.isEmpty) return _buildEmptyState();

              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      itemCount: cart.items.length,
                      itemBuilder: (context, index) =>
                          _buildCreativeCartItem(cart.items[index], index),
                    ),
                  ),
                  _buildReceiptSummary(cart),
                ],
              );
            },
          ),
          if (_isLoadingAction)
            Container(
              color: Colors.white.withOpacity(0.5),
              child: Center(
                child: CircularProgressIndicator(color: primaryEmerald),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_basket_outlined,
            size: 100,
            color: primaryEmerald.withOpacity(0.1),
          ),
          const SizedBox(height: 20),
          Text(
            "Keranjang Kosong",
            style: TextStyle(
              fontSize: 20,
              color: primaryEmerald,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Yuk, cari produk impianmu!",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildCreativeCartItem(CartItem item, int index) {
    return Dismissible(
      key: Key(item.productId.toString()),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        _confirmDelete(item);
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.redAccent.withOpacity(0.8),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_sweep, color: Colors.white, size: 35),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: primaryEmerald.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            // Image Section
            Container(
              width: 90,
              height: 100,
              decoration: BoxDecoration(
                color: accentMint.withOpacity(0.1),
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(20),
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.inventory_2_outlined,
                  color: accentMint,
                  size: 35,
                ),
              ),
            ),

            // Info Section
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: primaryEmerald,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rupiah(item.price),
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Qty Controller
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: softBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              _qtyBtn(
                                Icons.remove,
                                () => _updateQty(item, item.quantity - 1),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: Text(
                                  "${item.quantity}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              _qtyBtn(
                                Icons.add,
                                () => _updateQty(item, item.quantity + 1),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          rupiah(item.subtotal),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: accentMint,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: primaryEmerald),
      ),
    );
  }

  Widget _buildReceiptSummary(ModelCart cart) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: primaryEmerald.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Subtotal", style: TextStyle(color: Colors.grey)),
                Text(
                  rupiah(cart.total),
                  style: TextStyle(
                    color: primaryEmerald,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const Divider(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total Bayar",
                  style: TextStyle(
                    color: primaryEmerald,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  rupiah(cart.total),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: accentMint,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryEmerald,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  "Lanjutkan ke Pembayaran",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
