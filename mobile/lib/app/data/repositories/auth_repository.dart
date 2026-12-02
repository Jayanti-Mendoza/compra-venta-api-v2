import '../models/auth_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';

class AuthRepository {
  final AuthProvider _authProvider = AuthProvider();

  Future<AuthModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _authProvider.login(
      email: email,
      password: password,
    );

    return AuthModel.fromJson(Map<String, dynamic>.from(response));
  }

  Future<AuthModel> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? phone,
    String? address,
  }) async {
    final response = await _authProvider.register(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
      phone: phone,
      address: address,
    );

    return AuthModel.fromJson(Map<String, dynamic>.from(response));
  }

  Future<UserModel> me() async {
    final response = await _authProvider.me();

    final data = response['data'] as Map<String, dynamic>? ?? {};
    final user = data['user'] as Map<String, dynamic>? ?? {};

    return UserModel.fromJson(user);
  }

  Future<void> logout() async {
    await _authProvider.logout();
  }
}
