import 'api_entity_model.dart';

class LiaisonPointModel extends ApiEntityModel {
  LiaisonPointModel(super.json);

  factory LiaisonPointModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return LiaisonPointModel(data);
  }
}
