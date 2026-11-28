import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/repositories/auth_repository.dart';

class ChangePasswordController extends GetxController {
  final AuthRepository authRepository;

  ChangePasswordController({required this.authRepository});

  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final isCurrentPasswordVisible = false.obs;
  final isNewPasswordVisible = false.obs;
  final isConfirmPasswordVisible = false.obs;

  final isLoading = false.obs;

  @override
  void onClose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  Future<void> changePassword() async {
    final currentPassword = currentPasswordController.text;
    final newPassword = newPasswordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (currentPassword.isEmpty) {
      Get.snackbar('Error', 'Please enter your current password',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    if (newPassword.isEmpty || newPassword.length < 6) {
      Get.snackbar('Error', 'New password must be at least 6 characters',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    if (newPassword != confirmPassword) {
      Get.snackbar('Error', 'New passwords do not match',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      final response = await authRepository.changePassword(
        currentPassword: currentPassword,
        password: newPassword,
        passwordConfirmation: confirmPassword,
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
        currentPasswordController.clear();
        newPasswordController.clear();
        confirmPasswordController.clear();

        Get.back();
        Get.snackbar(
          'Success',
          responseData['message'] ?? 'Password changed successfully!',
          backgroundColor: const Color(0xFFE53935),
          colorText: Colors.white,
        );
      } else {
        final errorMsg = responseData['message'] ??
            responseData['error'] ??
            'Failed to change password (Status: ${response.statusCode})';
        Get.snackbar('Error', errorMsg,
            backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Failed to connect to server: $e',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }
}
