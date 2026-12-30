import 'api_entity_model.dart';

class WalletModel extends ApiEntityModel {
  WalletModel(super.json);

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return WalletModel(data);
  }
}
