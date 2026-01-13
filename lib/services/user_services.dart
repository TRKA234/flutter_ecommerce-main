import 'dart:convert';
import 'package:frontend_ecommerce/model/ModelUser.dart';
import 'package:http/http.dart' as http;

import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = 'http://10.0.2.2:4000';

  // ================= LOGIN =================
  Future<LoginResponse> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final data = jsonDecode(response.body);
      final loginRes = LoginResponse.fromJson(data);

      if (loginRes.success && loginRes.token != null) {
        await saveToken(loginRes.token!);
        if (loginRes.role != null) {
          await saveRole(loginRes.role!);
        }
      }

      return loginRes;
    } catch (e) {
      return LoginResponse(
        success: false,
        message: "Gagal terhubung ke server",
      );
    }
  }

  // ================= REGISTER =================
  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
    String role,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'role': role,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal terhubung ke server',
      };
    }
  }

  // ================= TOKEN =================
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // ================= ROLE =================
  Future<void> saveRole(String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_role', role);
  }

  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_role');
  }

  // ================= PROFILE =================
  Future<User?> getProfile() async {
    try {
      final token = await getToken();
      if (token == null) return null;

      final response = await http.get(
        Uri.parse('$baseUrl/users/me'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return User.fromJson(json['data']);
      }
      return null;
    } catch (e) {
      print("Get Profile Error: $e");
      return null;
    }
  }

  // ================= GET ALL USERS (ADMIN) =================
  Future<List<User>> getAllUsers() async {
    try {
      final token = await getToken();
      if (token == null) {
        throw Exception("Token tidak ditemukan");
      }

      final response = await http.get(
        Uri.parse('$baseUrl/users'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List usersJson = data['data'];
        return usersJson.map((e) => User.fromJson(e)).toList();
      } else {
        throw Exception("Gagal ambil user");
      }
    } catch (e) {
      throw Exception("Error getAllUsers: $e");
    }
  }

  // ================= LOGOUT =================
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
