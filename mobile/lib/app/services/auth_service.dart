import 'package:get/get.dart';

import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import 'token_service.dart';

class AuthService extends GetxService {
  final TokenService _tokenService = Get.find<TokenService>();
  final AuthRepository _authRepository = AuthRepository();

  final RxBool isLoggedIn = false.obs;
  final Rxn<UserModel> currentUser = Rxn<UserModel>();

  @override
  void onInit() {
    super.onInit();

    isLoggedIn.value = _tokenService.hasToken();
    currentUser.value = _tokenService.getUser();
  }

  Future<bool> checkSession() async {
    if (!_tokenService.hasToken()) {
      await clearSession();
      return false;
    }

    try {
      final user = await _authRepository.me();

      currentUser.value = user;
      await _tokenService.saveUser(user);

      isLoggedIn.value = true;
      return true;
    } catch (_) {
      await clearSession();
      return false;
    }
  }

  Future<void> saveSession({
    required String token,
    required UserModel user,
  }) async {
    await _tokenService.saveToken(token);
    await _tokenService.saveUser(user);

    currentUser.value = user;
    isLoggedIn.value = true;
  }

  Future<void> logout() async {
    try {
      if (_tokenService.hasToken()) {
        await _authRepository.logout();
      }
    } catch (_) {
      // Aunque falle el endpoint, igual limpiamos sesión local.
    }

    await clearSession();
  }

  Future<void> clearSession() async {
    await _tokenService.clearSession();

    currentUser.value = null;
    isLoggedIn.value = false;
  }

  Future<void> updateCurrentUser(UserModel user) async {
    currentUser.value = user;
    await _tokenService.saveUser(user);
  }

}
