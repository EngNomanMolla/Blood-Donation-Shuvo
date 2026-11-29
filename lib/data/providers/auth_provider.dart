import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import '../../core/constants/api_constants.dart';
import '../../core/services/storage_service.dart';

class AuthProvider {
  final http.Client client;

  AuthProvider({http.Client? client}) : client = client ?? http.Client();

  Future<http.Response> sendCode(String phone, {String? type}) async {
    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.sendCode}');
    return await client.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'phone': phone,
        if (type != null && type.isNotEmpty) 'type': type,
      }),
    );
  }

  Future<http.Response> volunteerSendCode(String phone) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/user/volunteer/send-code');
    final storage = Get.find<StorageService>();
    final token = storage.userToken;
    return await client.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'phone': phone,
      }),
    );
  }

  Future<http.Response> verifyCode(String phone, String code, {String? fcmToken, String? type}) async {
    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.verifyCode}');
    return await client.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'phone': phone,
        'code': code,
        if (type != null && type.isNotEmpty) 'type': type,
        if (fcmToken != null) 'fcm_token': fcmToken,
      }),
    );
  }

  Future<http.Response> register({
    required String phone,
    String? registrationToken,
    required String password,
    required String passwordConfirmation,
    String? fcmToken,
  }) async {
    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.register}');
    return await client.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'phone': phone,
        if (registrationToken != null && registrationToken.isNotEmpty)
          'registration_token': registrationToken,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'fcm_token': fcmToken ?? 'dummy_fcm_token',
      }),
    );
  }

  Future<http.Response> login({
    required String phone,
    required String password,
    String? fcmToken,
  }) async {
    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.login}');
    return await client.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'phone': phone,
        'password': password,
        'fcm_token': fcmToken ?? 'dummy_fcm_token',
      }),
    );
  }

  Future<http.Response> forgotPassword(String phone, {String? type}) async {
    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.forgotPassword}');
    return await client.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'phone': phone,
        if (type != null && type.isNotEmpty) 'type': type,
      }),
    );
  }

  Future<http.Response> resetPassword({
    required String phone,
    required String password,
    required String passwordConfirmation,
    required String code,
  }) async {
    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.resetPassword}');
    return await client.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'phone': phone,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'code': code,
      }),
    );
  }

  Future<http.Response> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.changePassword}');
    final storage = Get.find<StorageService>();
    final token = storage.userToken;
    return await client.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': passwordConfirmation,
      }),
    );
  }
}
