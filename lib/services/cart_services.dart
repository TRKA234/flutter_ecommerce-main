import 'dart:convert';

  import 'package:frontend_ecommerce/model/ModelCart.dart';
import 'package:http/http.dart' as http;


  class CartService {
    final String baseUrl = "http://10.0.2.2:8000"; 
    // emulator: 10.0.2.2
    // device asli: IP laptop

  Future<ModelCart> getCart(int userId) async {
  final response = await http.get(
    Uri.parse("$baseUrl/carts/$userId"),
  );

  print("STATUS: ${response.statusCode}");
  print("BODY: ${response.body}");

  if (response.statusCode == 200) {
    return modelCartFromJson(response.body);
  } else {
    throw Exception("Gagal mengambil cart");
  }
}

    Future<bool> addToCart(int userId, int productId, int qty) async {
      try {
        final response = await http.post(
          Uri.parse("$baseUrl/carts"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "user_id": userId,
            "product_id": productId,
            "quantity": qty
          }),
        );

        return response.statusCode == 200;
      } catch (e) {
        print("❌ addToCart error: $e");
        return false;
      }
    }

    // UPDATE QTY
    Future<bool> updateQty(int userId, int productId, int qty) async {
      try {
        final response = await http.put(
          Uri.parse("$baseUrl/carts"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "user_id": userId,
            "product_id": productId,
            "quantity": qty
          }),
        );
        return response.statusCode == 200;
      } catch (e) {
        return false;
      }
    }
Future<bool> deleteItem(int userId, int productId) async {
  try {
    final response = await http.delete(
      Uri.parse("$baseUrl/carts/$userId/$productId"),
      headers: {"Content-Type": "application/json"},
    );

    if (response.statusCode == 200) {
      return true; // sukses dihapus
    } else {
      print("Gagal delete item: ${response.body}");
      return false;
    }
  } catch (e) {
    print("Error delete item: $e");
    return false;
  }
}

  }