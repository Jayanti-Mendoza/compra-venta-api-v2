import 'package:get_storage/get_storage.dart';

import '../data/models/user_model.dart';
import '../utils/env.dart';

class TokenService {
  final GetStorage _storage = GetStorage();

  String? getToken() {
    return _storage.read<String>(Env.storageTokenKey);
  }

  Future<void> saveToken(String token) async {
    await _storage.write(Env.storageTokenKey, token);
  }

  Future<void> removeToken() async {
    await _storage.remove(Env.storageTokenKey);
  }

  bool hasToken() {
    final token = getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> saveUser(UserModel user) async {
    await _storage.write(Env.storageUserKey, user.toJson());
  }

  UserModel? getUser() {
    final data = _storage.read(Env.storageUserKey);

    if (data == null) {
      return null;
    }

    return UserModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> removeUser() async {
    await _storage.remove(Env.storageUserKey);
  }

  Future<void> clearSession() async {
    await removeToken();
    await removeUser();
  }
}
