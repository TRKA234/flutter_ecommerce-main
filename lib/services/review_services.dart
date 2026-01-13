import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/reviewsModel.dart';

class ReviewService {
  // Gunakan 10.0.2.2 untuk emulator, atau IP asli laptop jika pakai HP
  final String baseUrl = "http://10.0.2.2:5002";

  Future<List<ReviewModel>> getAllReviews() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/reviews"));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        // Cek jika datanya List
        if (decoded is List) {
          return decoded.map((e) => ReviewModel.fromJson(e)).toList();
        }
        // Cek jika datanya Map (karena ada error Map vs List tadi)
        else if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('data')) {
            List<dynamic> list = decoded['data'];
            return list.map((e) => ReviewModel.fromJson(e)).toList();
          }
          return [ReviewModel.fromJson(decoded)];
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<ReviewModel>> getReviewsByProduct(int productId) async {
    try {
      final url = "$baseUrl/reviews/$productId";
      print("Request ke: $url");

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        // AMBIL ISI data[]
        final List list = decoded["data"];

        return list.map((e) => ReviewModel.fromJson(e)).toList();
      }

      return [];
    } catch (e) {
      print("Error Flutter: $e");
      return [];
    }
  }

  Future<bool> postReview(ReviewModel review) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/reviews"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(review.toJson()),
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
