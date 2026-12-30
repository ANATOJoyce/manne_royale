import 'api_entity_model.dart';

class PollModel extends ApiEntityModel {
  PollModel(super.json);

  factory PollModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return PollModel(data);
  }
}
