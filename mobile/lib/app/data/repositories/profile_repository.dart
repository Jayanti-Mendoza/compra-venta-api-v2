import '../models/user_model.dart';
import '../providers/profile_provider.dart';

class ProfileRepository {
  final ProfileProvider _profileProvider = ProfileProvider();

  Future<UserModel> getProfile() async {
    final response = await _profileProvider.getProfile();

    final data = response['data'] as Map<String, dynamic>? ?? {};
    final user = data['user'] as Map<String, dynamic>? ?? {};

    return UserModel.fromJson(user);
  }

  Future<UserModel> updateProfile({
    required String name,
    String? phone,
    String? address,
  }) async {
    final response = await _profileProvider.updateProfile(
      name: name,
      phone: phone,
      address: address,
    );

    final data = response['data'] as Map<String, dynamic>? ?? {};
    final user = data['user'] as Map<String, dynamic>? ?? {};

    return UserModel.fromJson(user);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _profileProvider.changePassword(
      currentPassword: currentPassword,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
  }
}
