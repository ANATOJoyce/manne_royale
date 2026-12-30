import 'api_entity_model.dart';

class PaymentModel extends ApiEntityModel {
  PaymentModel(super.json);

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return PaymentModel(data);
  }
}
