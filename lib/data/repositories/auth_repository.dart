import 'package:http/http.dart' as http;
import '../providers/auth_provider.dart';

class AuthRepository {
  final AuthProvider authProvider;

  AuthRepository(this.authProvider);

  Future<http.Response> sendCode(String phone) async {
    return await authProvider.sendCode(phone);
  }

  Future<http.Response> volunteerSendCode(String phone) async {
    return await authProvider.volunteerSendCode(phone);
  }

  Future<http.Response> verifyCode(String phone, String code, {String? fcmToken}) async {
    return await authProvider.verifyCode(phone, code, fcmToken: fcmToken);
  }

  Future<http.Response> register({
    required String phone,
    required String password,
    required String passwordConfirmation,
    String? fcmToken,
  }) async {
    return await authProvider.register(
      phone: phone,
      password: password,
      passwordConfirmation: passwordConfirmation,
      fcmToken: fcmToken,
    );
  }

  Future<http.Response> login({
    required String phone,
    required String password,
    String? fcmToken,
  }) async {
    return await authProvider.login(
      phone: phone,
      password: password,
      fcmToken: fcmToken,
    );
  }

  Future<http.Response> forgotPassword(String phone) async {
    return await authProvider.forgotPassword(phone);
  }

  Future<http.Response> resetPassword({
    required String phone,
    required String password,
    required String passwordConfirmation,
    required String code,
  }) async {
    return await authProvider.resetPassword(
      phone: phone,
      password: password,
      passwordConfirmation: passwordConfirmation,
      code: code,
    );
  }

  Future<http.Response> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    return await authProvider.changePassword(
      currentPassword: currentPassword,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
  }
}
