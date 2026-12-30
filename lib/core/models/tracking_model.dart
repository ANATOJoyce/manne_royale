import 'api_entity_model.dart';

class TrackingModel extends ApiEntityModel {
  TrackingModel(super.json);

  factory TrackingModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return TrackingModel(data);
  }
}
