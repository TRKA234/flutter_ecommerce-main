import 'dart:convert';
import 'package:frontend_ecommerce/model/ModelProduct.dart';
import 'package:http/http.dart' as http;


class ProductService {
  static const String baseUrl = 'http://10.0.2.2:3000/products'; // Port 3000 sesuai backend

  // GET ALL
  Future<List<Product>> getProducts() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body)['data'];
      return data.map((item) => Product.fromJson(item)).toList();
    } else {
      throw Exception("Gagal mengambil data");
    }
  }

  // CREATE
  Future<bool> addProduct(Product product) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(product.toJson()),
    );
    return response.statusCode == 200;
  }

  // UPDATE
  Future<bool> updateProduct(int id, Product product) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(product.toJson()),
    );
    return response.statusCode == 200;
  }

  // DELETE
  Future<bool> deleteProduct(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    return response.statusCode == 200;
  }
  // Ambil detail satu produk berdasarkan ID
Future<Product> getProductById(int id) async {
  final response = await http.get(Uri.parse('$baseUrl/$id'));
  if (response.statusCode == 200) {
    return Product.fromJson(jsonDecode(response.body)['data']);
  } else {
    throw Exception("Gagal mengambil detail produk");
  }
}
}