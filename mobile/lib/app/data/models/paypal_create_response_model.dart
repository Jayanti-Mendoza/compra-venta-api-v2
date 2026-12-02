class PayPalCreateResponseModel {
  final int? orderId;
  final int? paymentId;
  final String? paypalOrderId;
  final String? approvalUrl;

  PayPalCreateResponseModel({
    this.orderId,
    this.paymentId,
    this.paypalOrderId,
    this.approvalUrl,
  });

  factory PayPalCreateResponseModel.fromJson(dynamic response) {
    final data = response is Map && response['data'] is Map
        ? Map<String, dynamic>.from(response['data'])
        : <String, dynamic>{};

    return PayPalCreateResponseModel(
      orderId: int.tryParse(data['order_id']?.toString() ?? ''),
      paymentId: int.tryParse(data['payment_id']?.toString() ?? ''),
      paypalOrderId: data['paypal_order_id']?.toString(),
      approvalUrl: data['approval_url']?.toString(),
    );
  }
}
