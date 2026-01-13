import 'package:flutter/material.dart';
import 'package:frontend_ecommerce/model/ModelProduct.dart';
import 'package:frontend_ecommerce/services/product_services.dart';

class ProductFormPage extends StatefulWidget {
  final Product? product;
  ProductFormPage({this.product});

  @override
  _ProductFormPageState createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController();
  bool _isLoading = false;

  // --- PALET WARNA MODERN EMERALD ---
  final Color primaryColor = const Color(0xFF004D40); // Deep Emerald
  final Color accentColor = const Color(0xFF26A69A); // Mint Green
  final Color bgColor = const Color(0xFFF4F7F6);

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _priceController.text = widget.product!.price.toString();
      _descController.text = widget.product!.description;
    }
  }

  void _save() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      final p = Product(
        name: _nameController.text,
        price: double.parse(_priceController.text),
        description: _descController.text,
      );

      bool ok;
      if (widget.product == null) {
        ok = await ProductService().addProduct(p);
      } else {
        ok = await ProductService().updateProduct(widget.product!.id!, p);
      }

      setState(() => _isLoading = false);
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Data berhasil diperbarui"),
            backgroundColor: primaryColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  InputDecoration _customInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: primaryColor.withOpacity(0.6), fontSize: 14),
      prefixIcon: Icon(icon, color: accentColor),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: Colors.grey.withOpacity(0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: accentColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          widget.product == null ? "Add Product" : "Edit Product",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Header dengan Gradient
            Container(
              width: double.infinity,
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryColor, accentColor],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(40),
                ),
              ),
              child: Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  child: const Icon(
                    Icons.image_search,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
            ),

            // 2. Form Section
            Padding(
              padding: const EdgeInsets.fromLTRB(25, 30, 25, 50),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "General Information",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _nameController,
                      decoration: _customInputDecoration(
                        "Product Name",
                        Icons.inventory_2_outlined,
                      ),
                      validator: (v) =>
                          v!.isEmpty ? "Please enter product name" : null,
                    ),
                    const SizedBox(height: 15),

                    TextFormField(
                      controller: _priceController,
                      decoration: _customInputDecoration(
                        "Price (IDR)",
                        Icons.payments_outlined,
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          v!.isEmpty ? "Please enter price" : null,
                    ),
                    const SizedBox(height: 15),

                    TextFormField(
                      controller: _descController,
                      decoration: _customInputDecoration(
                        "Description",
                        Icons.notes_rounded,
                      ).copyWith(alignLabelWithHint: true),
                      maxLines: 4,
                    ),

                    const SizedBox(height: 40),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: _isLoading
                          ? Center(
                              child: CircularProgressIndicator(
                                color: accentColor,
                              ),
                            )
                          : ElevatedButton(
                              onPressed: _save,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                                elevation: 8,
                                shadowColor: primaryColor.withOpacity(0.4),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: Text(
                                widget.product == null
                                    ? "SAVE PRODUCT"
                                    : "UPDATE PRODUCT",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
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
}
