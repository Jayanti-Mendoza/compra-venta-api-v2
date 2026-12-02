class PaymentModel {
  final int? id;
  final int? orderId;
  final String? paymentMethod;
  final double amount;
  final String? transactionId;
  final String? status;

  PaymentModel({
    this.id,
    this.orderId,
    this.paymentMethod,
    required this.amount,
    this.transactionId,
    this.status,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'],
      orderId: json['order_id'],
      paymentMethod: json['payment_method']?.toString(),
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0,
      transactionId: json['transaction_id']?.toString(),
      status: json['status']?.toString(),
    );
  }
}
