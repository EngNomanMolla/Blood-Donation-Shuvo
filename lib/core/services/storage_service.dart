import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService extends GetxService {
  late final SharedPreferences _prefs;

  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  static const String _keyHasShownOnboarding = 'has_shown_onboarding';
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserToken = 'user_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyIsDonor = 'is_donor';
  static const String _keyIsVolunteer = 'is_volunteer';
  static const String _keyHasRecharged = 'has_recharged';
  static const String _keyUserPhone = 'user_phone';
  static const String _keyFcmToken = 'fcm_token';
  static const String _keyVolunteerPaymentStatus = 'volunteer_payment_status';

  static const String _keyInitialRechargeStatus = 'initial_recharge_status';
  static const String _keyIsBlocked = 'is_blocked';

  bool get hasShownOnboarding => _prefs.getBool(_keyHasShownOnboarding) ?? false;
  
  Future<bool> setHasShownOnboarding(bool value) async {
    return await _prefs.setBool(_keyHasShownOnboarding, value);
  }

  bool get isLoggedIn => _prefs.getBool(_keyIsLoggedIn) ?? false;

  Future<bool> setIsLoggedIn(bool value) async {
    return await _prefs.setBool(_keyIsLoggedIn, value);
  }

  String? get userToken => _prefs.getString(_keyUserToken);

  Future<bool> setUserToken(String token) async {
    return await _prefs.setString(_keyUserToken, token);
  }

  String? get refreshToken => _prefs.getString(_keyRefreshToken);

  Future<bool> setRefreshToken(String token) async {
    return await _prefs.setString(_keyRefreshToken, token);
  }

  String? get fcmToken => _prefs.getString(_keyFcmToken);

  Future<bool> setFcmToken(String token) async {
    return await _prefs.setString(_keyFcmToken, token);
  }

  String? get userPhone => _prefs.getString(_keyUserPhone);

  Future<bool> setUserPhone(String phone) async {
    return await _prefs.setString(_keyUserPhone, phone);
  }

  String? get volunteerPaymentStatus => _prefs.getString(_keyVolunteerPaymentStatus);

  Future<bool> setVolunteerPaymentStatus(String status) async {
    return await _prefs.setString(_keyVolunteerPaymentStatus, status);
  }

  String? get initialRechargeStatus => _prefs.getString(_keyInitialRechargeStatus);

  Future<bool> setInitialRechargeStatus(String status) async {
    return await _prefs.setString(_keyInitialRechargeStatus, status);
  }

  bool get isDonor => _prefs.getBool(_keyIsDonor) ?? false;

  Future<bool> setIsDonor(bool value) async {
    return await _prefs.setBool(_keyIsDonor, value);
  }

  bool get isVolunteer => _prefs.getBool(_keyIsVolunteer) ?? false;

  Future<bool> setIsVolunteer(bool value) async {
    return await _prefs.setBool(_keyIsVolunteer, value);
  }

  bool get hasRecharged => _prefs.getBool(_keyHasRecharged) ?? false;

  Future<bool> setHasRecharged(bool value) async {
    return await _prefs.setBool(_keyHasRecharged, value);
  }

  bool get isBlocked => _prefs.getBool(_keyIsBlocked) ?? false;

  Future<bool> setIsBlocked(bool value) async {
    return await _prefs.setBool(_keyIsBlocked, value);
  }

  Future<void> clearAuth() async {
    await _prefs.remove(_keyIsLoggedIn);
    await _prefs.remove(_keyUserToken);
    await _prefs.remove(_keyRefreshToken);
    await _prefs.remove(_keyIsDonor);
    await _prefs.remove(_keyIsVolunteer);
    await _prefs.remove(_keyHasRecharged);
    await _prefs.remove(_keyInitialRechargeStatus);
    await _prefs.remove(_keyUserPhone);
    await _prefs.remove(_keyVolunteerPaymentStatus);
    await _prefs.remove(_keyFcmToken);
    await _prefs.remove(_keyIsBlocked);
  }
}

