import 'api_entity_model.dart';

class AddressModel extends ApiEntityModel {
  AddressModel(super.json);

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return AddressModel(data);
  }
}
