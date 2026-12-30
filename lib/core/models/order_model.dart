import 'api_entity_model.dart';

class OrderModel extends ApiEntityModel {
  OrderModel(super.json);

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return OrderModel(data);
  }
}
