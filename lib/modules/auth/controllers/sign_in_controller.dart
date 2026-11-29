import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:blood_donation/app/routes/app_routes.dart';
import 'package:blood_donation/core/services/storage_service.dart';
import 'package:blood_donation/core/widgets/blocked_user_dialog.dart';
import 'package:blood_donation/data/providers/profile_provider.dart';
import 'package:blood_donation/data/repositories/auth_repository.dart';
import 'package:blood_donation/data/repositories/profile_repository.dart';

class SignInController extends GetxController {
  final AuthRepository authRepository;

  SignInController({required this.authRepository});

  // Mode: false = Login, true = Register
  final isRegisterMode = false.obs;

  // --- Login State & Controllers ---
  final loginMobileController = TextEditingController();
  final loginPasswordController = TextEditingController();
  final isLoginPasswordVisible = false.obs;

  // Backward compatibility alias
  TextEditingController get mobileController => loginMobileController;
  TextEditingController get otpController => regOtpController;

  // --- Registration 3-Step State & Controllers ---
  // Step 1: Input Phone -> send-code
  // Step 2: Input OTP -> verify-code
  // Step 3: Set Password & Confirm -> register
  final registerStep = 1.obs;
  final regMobileController = TextEditingController();
  final regOtpController = TextEditingController();
  final regPasswordController = TextEditingController();
  final regConfirmPasswordController = TextEditingController();
  final isRegPasswordVisible = false.obs;
  final isRegConfirmPasswordVisible = false.obs;
  final registrationToken = ''.obs;

  // --- Forgot Password State & Controllers ---
  final forgotStep = 1.obs; // 1 = Send Code, 2 = Reset Password
  final forgotMobileController = TextEditingController();
  final forgotOtpController = TextEditingController();
  final forgotPasswordController = TextEditingController();
  final forgotConfirmPasswordController = TextEditingController();
  final isForgotPassVisible = false.obs;
  final isForgotConfirmPassVisible = false.obs;

  // Global Loading
  final isLoading = false.obs;

  @override
  void onClose() {
    loginMobileController.dispose();
    loginPasswordController.dispose();

    regMobileController.dispose();
    regOtpController.dispose();
    regPasswordController.dispose();
    regConfirmPasswordController.dispose();

    forgotMobileController.dispose();
    forgotOtpController.dispose();
    forgotPasswordController.dispose();
    forgotConfirmPasswordController.dispose();
    super.onClose();
  }

  // --- Phone Number Helper ---
  String formatPhone(String rawPhone) {
    String formatted = rawPhone.trim().replaceAll(RegExp(r'[\s\-]'), '');
    if (formatted.startsWith('01') && formatted.length == 11) {
      return '+88$formatted';
    } else if (formatted.startsWith('8801') && formatted.length == 13) {
      return '+$formatted';
    }
    return formatted;
  }

  bool _isValidBangladeshiPhone(String phone) {
    return phone.startsWith('+8801') && phone.length == 14;
  }

  Future<String?> _getFcmToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      debugPrint("Obtained FCM Token: $token");
      return token;
    } catch (e) {
      debugPrint("Failed to get FCM token: $e");
      return null;
    }
  }

  // --- Common Auth Success Handler ---
  Future<void> _handleAuthSuccess(Map<String, dynamic> responseData, String formattedPhone, String? fcmToken) async {
    final storage = Get.find<StorageService>();
    final token = responseData['token'] ??
        responseData['data']?['token'] ??
        responseData['access_token'] ??
        '';

    if (token.isNotEmpty) {
      await storage.setUserToken(token);
    }
    final refreshToken = responseData['refresh_token'] ??
        responseData['data']?['refresh_token'] ??
        '';
    if (refreshToken.toString().isNotEmpty) {
      await storage.setRefreshToken(refreshToken.toString());
    }
    await storage.setUserPhone(formattedPhone);
    if (fcmToken != null && fcmToken.isNotEmpty) {
      await storage.setFcmToken(fcmToken);
    }

    final user = (responseData['user'] as Map<String, dynamic>?) ??
        (responseData['data'] is Map ? responseData['data'] as Map<String, dynamic> : null);

    // 1. Direct block check from payload
    final bool isDirectlyBlocked = user != null &&
        (user['is_blocked'] == true ||
            user['is_blocked'] == 1 ||
            user['is_blocked'] == 'true' ||
            user['is_blocked'] == '1' ||
            (user['status'] != null && user['status'].toString().toLowerCase() == 'blocked'));

    // 2. Fresh profile check via /user/me
    bool isProfileBlocked = false;
    try {
      final profileProvider = Get.isRegistered<ProfileProvider>()
          ? Get.find<ProfileProvider>()
          : Get.put(ProfileProvider());
      final profileRepository = Get.isRegistered<ProfileRepository>()
          ? Get.find<ProfileRepository>()
          : Get.put(ProfileRepository(provider: profileProvider));
      final profile = await profileRepository.getProfile();
      if (profile != null) {
        isProfileBlocked = profile.isBlocked;
        await storage.setIsDonor(profile.isDonor);
        await storage.setIsVolunteer(profile.isVolunteer);
        await storage.setHasRecharged(profile.hasCompletedInitialRecharge);
        if (profile.initialRechargeStatus != null) {
          await storage.setInitialRechargeStatus(profile.initialRechargeStatus!);
        }
      }
    } catch (profileErr) {
      debugPrint("Profile fetch during login error: $profileErr");
    }

    // 3. If user is blocked, reject login completely
    if (isDirectlyBlocked || isProfileBlocked) {
      await storage.clearAuth();
      BlockedUserDialog.show();
      return;
    }

    await storage.setIsLoggedIn(true);

    if (user != null) {
      final isDonor = user['is_donor'] == true ||
          user['is_donor'] == 1 ||
          user['is_donor'] == '1' ||
          user['is_donor'] == 'true';
      final isVolunteer = user['is_volunteer'] == true ||
          user['is_volunteer'] == 1 ||
          user['is_volunteer'] == '1' ||
          user['is_volunteer'] == 'true';
      final hasRecharged = user['has_completed_initial_recharge'] == true ||
          user['has_completed_initial_recharge'] == 1 ||
          user['has_completed_initial_recharge'] == '1' ||
          user['has_completed_initial_recharge'] == 'true';
      final initialRechargeStatus = user['initial_recharge_status']?.toString();

      await storage.setIsDonor(isDonor);
      await storage.setIsVolunteer(isVolunteer);
      await storage.setHasRecharged(hasRecharged);
      if (initialRechargeStatus != null) {
        await storage.setInitialRechargeStatus(initialRechargeStatus);
      }
      final volunteerPaymentStatus = user['volunteer_payment_status']?.toString();
      if (volunteerPaymentStatus != null && volunteerPaymentStatus.isNotEmpty) {
        await storage.setVolunteerPaymentStatus(volunteerPaymentStatus);
      }
    }

    Get.offAllNamed(AppRoutes.home);
    Get.snackbar('Success', 'Login successful!',
        backgroundColor: const Color(0xFFE53935), colorText: Colors.white);
  }

  // ==========================================
  // 1. LOGIN FLOW: POST /user/login
  // ==========================================
  Future<void> login() async {
    final rawPhone = loginMobileController.text.trim();
    final password = loginPasswordController.text;

    if (rawPhone.isEmpty) {
      Get.snackbar('Error', 'Please enter your mobile number',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    final formattedPhone = formatPhone(rawPhone);
    if (!_isValidBangladeshiPhone(formattedPhone)) {
      Get.snackbar('Error', 'Please enter a valid 11-digit mobile number starting with 01',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    if (password.isEmpty) {
      Get.snackbar('Error', 'Please enter your password',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      final fcmToken = await _getFcmToken();
      final response = await authRepository.login(
        phone: formattedPhone,
        password: password,
        fcmToken: fcmToken,
      );
      isLoading.value = false;

      final isSuccess = response.statusCode >= 200 && response.statusCode < 300;
      Map<String, dynamic> responseData = {};
      try {
        if (response.body.isNotEmpty) {
          responseData = jsonDecode(response.body);
        }
      } catch (_) {}

      if (isSuccess) {
        await _handleAuthSuccess(responseData, formattedPhone, fcmToken);
      } else {
        final errorMsg = responseData['message'] ??
            responseData['error'] ??
            'Login failed (Status: ${response.statusCode})';
        final lowerMsg = errorMsg.toString().toLowerCase();

        if (response.statusCode == 403 ||
            lowerMsg.contains('block') ||
            lowerMsg.contains('suspend') ||
            lowerMsg.contains('banned')) {
          BlockedUserDialog.show(customMessage: errorMsg);
          return;
        }

        Get.snackbar('Login Failed', errorMsg,
            backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Failed to connect to server: $e',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }

  // ==========================================================
  // 2. REGISTRATION FLOW (3 STEPS)
  // Step 1: POST /user/send-code
  // Step 2: POST /user/verify-code
  // Step 3: POST /user/register (phone, password, fcm_token)
  // ==========================================================
  Future<void> sendRegisterCode() async {
    final rawPhone = regMobileController.text.trim();
    if (rawPhone.isEmpty) {
      Get.snackbar('Error', 'Please enter your mobile number',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    final formattedPhone = formatPhone(rawPhone);
    if (!_isValidBangladeshiPhone(formattedPhone)) {
      Get.snackbar('Error', 'Please enter a valid 11-digit mobile number starting with 01',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      final response = await authRepository.sendCode(formattedPhone, type: 'register');
      isLoading.value = false;

      final isSuccess = response.statusCode >= 200 && response.statusCode < 300;
      Map<String, dynamic> responseData = {};
      try {
        if (response.body.isNotEmpty) {
          responseData = jsonDecode(response.body);
        }
      } catch (_) {}

      if (isSuccess) {
        final code = responseData['code'] ?? responseData['otp_code'];
        if (code != null) {
          regOtpController.text = code.toString();
        }

        registerStep.value = 2;
        final message = responseData['message'] ?? 'Verification code sent to $formattedPhone';
        Get.snackbar('Success', message,
            backgroundColor: const Color(0xFFE53935), colorText: Colors.white);
      } else {
        final errorMsg = responseData['message'] ?? 'Failed to send verification code';
        Get.snackbar('Error', errorMsg,
            backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Failed to connect to server: $e',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }

  Future<void> verifyRegisterCode() async {
    final formattedPhone = formatPhone(regMobileController.text.trim());
    final code = regOtpController.text.trim();

    if (code.isEmpty || code.length < 4) {
      Get.snackbar('Error', 'Please enter the 4-6 digit verification code',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      final response = await authRepository.verifyCode(formattedPhone, code, type: 'register');
      isLoading.value = false;

      final isSuccess = response.statusCode >= 200 && response.statusCode < 300;
      Map<String, dynamic> responseData = {};
      try {
        if (response.body.isNotEmpty) {
          responseData = jsonDecode(response.body);
        }
      } catch (_) {}

      if (isSuccess) {
        final regToken = responseData['registration_token']?.toString();
        if (regToken != null && regToken.isNotEmpty) {
          registrationToken.value = regToken;
        }

        registerStep.value = 3;
        Get.snackbar('Verified', 'Phone number verified! Now set your password.',
            backgroundColor: const Color(0xFFE53935), colorText: Colors.white);
      } else {
        final errorMsg = responseData['message'] ?? 'Invalid verification code';
        Get.snackbar('Verification Failed', errorMsg,
            backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Failed to connect to server: $e',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }

  Future<void> completeRegistration() async {
    final formattedPhone = formatPhone(regMobileController.text.trim());
    final password = regPasswordController.text;
    final confirmPassword = regConfirmPasswordController.text;

    if (password.isEmpty || password.length < 6) {
      Get.snackbar('Error', 'Password must be at least 6 characters',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    if (password != confirmPassword) {
      Get.snackbar('Error', 'Passwords do not match',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      final fcmToken = await _getFcmToken();
      final response = await authRepository.register(
        phone: formattedPhone,
        registrationToken: registrationToken.value,
        password: password,
        passwordConfirmation: confirmPassword,
        fcmToken: fcmToken,
      );
      isLoading.value = false;

      final isSuccess = response.statusCode >= 200 && response.statusCode < 300;
      Map<String, dynamic> responseData = {};
      try {
        if (response.body.isNotEmpty) {
          responseData = jsonDecode(response.body);
        }
      } catch (_) {}

      if (isSuccess) {
        final token = responseData['token'] ?? responseData['data']?['token'];
        if (token != null && token.toString().isNotEmpty) {
          await _handleAuthSuccess(responseData, formattedPhone, fcmToken);
        } else {
          // If token not directly returned, log in automatically
          loginMobileController.text = regMobileController.text;
          loginPasswordController.text = password;
          isRegisterMode.value = false;
          await login();
        }
      } else {
        final errorMsg = responseData['message'] ??
            responseData['error'] ??
            'Registration failed (Status: ${response.statusCode})';
        Get.snackbar('Registration Failed', errorMsg,
            backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Failed to connect to server: $e',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }

  // ==========================================================
  // 3. FORGOT / RESET PASSWORD FLOW
  // Step 1: POST /user/forgot-password (phone)
  // Step 2: POST /user/reset-password (phone, password, password_confirmation, code)
  // ==========================================================
  Future<void> sendForgotPasswordCode() async {
    final rawPhone = forgotMobileController.text.trim();
    if (rawPhone.isEmpty) {
      Get.snackbar('Error', 'Please enter your mobile number',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    final formattedPhone = formatPhone(rawPhone);
    if (!_isValidBangladeshiPhone(formattedPhone)) {
      Get.snackbar('Error', 'Please enter a valid 11-digit mobile number starting with 01',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      final response = await authRepository.forgotPassword(formattedPhone, type: 'register');
      isLoading.value = false;

      final isSuccess = response.statusCode >= 200 && response.statusCode < 300;
      Map<String, dynamic> responseData = {};
      try {
        if (response.body.isNotEmpty) {
          responseData = jsonDecode(response.body);
        }
      } catch (_) {}

      if (isSuccess) {
        final code = responseData['code'] ?? responseData['otp_code'];
        if (code != null) {
          forgotOtpController.text = code.toString();
        }

        forgotStep.value = 2;
        final message = responseData['message'] ?? 'Password reset code sent!';
        Get.snackbar('Code Sent', message,
            backgroundColor: const Color(0xFFE53935), colorText: Colors.white);
      } else {
        final errorMsg = responseData['message'] ?? 'Failed to send reset code';
        Get.snackbar('Error', errorMsg,
            backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Failed to connect to server: $e',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }

  Future<void> resetPassword() async {
    final formattedPhone = formatPhone(forgotMobileController.text.trim());
    final code = forgotOtpController.text.trim();
    final password = forgotPasswordController.text;
    final confirmPassword = forgotConfirmPasswordController.text;

    if (code.isEmpty || code.length < 4) {
      Get.snackbar('Error', 'Please enter the reset code',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    if (password.isEmpty || password.length < 6) {
      Get.snackbar('Error', 'New password must be at least 6 characters',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    if (password != confirmPassword) {
      Get.snackbar('Error', 'Passwords do not match',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      final response = await authRepository.resetPassword(
        phone: formattedPhone,
        password: password,
        passwordConfirmation: confirmPassword,
        code: code,
      );
      isLoading.value = false;

      final isSuccess = response.statusCode >= 200 && response.statusCode < 300;
      Map<String, dynamic> responseData = {};
      try {
        if (response.body.isNotEmpty) {
          responseData = jsonDecode(response.body);
        }
      } catch (_) {}

      if (isSuccess) {
        Get.back(); // Close dialog/bottomsheet
        loginMobileController.text = forgotMobileController.text;
        loginPasswordController.text = password;
        isRegisterMode.value = false;
        forgotStep.value = 1;

        Get.snackbar('Success', 'Password reset successful! You can now log in.',
            backgroundColor: const Color(0xFFE53935), colorText: Colors.white);
      } else {
        final errorMsg = responseData['message'] ?? 'Password reset failed';
        Get.snackbar('Reset Failed', errorMsg,
            backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Failed to connect to server: $e',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }
}
