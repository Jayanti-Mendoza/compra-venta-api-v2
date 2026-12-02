import '../models/paypal_create_response_model.dart';
import '../providers/payment_provider.dart';

class PaymentRepository {
  final PaymentProvider _paymentProvider = PaymentProvider();

  Future<PayPalCreateResponseModel> createPayPalPayment({
    required int orderId,
  }) async {
    final response = await _paymentProvider.createPayPalPayment(
      orderId: orderId,
    );

    return PayPalCreateResponseModel.fromJson(response);
  }
}
