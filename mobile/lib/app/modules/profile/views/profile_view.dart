import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/profile_controller.dart';

import '../../../routes/app_routes.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        appBar: AppBar(
          title: const Text('Mi perfil'),
          actions: [
            IconButton(
              onPressed: controller.loadProfile,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: _content(),
      ),
    );
  }

  Widget _content() {
    if (controller.isLoading.value) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (controller.errorMessage.value.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 60,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 12),
              Text(
                controller.errorMessage.value,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: controller.loadProfile,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final user = controller.user.value;

    if (user == null) {
      return const Center(
        child: Text('No se encontró información del perfil.'),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFF2563EB),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 42,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person_rounded,
                  size: 48,
                  color: Color(0xFF2563EB),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                user.name ?? 'Cliente',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                user.email ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        _infoTile(
          icon: Icons.phone_outlined,
          title: 'Teléfono',
          value: user.phone?.isNotEmpty == true ? user.phone! : 'No registrado',
        ),
        _infoTile(
          icon: Icons.location_on_outlined,
          title: 'Dirección general',
          value: user.address?.isNotEmpty == true
              ? user.address!
              : 'No registrada',
        ),
        _infoTile(
          icon: Icons.verified_user_outlined,
          title: 'Rol',
          value: user.role ?? 'customer',
        ),

        const SizedBox(height: 20),

        ElevatedButton.icon(
          onPressed: _showEditProfileSheet,
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Editar perfil'),
        ),

        const SizedBox(height: 12),

        OutlinedButton.icon(
          onPressed: controller.goToAddresses,
          icon: const Icon(Icons.local_shipping_outlined),
          label: const Text('Mis direcciones de envío'),
        ),

        const SizedBox(height: 12),

        OutlinedButton.icon(
          onPressed: () => Get.toNamed(AppRoutes.orders),
          icon: const Icon(Icons.receipt_long_outlined),
          label: const Text('Mis órdenes'),
        ),

        const SizedBox(height: 12),

        OutlinedButton.icon(
          onPressed: () => Get.toNamed(AppRoutes.reviews),
          icon: const Icon(Icons.rate_review_outlined),
          label: const Text('Mis reseñas'),
        ),

        const SizedBox(height: 12),

        OutlinedButton.icon(
          onPressed: _showChangePasswordSheet,
          icon: const Icon(Icons.lock_outline),
          label: const Text('Cambiar contraseña'),
        ),
      ],
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF2563EB),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEditProfileSheet() {
    controller.prepareProfileForm();

    Get.bottomSheet(
      Obx(
        () => Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(26),
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Editar perfil',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: controller.nameController,
                    decoration: InputDecoration(
                      labelText: 'Nombre',
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: controller.phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Teléfono',
                      prefixIcon: const Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: controller.addressController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Dirección general',
                      prefixIcon: const Icon(Icons.location_on_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed:
                              controller.isSaving.value ? null : () => Get.back(),
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: controller.isSaving.value
                              ? null
                              : controller.updateProfile,
                          child: Text(
                            controller.isSaving.value
                                ? 'Guardando...'
                                : 'Guardar',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showChangePasswordSheet() {
    Get.bottomSheet(
      Obx(
        () => Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(26),
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cambiar contraseña',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  _passwordField(
                    controller: controller.currentPasswordController,
                    label: 'Contraseña actual',
                    obscure: controller.obscureCurrentPassword.value,
                    onToggle: controller.toggleCurrentPassword,
                  ),

                  const SizedBox(height: 14),

                  _passwordField(
                    controller: controller.passwordController,
                    label: 'Nueva contraseña',
                    obscure: controller.obscurePassword.value,
                    onToggle: controller.togglePassword,
                  ),

                  const SizedBox(height: 14),

                  _passwordField(
                    controller: controller.passwordConfirmationController,
                    label: 'Confirmar contraseña',
                    obscure: controller.obscurePasswordConfirmation.value,
                    onToggle: controller.togglePasswordConfirmation,
                  ),

                  const SizedBox(height: 22),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: controller.isPasswordSaving.value
                              ? null
                              : () => Get.back(),
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: controller.isPasswordSaving.value
                              ? null
                              : controller.changePassword,
                          child: Text(
                            controller.isPasswordSaving.value
                                ? 'Guardando...'
                                : 'Actualizar',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            obscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}