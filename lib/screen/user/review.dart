import 'package:flutter/material.dart';
import 'package:frontend_ecommerce/model/ModelProduct.dart';
import 'package:frontend_ecommerce/model/reviewsModel.dart';
import 'package:frontend_ecommerce/services/product_services.dart';
import 'package:frontend_ecommerce/services/review_services.dart';

class ReviewPage extends StatefulWidget {
  final int? productId;
  final String? productName;

  ReviewPage({this.productId, this.productName});

  @override
  _ReviewPageState createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final ReviewService _reviewService = ReviewService();
  final ProductService _productService = ProductService();

  // --- PALET WARNA MODERN EMERALD ---
  final Color primaryEmerald = const Color(0xFF004D40);
  final Color accentMint = const Color(0xFF26A69A);
  final Color softBg = const Color(0xFFF4F7F6);
  final Color starGold = const Color(0xFFFFB300);

  final _reviewController = TextEditingController();
  int _selectedRating = 5;
  String _currentProductName = "Memuat...";

  List<Product> _allProducts = [];
  int? _selectedProductId;
  late Future<List<ReviewModel>> _reviewFuture;

  @override
  void initState() {
    super.initState();
    _selectedProductId = widget.productId;
    _loadInitialReviews();
    _loadDataLainnya();
  }

  void _loadInitialReviews() {
    _reviewFuture = (widget.productId == null)
        ? _reviewService.getAllReviews()
        : _reviewService.getReviewsByProduct(widget.productId!);
  }

  Future<void> _loadDataLainnya() async {
    await _fetchListProducts();
    if (mounted) {
      _fetchHeaderName();
      setState(() {});
    }
  }

  Future<void> _fetchListProducts() async {
    try {
      List<Product> products = await _productService.getProducts();
      if (mounted) {
        setState(() => _allProducts = products);
      }
    } catch (e) {
      debugPrint("Error ambil produk: $e");
    }
  }

  void _fetchHeaderName() {
    if (widget.productName != null) {
      setState(() => _currentProductName = widget.productName!);
    } else if (widget.productId != null) {
      final p = _allProducts.firstWhere(
        (element) => element.id == widget.productId,
        orElse: () => Product(
          id: widget.productId!,
          name: "Produk #${widget.productId}",
          price: 0,
          description: '',
        ),
      );
      setState(() => _currentProductName = p.name);
    } else {
      setState(() => _currentProductName = "Semua Ulasan");
    }
  }

  void _loadReviews() {
    setState(() {
      _loadInitialReviews();
    });
  }

  String _getProductName(int id) {
    if (_allProducts.isEmpty) return "Loading...";
    try {
      return _allProducts.firstWhere((p) => p.id == id).name;
    } catch (e) {
      return "Produk #$id";
    }
  }

  void _showAddReviewDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                left: 25,
                right: 25,
                top: 15,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    "Berikan Penilaian",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: primaryEmerald,
                    ),
                  ),
                  const Text(
                    "Ceritakan pengalaman Anda menggunakan produk ini",
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 25),

                  // Product Info/Selector
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: softBg,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: widget.productId == null
                        ? DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              isExpanded: true,
                              value: _selectedProductId,
                              hint: const Text("Pilih Produk"),
                              items: _allProducts
                                  .map(
                                    (p) => DropdownMenuItem(
                                      value: p.id,
                                      child: Text(p.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setModalState(() => _selectedProductId = v),
                            ),
                          )
                        : ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              "Produk",
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                            subtitle: Text(
                              _currentProductName,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: primaryEmerald,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 25),

                  // Stars
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        return IconButton(
                          onPressed: () =>
                              setModalState(() => _selectedRating = index + 1),
                          icon: Icon(
                            index < _selectedRating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: starGold,
                            size: 40,
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: _reviewController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: "Apa yang Anda sukai dari produk ini?",
                      filled: true,
                      fillColor: softBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryEmerald,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () async {
                        if (_selectedProductId == null) return;
                        final newReview = ReviewModel(
                          productId: _selectedProductId!,
                          review: _reviewController.text,
                          rating: _selectedRating,
                        );
                        bool ok = await _reviewService.postReview(newReview);
                        if (ok && mounted) {
                          Navigator.pop(context);
                          _reviewController.clear();
                          _loadReviews();
                        }
                      },
                      child: const Text(
                        "Kirim Ulasan",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: primaryEmerald, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Ulasan Pelanggan",
          style: TextStyle(
            color: primaryEmerald,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddReviewDialog,
        label: const Text(
          "Tulis Ulasan",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        icon: const Icon(Icons.rate_review_outlined),
        backgroundColor: primaryEmerald,
      ),
      body: FutureBuilder<List<ReviewModel>>(
        future: _reviewFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: primaryEmerald),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty)
            return _buildEmptyState();

          final reviews = snapshot.data!;
          double avgRating =
              reviews.map((e) => e.rating).reduce((a, b) => a + b) /
              reviews.length;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _buildSummaryHeader(avgRating, reviews.length),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildReviewCard(reviews[index]),
                    childCount: reviews.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: 80),
              ), // Space for FAB
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryHeader(double avg, int total) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                avg.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 45,
                  fontWeight: FontWeight.bold,
                  color: primaryEmerald,
                ),
              ),
              Text(
                "dari 5.0",
                style: TextStyle(color: Colors.grey[400], fontSize: 12),
              ),
            ],
          ),
          const SizedBox(width: 30),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: List.generate(
                    5,
                    (i) => Icon(
                      i < avg.round()
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: starGold,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  "Berdasarkan $total ulasan pelanggan",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(ReviewModel review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: accentMint.withOpacity(0.1),
                    child: Icon(
                      Icons.person_outline,
                      color: accentMint,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Pelanggan Terverifikasi",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        _getProductName(review.productId),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(Icons.star_rounded, color: starGold, size: 16),
                  Text(
                    " ${review.rating}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            review.review,
            style: TextStyle(color: Colors.grey[700], height: 1.5),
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
            Icons.chat_bubble_outline_rounded,
            size: 70,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 15),
          Text(
            "Belum Ada Ulasan",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: primaryEmerald,
            ),
          ),
          const Text(
            "Jadilah yang pertama memberikan kesan!",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
