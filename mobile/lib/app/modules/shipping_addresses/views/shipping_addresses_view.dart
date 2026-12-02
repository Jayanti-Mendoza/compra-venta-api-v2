import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/shipping_address_model.dart';
import '../controllers/shipping_addresses_controller.dart';

class ShippingAddressesView extends GetView<ShippingAddressesController> {
  const ShippingAddressesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        appBar: AppBar(
          title: const Text('Mis direcciones'),
          actions: [
            IconButton(
              onPressed: controller.loadAddresses,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: _content(),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            controller.prepareCreateForm();
            _showAddressForm();
          },
          icon: const Icon(Icons.add_location_alt_outlined),
          label: const Text('Agregar'),
        ),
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
                onPressed: controller.loadAddresses,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (controller.addresses.isEmpty) {
      return RefreshIndicator(
        onRefresh: controller.loadAddresses,
        child: ListView(
          children: const [
            SizedBox(height: 130),
            Icon(
              Icons.location_off_outlined,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Center(
              child: Text(
                'Aún no tienes direcciones registradas.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.loadAddresses,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        itemCount: controller.addresses.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final address = controller.addresses[index];

          return _addressCard(address);
        },
      ),
    );
  }

  Widget _addressCard(ShippingAddressModel address) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.location_on_outlined,
            color: Color(0xFF2563EB),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  address.address ?? 'Dirección',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${address.city ?? ''}, ${address.state ?? ''}',
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'CP: ${address.zipCode ?? '-'} | ${address.country ?? ''}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') {
                controller.prepareEditForm(address);
                _showAddressForm();
              }

              if (value == 'delete') {
                _confirmDelete(address);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'edit',
                child: Text('Editar'),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text('Eliminar'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddressForm() {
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
                  Text(
                    controller.isEditing
                        ? 'Editar dirección'
                        : 'Nueva dirección',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    controller: controller.addressController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Dirección',
                      prefixIcon: const Icon(Icons.home_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: controller.cityController,
                    decoration: InputDecoration(
                      labelText: 'Ciudad',
                      prefixIcon: const Icon(Icons.location_city_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: controller.stateController,
                    decoration: InputDecoration(
                      labelText: 'Estado / Departamento',
                      prefixIcon: const Icon(Icons.map_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: controller.zipCodeController,
                    decoration: InputDecoration(
                      labelText: 'Código postal',
                      prefixIcon: const Icon(Icons.markunread_mailbox_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: controller.countryController,
                    decoration: InputDecoration(
                      labelText: 'País',
                      prefixIcon: const Icon(Icons.public_outlined),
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
                              : controller.saveAddress,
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

  void _confirmDelete(ShippingAddressModel address) {
    Get.dialog(
      AlertDialog(
        title: const Text('Eliminar dirección'),
        content: const Text(
          '¿Estás seguro de eliminar esta dirección de envío?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteAddress(address);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}