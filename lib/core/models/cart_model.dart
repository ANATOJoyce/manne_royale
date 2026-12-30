import 'api_entity_model.dart';

class CartModel extends ApiEntityModel {
  CartModel(super.json);

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return CartModel(data);
  }
}
