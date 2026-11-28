import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../controllers/sign_in_controller.dart';

class SignInScreen extends GetView<SignInController> {
  const SignInScreen({super.key});

  // Premium Reds
  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _darkRed = Color(0xFFB71C1C);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Premium Background Layer
          _buildBackground(),

          // 2. Interactive Overlay Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  // Logo
                  Center(
                    child: SvgPicture.asset(
                      'assets/images/svg/splash/splash_logo.svg',
                      height: 70,
                      width: 70,
                      colorFilter: const ColorFilter.mode(_primaryRed, BlendMode.srcIn),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Mode Switcher (Sign In vs Register)
                  _buildTabSwitcher(),

                  const SizedBox(height: 20),

                  // Heading
                  Obx(() => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.isRegisterMode.value ? 'Create Account' : 'Welcome Back',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        controller.isRegisterMode.value
                            ? 'Register with phone number to save lives.'
                            : 'Sign in to continue your life-saving journey.',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          color: Colors.grey[600],
                          height: 1.4,
                        ),
                      ),
                    ],
                  )),

                  const SizedBox(height: 24),

                  // 3. Glassmorphism Auth Card
                  Obx(() => controller.isRegisterMode.value
                      ? _buildRegisterCard(context)
                      : _buildLoginCard(context)),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),

          // Loading Overlay
          Obx(() => controller.isLoading.value
              ? _buildLoadingOverlay()
              : const SizedBox.shrink()),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return SizedBox(
      height: double.infinity,
      width: double.infinity,
      child: Stack(
        children: [
          // Gradient Base
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFFFFF5F5), Colors.white],
              ),
            ),
          ),
          // Decorative Blobs
          Positioned(
            top: -100,
            right: -80,
            child: _buildBlob(300, 300, _primaryRed.withValues(alpha: 0.08)),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: _buildBlob(250, 250, _darkRed.withValues(alpha: 0.06)),
          ),
        ],
      ),
    );
  }

  Widget _buildBlob(double width, double height, Color color) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }

  // --- Top Switcher: Sign In / Register ---
  Widget _buildTabSwitcher() {
    return Obx(() {
      final isReg = controller.isRegisterMode.value;
      return Container(
        height: 50,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  controller.isRegisterMode.value = false;
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: !isReg ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: !isReg
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : [],
                  ),
                  child: Center(
                    child: Text(
                      'Sign In',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: !isReg ? FontWeight.bold : FontWeight.w500,
                        color: !isReg ? _primaryRed : Colors.grey.shade600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  controller.isRegisterMode.value = true;
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isReg ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isReg
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : [],
                  ),
                  child: Center(
                    child: Text(
                      'Register',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: isReg ? FontWeight.bold : FontWeight.w500,
                        color: isReg ? _primaryRed : Colors.grey.shade600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  // ==========================================
  // LOGIN CARD
  // ==========================================
  Widget _buildLoginCard(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mobile Input
              _buildInputLabel('Mobile Number'),
              _buildTextField(
                controller: controller.loginMobileController,
                hint: '01XXXXXXXXX',
                icon: Icons.phone_android_rounded,
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 18),

              // Password Input
              _buildInputLabel('Password'),
              Obx(() => _buildTextField(
                controller: controller.loginPasswordController,
                hint: 'Enter your password',
                icon: Icons.lock_outline_rounded,
                isPassword: !controller.isLoginPasswordVisible.value,
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.isLoginPasswordVisible.value
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: Colors.grey.shade600,
                    size: 20,
                  ),
                  onPressed: () {
                    controller.isLoginPasswordVisible.toggle();
                  },
                ),
              )),

              const SizedBox(height: 10),

              // Forgot Password Link
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _showForgotPasswordSheet(context),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Forgot Password?',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _primaryRed,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Log In Button
              _buildActionButton(
                title: 'Log In',
                onTap: controller.login,
              ),

              const SizedBox(height: 20),

              // Bottom register prompt
              Center(
                child: GestureDetector(
                  onTap: () {
                    controller.isRegisterMode.value = true;
                  },
                  child: RichText(
                    text: TextSpan(
                      text: "Don't have an account? ",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                      children: const [
                        TextSpan(
                          text: 'Register',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: _primaryRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // REGISTRATION CARD (3 Steps)
  // ==========================================
  Widget _buildRegisterCard(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step Indicators
              _buildStepIndicator(),

              const SizedBox(height: 24),

              // Step 1: Input Phone -> Send Code
              if (controller.registerStep.value == 1) ...[
                _buildInputLabel('Mobile Number'),
                _buildTextField(
                  controller: controller.regMobileController,
                  hint: '01XXXXXXXXX',
                  icon: Icons.phone_android_rounded,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 8),
                Text(
                  'We will send a 4-6 digit OTP code to verify this phone number.',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 24),
                _buildActionButton(
                  title: 'Send Verification Code',
                  onTap: controller.sendRegisterCode,
                ),
              ],

              // Step 2: Input OTP -> Verify Code
              if (controller.registerStep.value == 2) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInputLabel('Verification Code'),
                    TextButton(
                      onPressed: () {
                        controller.registerStep.value = 1;
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Change Number',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: _primaryRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                _buildTextField(
                  controller: controller.regOtpController,
                  hint: 'Enter Code',
                  icon: Icons.verified_user_outlined,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Sent to ${controller.formatPhone(controller.regMobileController.text)}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                    TextButton(
                      onPressed: controller.sendRegisterCode,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Resend Code',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: _primaryRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildActionButton(
                  title: 'Verify Code',
                  onTap: controller.verifyRegisterCode,
                ),
              ],

              // Step 3: Set Password & Confirm -> Register
              if (controller.registerStep.value == 3) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, color: Colors.green, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Number Verified: ${controller.formatPhone(controller.regMobileController.text)}',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _buildInputLabel('New Password'),
                Obx(() => _buildTextField(
                  controller: controller.regPasswordController,
                  hint: 'At least 6 characters',
                  icon: Icons.lock_outline_rounded,
                  isPassword: !controller.isRegPasswordVisible.value,
                  suffixIcon: IconButton(
                    icon: Icon(
                      controller.isRegPasswordVisible.value
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Colors.grey.shade600,
                      size: 20,
                    ),
                    onPressed: () {
                      controller.isRegPasswordVisible.toggle();
                    },
                  ),
                )),
                const SizedBox(height: 16),
                _buildInputLabel('Confirm Password'),
                Obx(() => _buildTextField(
                  controller: controller.regConfirmPasswordController,
                  hint: 'Re-enter your password',
                  icon: Icons.lock_outline_rounded,
                  isPassword: !controller.isRegConfirmPasswordVisible.value,
                  suffixIcon: IconButton(
                    icon: Icon(
                      controller.isRegConfirmPasswordVisible.value
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Colors.grey.shade600,
                      size: 20,
                    ),
                    onPressed: () {
                      controller.isRegConfirmPasswordVisible.toggle();
                    },
                  ),
                )),
                const SizedBox(height: 24),
                _buildActionButton(
                  title: 'Complete Registration',
                  onTap: controller.completeRegistration,
                ),
              ],

              const SizedBox(height: 20),

              // Bottom login prompt
              Center(
                child: GestureDetector(
                  onTap: () {
                    controller.isRegisterMode.value = false;
                  },
                  child: RichText(
                    text: TextSpan(
                      text: 'Already have an account? ',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                      children: const [
                        TextSpan(
                          text: 'Sign In',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: _primaryRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      children: [
        _buildStepBadge(1, 'Phone'),
        Expanded(child: _buildStepLine(1)),
        _buildStepBadge(2, 'Verify'),
        Expanded(child: _buildStepLine(2)),
        _buildStepBadge(3, 'Password'),
      ],
    );
  }

  Widget _buildStepBadge(int step, String label) {
    final currentStep = controller.registerStep.value;
    final isDone = currentStep > step;
    final isActive = currentStep == step;

    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDone
                ? Colors.green
                : isActive
                    ? _primaryRed
                    : Colors.grey.shade300,
          ),
          child: Center(
            child: isDone
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : Text(
                    '$step',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11,
            fontWeight: isActive || isDone ? FontWeight.w600 : FontWeight.w400,
            color: isActive ? _primaryRed : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(int step) {
    final currentStep = controller.registerStep.value;
    final isPassed = currentStep > step;
    return Container(
      height: 2,
      margin: const EdgeInsets.only(bottom: 16, left: 4, right: 4),
      color: isPassed ? Colors.green : Colors.grey.shade300,
    );
  }

  // ==========================================
  // FORGOT PASSWORD BOTTOM SHEET
  // ==========================================
  void _showForgotPasswordSheet(BuildContext context) {
    controller.forgotStep.value = 1;
    controller.forgotMobileController.text = controller.loginMobileController.text;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Obx(() {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    controller.forgotStep.value == 1 ? 'Reset Password' : 'Set New Password',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    controller.forgotStep.value == 1
                        ? 'Enter your registered mobile number to receive a reset code.'
                        : 'Enter the verification code and set your new password.',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (controller.forgotStep.value == 1) ...[
                    _buildInputLabel('Mobile Number'),
                    _buildTextField(
                      controller: controller.forgotMobileController,
                      hint: '01XXXXXXXXX',
                      icon: Icons.phone_android_rounded,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 24),
                    _buildActionButton(
                      title: 'Send Reset Code',
                      onTap: controller.sendForgotPasswordCode,
                    ),
                  ] else ...[
                    _buildInputLabel('Reset Code'),
                    _buildTextField(
                      controller: controller.forgotOtpController,
                      hint: 'Enter 4-6 digit code',
                      icon: Icons.verified_user_outlined,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildInputLabel('New Password'),
                    Obx(() => _buildTextField(
                      controller: controller.forgotPasswordController,
                      hint: 'At least 6 characters',
                      icon: Icons.lock_outline_rounded,
                      isPassword: !controller.isForgotPassVisible.value,
                      suffixIcon: IconButton(
                        icon: Icon(
                          controller.isForgotPassVisible.value
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: Colors.grey.shade600,
                          size: 20,
                        ),
                        onPressed: () {
                          controller.isForgotPassVisible.toggle();
                        },
                      ),
                    )),
                    const SizedBox(height: 16),
                    _buildInputLabel('Confirm New Password'),
                    Obx(() => _buildTextField(
                      controller: controller.forgotConfirmPasswordController,
                      hint: 'Re-enter new password',
                      icon: Icons.lock_outline_rounded,
                      isPassword: !controller.isForgotConfirmPassVisible.value,
                      suffixIcon: IconButton(
                        icon: Icon(
                          controller.isForgotConfirmPassVisible.value
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: Colors.grey.shade600,
                          size: 20,
                        ),
                        onPressed: () {
                          controller.isForgotConfirmPassVisible.toggle();
                        },
                      ),
                    )),
                    const SizedBox(height: 24),
                    _buildActionButton(
                      title: 'Reset Password',
                      onTap: controller.resetPassword,
                    ),
                  ],
                ],
              );
            }),
          ),
        );
      },
    );
  }

  // --- Common Input Components ---
  Widget _buildInputLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF333333),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool isPassword = false,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: keyboardType,
        style: const TextStyle(fontFamily: 'Poppins', fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
          prefixIcon: Icon(icon, color: _primaryRed, size: 20),
          suffixIcon: suffixIcon,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _primaryRed, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  Widget _buildActionButton({required String title, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_primaryRed, _darkRed],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: _primaryRed.withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Poppins',
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black26,
      child: const Center(
        child: CircularProgressIndicator(color: _primaryRed),
      ),
    );
  }
}
