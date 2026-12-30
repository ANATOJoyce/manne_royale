import 'api_entity_model.dart';

class NotificationModel extends ApiEntityModel {
  NotificationModel(super.json);

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return NotificationModel(data);
  }
}
