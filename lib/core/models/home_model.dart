import 'user_model.dart';
import 'manne_model.dart';

class HomeModel {
  final UserModel? user;
  final num? walletBalance;
  final Map<String, dynamic>? activeOrder;
  final ManneModel? currentManne;
  final dynamic urgentAvailability;
  final List<dynamic> offers;
  final int unreadNotifications;

  const HomeModel({
    this.user,
    this.walletBalance,
    this.activeOrder,
    this.currentManne,
    this.urgentAvailability,
    this.offers = const [],
    this.unreadNotifications = 0,
  });

  factory HomeModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return HomeModel(
      user: data['user'] is Map<String, dynamic>
          ? UserModel.fromJson(data['user'])
          : null,
      walletBalance: data['wallet_balance'] as num?,
      activeOrder: data['active_order'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(data['active_order'])
          : null,
      currentManne: data['current_manne'] is Map<String, dynamic>
          ? ManneModel.fromJson(data['current_manne'])
          : null,
      urgentAvailability: data['urgent_availability'],
      offers: data['offers'] is List ? List<dynamic>.from(data['offers']) : [],
      unreadNotifications:
          int.tryParse('${data['unread_notifications'] ?? 0}') ?? 0,
    );
  }
}
