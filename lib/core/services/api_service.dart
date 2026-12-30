import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Adresse du serveur : Android Emulator par défaut.
  // Chrome : --dart-define=API_BASE_URL=http://localhost:3333
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3333',
  );

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _tokenKey = 'auth_token';
  static const String _apiPrefix = '/api';

  // =========================================================
  // OUTILS COMMUNS
  // =========================================================

  static String _normalizePhone(String phone) {
    return phone.replaceAll(RegExp(r'\s+'), '');
  }

  // Supprime les champs null avant l'envoi au serveur.
  static Map<String, dynamic> _removeNullValues(Map<String, dynamic> data) {
    return Map<String, dynamic>.from(data)
      ..removeWhere((key, value) => value == null);
  }

  static Uri _buildUri(String path, {Map<String, dynamic>? queryParameters}) {
    final uri = Uri.parse(
      '${baseUrl.replaceAll(RegExp(r'/$'), '')}'
      '$_apiPrefix$path',
    );

    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }

    final parameters = <String, String>{};

    queryParameters.forEach((key, value) {
      if (value != null && value.toString().isNotEmpty) {
        parameters[key] = value.toString();
      }
    });

    return uri.replace(queryParameters: parameters);
  }

  static Future<String?> getToken() {
    return _storage.read(key: _tokenKey);
  }

  static Future<void> _saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  static Future<void> logout() async {
    try {
      await _request('POST', '/auth/logout', authenticated: true);
    } finally {
      await _storage.delete(key: _tokenKey);
    }
  }

  static Future<Map<String, String>> _headers({
    bool authenticated = true,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (authenticated) {
      final token = await getToken();

      if (token == null || token.isEmpty) {
        throw Exception('Token d’authentification manquant.');
      }

      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  static Map<String, dynamic> _decodeResponse(http.Response response) {
    if (response.body.trim().isEmpty) {
      return {};
    }

    final decoded = jsonDecode(response.body);

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    return {'data': decoded};
  }

  static List<dynamic> _extractList(Map<String, dynamic> response) {
    final data = response['data'];

    if (data is List) {
      return data;
    }

    if (data is Map && data['data'] is List) {
      return data['data'] as List;
    }

    return [];
  }

  static String _errorMessage(http.Response response) {
    try {
      final data = _decodeResponse(response);

      if (data['message'] != null) {
        return data['message'].toString();
      }

      if (data['errors'] is List && (data['errors'] as List).isNotEmpty) {
        final error = (data['errors'] as List).first;

        if (error is Map && error['message'] != null) {
          return error['message'].toString();
        }
      }

      if (data['errors'] is Map && (data['errors'] as Map).isNotEmpty) {
        return (data['errors'] as Map).values.first.toString();
      }
    } catch (_) {
      // Réponse non JSON.
    }

    return 'Erreur serveur (${response.statusCode}).';
  }

  static Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool authenticated = true,
  }) async {
    final uri = _buildUri(path, queryParameters: queryParameters);

    final headers = await _headers(authenticated: authenticated);

    late http.Response response;

    switch (method) {
      case 'GET':
        response = await http.get(uri, headers: headers);
        break;

      case 'POST':
        response = await http.post(
          uri,
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        );
        break;

      case 'PUT':
        response = await http.put(
          uri,
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        );
        break;

      case 'PATCH':
        response = await http.patch(
          uri,
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        );
        break;

      case 'DELETE':
        response = await http.delete(
          uri,
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        );
        break;

      default:
        throw Exception('Méthode HTTP non prise en charge.');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return _decodeResponse(response);
    }

    throw Exception(_errorMessage(response));
  }

  // =========================================================
  // AUTHENTIFICATION
  // =========================================================

  static Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String phone,
    String? email,
  }) {
    return _request(
      'POST',
      '/auth/register',
      authenticated: false,
      body: _removeNullValues({
        'first_name': firstName.trim(),
        'last_name': lastName.trim(),
        'phone': _normalizePhone(phone),
        'email': email?.trim().isEmpty ?? true ? null : email!.trim(),
      }),
    );
  }

  static Future<Map<String, dynamic>> sendOtp({required String phone}) {
    return _request(
      'POST',
      '/auth/send-otp',
      authenticated: false,
      body: {'phone': _normalizePhone(phone)},
    );
  }

  static Future<Map<String, dynamic>> verifyOtp({
    required String phone,
    required String code,
  }) {
    return _request(
      'POST',
      '/auth/verify-otp',
      authenticated: false,
      body: {'phone': _normalizePhone(phone), 'code': code.trim()},
    );
  }

  static Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    final response = await _request(
      'POST',
      '/auth/login',
      authenticated: false,
      body: {'phone': _normalizePhone(phone), 'password': password},
    );

    final token = response['access_token'];

    if (token == null || token.toString().isEmpty) {
      throw Exception('Le serveur n’a pas retourné de token.');
    }

    await _saveToken(token.toString());

    return response;
  }

  // =========================================================
  // ACCUEIL ET SONDAGES
  // =========================================================

  static Future<Map<String, dynamic>> getHome() {
    return _request('GET', '/client/home');
  }

  static Future<Map<String, dynamic>> getPoll() {
    return _request('GET', '/client/polls');
  }

  static Future<Map<String, dynamic>> votePoll({
    required int pollId,
    required int optionId,
  }) {
    return _request(
      'POST',
      '/client/polls/$pollId/vote',
      body: {'option_id': optionId},
    );
  }

  // =========================================================
  // MANNES
  // =========================================================

  static Future<List<dynamic>> getMannes({String? status}) async {
    final response = await _request(
      'GET',
      '/client/mannes',
      queryParameters: {'status': status},
    );

    return _extractList(response);
  }

  static Future<Map<String, dynamic>> getTodayManne() {
    return _request('GET', '/client/mannes/today');
  }

  static Future<Map<String, dynamic>> getManne(int manneId) {
    return _request('GET', '/client/mannes/$manneId');
  }

  // =========================================================
  // REPAS
  // =========================================================

  static Future<List<dynamic>> getMeals({
    int? manneId,
    String? category,
  }) async {
    final response = await _request(
      'GET',
      '/client/meals',
      queryParameters: {'manne_id': manneId, 'category': category},
    );

    return _extractList(response);
  }

  static Future<Map<String, dynamic>> getMeal(int mealId) {
    return _request('GET', '/client/meals/$mealId');
  }

  // =========================================================
  // ANCIENNE MANNE / SPIN
  // =========================================================

  static Future<Map<String, dynamic>> getSpinStatus() {
    return _request('GET', '/client/old-manne/spin/status');
  }

  static Future<Map<String, dynamic>> playSpin() {
    return _request('POST', '/client/old-manne/spin');
  }

  // =========================================================
  // POINTS DE LIAISON
  // =========================================================

  static Future<List<dynamic>> getLiaisonPoints({String? zone}) async {
    final response = await _request(
      'GET',
      '/client/liaison-points',
      queryParameters: {'zone': zone},
    );

    return _extractList(response);
  }

  static Future<Map<String, dynamic>> getLiaisonPoint(int pointId) {
    return _request('GET', '/client/liaison-points/$pointId');
  }

  // =========================================================
  // PANIER
  // =========================================================

  static Future<Map<String, dynamic>> getCart() {
    return _request('GET', '/client/cart');
  }

  static Future<Map<String, dynamic>> addCartItem({
    required int mealId,
    required int quantity,
  }) {
    return _request(
      'POST',
      '/client/cart/items',
      body: {'meal_id': mealId, 'quantity': quantity},
    );
  }

  static Future<Map<String, dynamic>> updateCartItem({
    required int itemId,
    required int quantity,
  }) {
    return _request(
      'PATCH',
      '/client/cart/items/$itemId',
      body: {'quantity': quantity},
    );
  }

  static Future<Map<String, dynamic>> removeCartItem(int itemId) {
    return _request('DELETE', '/client/cart/items/$itemId');
  }

  static Future<Map<String, dynamic>> clearCart() {
    return _request('DELETE', '/client/cart');
  }

  // =========================================================
  // COMMANDES
  // =========================================================

  static Future<List<dynamic>> getOrders({String? status}) async {
    final response = await _request(
      'GET',
      '/client/orders',
      queryParameters: {'status': status},
    );

    return _extractList(response);
  }

  static Future<Map<String, dynamic>> createOrder({
    required int addressId,
    String? notes,
  }) {
    return _request(
      'POST',
      '/client/orders',
      body: _removeNullValues({'address_id': addressId, 'notes': notes}),
    );
  }

  static Future<Map<String, dynamic>> getOrder(int orderId) {
    return _request('GET', '/client/orders/$orderId');
  }

  static Future<Map<String, dynamic>> cancelOrder(int orderId) {
    return _request('POST', '/client/orders/$orderId/cancel');
  }

  // =========================================================
  // PAIEMENTS
  // =========================================================

  static Future<Map<String, dynamic>> payOrder({
    required int orderId,
    required String paymentMethod,
    String? walletType,
    String? provider,
    String? phone,
  }) {
    return _request(
      'POST',
      '/client/payments',
      body: _removeNullValues({
        'order_id': orderId,
        'payment_method': paymentMethod,
        'wallet_type': walletType,
        'provider': provider,
        'phone': phone == null ? null : _normalizePhone(phone),
      }),
    );
  }

  static Future<Map<String, dynamic>> getPayment(int paymentId) {
    return _request('GET', '/client/payments/$paymentId');
  }

  // =========================================================
  // ADRESSES
  // =========================================================

  static Future<List<dynamic>> getAddresses() async {
    final response = await _request('GET', '/client/addresses');

    return _extractList(response);
  }

  static Future<Map<String, dynamic>> addAddress({
    required String label,
    required String address,
    String? city,
    String? district,
    double? latitude,
    double? longitude,
    String? details,
    String? precision,
    String? floorDoor,
    int? liaisonPointId,
    bool isDefault = false,
  }) {
    return _request(
      'POST',
      '/client/addresses',
      body: _removeNullValues({
        'label': label,
        'address': address,
        'city': city,
        'district': district,
        'latitude': latitude,
        'longitude': longitude,
        'details': details,
        'precision': precision,
        'floor_door': floorDoor,
        'liaison_point_id': liaisonPointId,
        'is_default': isDefault,
      }),
    );
  }

  static Future<Map<String, dynamic>> getAddress(int addressId) {
    return _request('GET', '/client/addresses/$addressId');
  }

  static Future<Map<String, dynamic>> updateAddress({
    required int addressId,
    required Map<String, dynamic> data,
  }) {
    return _request(
      'PUT',
      '/client/addresses/$addressId',
      body: _removeNullValues(data),
    );
  }

  static Future<Map<String, dynamic>> deleteAddress(int addressId) {
    return _request('DELETE', '/client/addresses/$addressId');
  }

  // =========================================================
  // LIVRAISON ET SUIVI
  // =========================================================

  static Future<Map<String, dynamic>> getTracking(int orderId) {
    return _request('GET', '/client/orders/$orderId/tracking');
  }

  static Future<Map<String, dynamic>> confirmDelivery(int orderId) {
    return _request('POST', '/client/orders/$orderId/confirm-delivery');
  }

  static Future<Map<String, dynamic>> submitReview({
    required int orderId,
    required int mood,
    List<String> comments = const [],
  }) {
    return _request(
      'POST',
      '/client/orders/$orderId/review',
      body: {'mood': mood, 'comments': comments},
    );
  }

  // =========================================================
  // PORTEFEUILLE
  // =========================================================

  static Future<Map<String, dynamic>> getWallet({
    String walletType = 'personal',
  }) {
    return _request(
      'GET',
      '/client/wallet',
      queryParameters: {'wallet_type': walletType},
    );
  }

  static Future<List<dynamic>> getTransactions({
    String? walletType,
    int? page,
  }) async {
    final response = await _request(
      'GET',
      '/client/wallet/transactions',
      queryParameters: {'wallet_type': walletType, 'page': page},
    );

    return _extractList(response);
  }

  static Future<Map<String, dynamic>> rechargeWallet({
    required double amount,
    required String walletType,
    required String provider,
    required String phone,
  }) {
    return _request(
      'POST',
      '/client/wallet/recharge',
      body: {
        'amount': amount,
        'wallet_type': walletType,
        'provider': provider,
        'phone': _normalizePhone(phone),
      },
    );
  }

  // =========================================================
  // NOTIFICATIONS
  // =========================================================

  static Future<List<dynamic>> getNotifications() async {
    final response = await _request('GET', '/client/notifications');

    return _extractList(response);
  }

  static Future<Map<String, dynamic>> markNotificationAsRead(
    int notificationId,
  ) {
    return _request('PATCH', '/client/notifications/$notificationId/read');
  }

  static Future<Map<String, dynamic>> markAllNotificationsAsRead() {
    return _request('PATCH', '/client/notifications/read-all');
  }

  // =========================================================
  // PROFIL
  // =========================================================

  static Future<Map<String, dynamic>> getProfile() {
    return _request('GET', '/client/profile');
  }

  static Future<Map<String, dynamic>> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
  }) {
    return _request(
      'PUT',
      '/client/profile',
      body: _removeNullValues({
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'phone': phone == null ? null : _normalizePhone(phone),
      }),
    );
  }

  static Future<Map<String, dynamic>> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) {
    return _request(
      'PUT',
      '/client/profile/password',
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPasswordConfirmation,
      },
    );
  }

  // =========================================================
  // ASSISTANCE
  // =========================================================

  static Future<Map<String, dynamic>> sendSupportRequest({
    required String category,
    required String subject,
    required String message,
    int? orderId,
  }) {
    return _request(
      'POST',
      '/client/support',
      body: _removeNullValues({
        'category': category,
        'subject': subject,
        'message': message,
        'order_id': orderId,
      }),
    );
  }
}
