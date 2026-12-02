import 'user_model.dart';

class AuthModel {
  final bool success;
  final String message;
  final UserModel? user;
  final String? token;
  final String? tokenType;

  AuthModel({
    required this.success,
    required this.message,
    this.user,
    this.token,
    this.tokenType,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};

    return AuthModel(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      user: data['user'] != null
          ? UserModel.fromJson(Map<String, dynamic>.from(data['user']))
          : null,
      token: data['token']?.toString(),
      tokenType: data['token_type']?.toString(),
    );
  }
}
