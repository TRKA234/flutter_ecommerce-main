class User {
  final int id;
  final String name;
  final String email;
  final String role;

  User({required this.id, required this.name, required this.email, required this.role});

  // Mapping JSON ke Object User
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],
    );
  }
}

class LoginResponse {
  final bool success;
  final String message;
  final String? token;
  final String? role;

  LoginResponse({
    required this.success,
    required this.message,
    this.token,
    this.role,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'],
      message: json['message'],
      token: json['data'] != null ? json['data']['token'] : null,
      role: json['data'] != null ? json['data']['role'] : null,
    );
  }
}