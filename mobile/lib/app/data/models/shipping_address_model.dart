class ShippingAddressModel {
  final int? id;
  final int? userId;
  final String? address;
  final String? city;
  final String? state;
  final String? zipCode;
  final String? country;

  ShippingAddressModel({
    this.id,
    this.userId,
    this.address,
    this.city,
    this.state,
    this.zipCode,
    this.country,
  });

  factory ShippingAddressModel.fromJson(Map<String, dynamic> json) {
    return ShippingAddressModel(
      id: json['id'],
      userId: json['user_id'],
      address: json['address']?.toString(),
      city: json['city']?.toString(),
      state: json['state']?.toString(),
      zipCode: json['zip_code']?.toString(),
      country: json['country']?.toString(),
    );
  }
}
