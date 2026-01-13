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

  final _reviewController = TextEditingController();
  int _selectedRating = 5;
  String _currentProductName = "Memuat...";

  List<Product> _allProducts = [];
  int? _selectedProductId;
  late Future<List<ReviewModel>> _reviewFuture;

  // --- PALET WARNA MODERN EMERALD ---
  final Color primaryColor = const Color(0xFF004D40);
  final Color accentColor = const Color(0xFF26A69A);
  final Color bgColor = const Color(0xFFF4F7F6);

  @override
  void initState() {
    super.initState();
    _selectedProductId = widget.productId;
    _initializeReviews();
    _loadDataLainnya();
  }

  void _initializeReviews() {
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
      if (mounted) setState(() => _allProducts = products);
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
      builder: (context) => _buildAddReviewSheet(),
    );
  }

  Widget _buildAddReviewSheet() {
    return StatefulBuilder(
      builder: (context, setModalState) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          left: 25,
          right: 25,
          top: 25,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Berikan Ulasan",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 15),

            if (widget.productId == null)
              DropdownButtonFormField<int>(
                isExpanded: true,
                value: _selectedProductId,
                decoration: InputDecoration(
                  labelText: "Pilih Produk",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                items: _allProducts
                    .map(
                      (p) => DropdownMenuItem(value: p.id, child: Text(p.name)),
                    )
                    .toList(),
                onChanged: (v) => setModalState(() => _selectedProductId = v),
              )
            else
              Text(
                "Produk: $_currentProductName",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: accentColor,
                ),
              ),

            const SizedBox(height: 20),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  5,
                  (index) => IconButton(
                    icon: Icon(
                      index < _selectedRating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: Colors.amber,
                      size: 40,
                    ),
                    onPressed: () =>
                        setModalState(() => _selectedRating = index + 1),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _reviewController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Bagaimana pengalaman Anda?",
                filled: true,
                fillColor: bgColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: () async {
                if (_selectedProductId == null ||
                    _reviewController.text.isEmpty)
                  return;
                final newReview = ReviewModel(
                  productId: _selectedProductId!,
                  review: _reviewController.text,
                  rating: _selectedRating,
                );
                bool ok = await _reviewService.postReview(newReview);
                if (ok) {
                  Navigator.pop(context);
                  _reviewController.clear();
                  setState(() => _initializeReviews());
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
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          widget.productId == null
              ? "Customer Feedback"
              : "Reviews: $_currentProductName",
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddReviewDialog,
        label: const Text(
          "Tulis Ulasan",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        icon: const Icon(Icons.rate_review, color: Colors.white),
        backgroundColor: accentColor,
      ),
      body: FutureBuilder<List<ReviewModel>>(
        future: _reviewFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(
              child: CircularProgressIndicator(color: primaryColor),
            );
          if (snapshot.hasError)
            return Center(child: Text("Error: ${snapshot.error}"));
          if (!snapshot.hasData || snapshot.data!.isEmpty)
            return _buildEmptyState();

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(15, 15, 15, 100),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) =>
                _buildReviewCard(snapshot.data![index]),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 80,
            color: primaryColor.withOpacity(0.1),
          ),
          const SizedBox(height: 15),
          Text(
            "Belum ada ulasan",
            style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(ReviewModel r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: accentColor.withOpacity(0.1),
                child: Text(
                  r.rating.toString(),
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getProductName(r.productId),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Row(
                      children: List.generate(
                        5,
                        (i) => Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: i < r.rating ? Colors.amber : Colors.grey[300],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1),
          ),
          Text(
            r.review,
            style: TextStyle(color: Colors.grey[800], height: 1.4),
          ),
        ],
      ),
    );
  }
}
