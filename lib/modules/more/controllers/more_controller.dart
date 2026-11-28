import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:blood_donation/app/routes/app_routes.dart';
import 'package:blood_donation/core/services/storage_service.dart';
import 'package:blood_donation/core/widgets/blocked_user_dialog.dart';
import '../../../data/providers/profile_provider.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../home/controllers/home_controller.dart';
import '../../volunteer_registration/views/volunteer_status_view.dart';
import '../../../data/providers/donor_provider.dart';
import '../../../data/repositories/donor_repository.dart';

class MoreMenuItem {
  final IconData icon;
  final String title;
  final bool hasToggle;
  final String? route;

  const MoreMenuItem({
    required this.icon,
    required this.title,
    this.hasToggle = false,
    this.route,
  });
}

class MoreController extends GetxController {
  final RxString name = ''.obs;
  final RxString email = ''.obs;
  final RxString phone = ''.obs;
  final RxString avatarUrl = ''.obs;
  final RxString bloodGroup = ''.obs;
  final RxInt donationsCount = 0.obs;
  final RxInt livesSavedCount = 0.obs;
  final RxBool isAvailable = true.obs;
  final RxBool isDonor = false.obs;
  final RxBool isVolunteer = false.obs;
  final RxString volunteerPaymentStatus = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool isUploadingImage = false.obs;
  final Rx<File?> localSelectedImage = Rx<File?>(null);

  List<MoreMenuItem> get filteredMenuItems {
    final list = <MoreMenuItem>[
      const MoreMenuItem(icon: Icons.person_outline, title: 'Available For Donate', hasToggle: true),
    ];

    if (isDonor.value) {
      list.add(const MoreMenuItem(
        icon: Icons.dashboard_customize_outlined,
        title: 'Donor Dashboard',
        route: AppRoutes.donorDashboard,
      ));
    }

    if (isVolunteer.value) {
      list.add(const MoreMenuItem(
        icon: Icons.volunteer_activism_rounded,
        title: 'Volunteer Dashboard',
        route: AppRoutes.volunteerDashboard,
      ));
    }

    list.addAll([
      const MoreMenuItem(icon: Icons.rate_review_outlined, title: 'Complaints & Advice', route: AppRoutes.complaintAdvice),
      const MoreMenuItem(icon: Icons.lock_reset_rounded, title: 'Change Password', route: AppRoutes.changePassword),
      const MoreMenuItem(icon: Icons.headset_mic_outlined, title: 'Help & Support', route: AppRoutes.support),
      const MoreMenuItem(icon: Icons.lock_outline, title: 'Privacy Policy', route: AppRoutes.privacyPolicy),
      const MoreMenuItem(icon: Icons.info_outline, title: 'About Us', route: AppRoutes.aboutUs),
      const MoreMenuItem(icon: Icons.logout_outlined, title: 'Logout'),
    ]);

    return list;
  }

  List<MoreMenuItem> get menuItems => filteredMenuItems;

  @override
  void onInit() {
    super.onInit();
    fetchUserProfile();
  }

  Future<void> fetchUserProfile() async {
    isLoading.value = true;
    try {
      final profileRepository = Get.find<ProfileRepository>();
      final profile = await profileRepository.getProfile();
      if (profile != null) {
        if (profile.isBlocked) {
          final storage = Get.find<StorageService>();
          await storage.clearAuth();
          BlockedUserDialog.show();
          return;
        }

        name.value = profile.name;
        email.value = profile.email ?? '';
        phone.value = profile.phone ?? '';
        avatarUrl.value = profile.avatar ?? '';
        bloodGroup.value = profile.bloodGroup ?? '';
        donationsCount.value = profile.donationsCount;
        livesSavedCount.value = profile.donationsCount;
        isAvailable.value = profile.isAvailable;
        isDonor.value = profile.isDonor;
        isVolunteer.value = profile.isVolunteer;
        volunteerPaymentStatus.value = profile.volunteerPaymentStatus ?? '';

        // Sync with StorageService
        final storage = Get.find<StorageService>();
        await storage.setIsDonor(profile.isDonor);
        await storage.setIsVolunteer(profile.isVolunteer);
        await storage.setVolunteerPaymentStatus(profile.volunteerPaymentStatus ?? '');
        await storage.setHasRecharged(profile.hasCompletedInitialRecharge);
        if (profile.initialRechargeStatus != null) {
          await storage.setInitialRechargeStatus(profile.initialRechargeStatus!);
        }
        if (profile.phone != null) {
          await storage.setUserPhone(profile.phone!);
        }
      }
    } catch (e) {
      debugPrint("Error fetching user profile in MoreController: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void toggleAvailability(bool value) async {
    isAvailable.value = value;
    try {
      final donorProvider = Get.put(DonorProvider());
      final donorRepository = Get.put(DonorRepository(donorProvider));

      debugPrint("MoreController: Updating availability status on server to $value");
      final response = await donorRepository.updateAvailability(value);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        Get.snackbar('Success', 'Availability updated successfully!',
            backgroundColor: const Color(0xFFE8285A), colorText: Colors.white);
      } else {
        isAvailable.value = !value;
        Get.snackbar('Error', 'Failed to update availability status: ${response.body}',
            backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      isAvailable.value = !value;
      debugPrint("Error updating availability status on server: $e");
      Get.snackbar('Error', 'An error occurred: $e',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }

  /// Called when user taps "Become A Donor"
  void handleBecomeDonor() async {
    if (isDonor.value) {
      // Already a donor — do nothing (card is disabled)
      return;
    }

    final storage = Get.find<StorageService>();
    bool isApproved = storage.hasRecharged || storage.initialRechargeStatus == 'approved';

    if (!isApproved) {
      // Fetch latest profile to ensure accurate status
      try {
        final profileRepository = Get.find<ProfileRepository>();
        final profile = await profileRepository.getProfile();
        if (profile != null) {
          await storage.setHasRecharged(profile.hasCompletedInitialRecharge);
          if (profile.initialRechargeStatus != null) {
            await storage.setInitialRechargeStatus(profile.initialRechargeStatus!);
          }

          if (profile.initialRechargeStatus == 'approved' || profile.hasCompletedInitialRecharge) {
            isApproved = true;
          } else {
            Get.toNamed(AppRoutes.initialRecharge);
            Get.snackbar(
              'মেম্বারশিপ প্রয়োজন',
              'ডোনার হতে হলে আগে ৫০ টাকা রিচার্জ করে মেম্বার হতে হবে।',
              backgroundColor: const Color(0xFFE53935),
              colorText: Colors.white,
            );
            return;
          }
        } else {
          Get.toNamed(AppRoutes.initialRecharge);
          return;
        }
      } catch (e) {
        Get.toNamed(AppRoutes.initialRecharge);
        return;
      }
    }

    if (isVolunteer.value) {
      // Has volunteer data — show quick confirm screen
      await Get.toNamed(
        AppRoutes.quickRegister,
        arguments: {
          'targetRole': 'donor',
          'existingRole': 'volunteer',
        },
      );
    } else {
      // Fresh user — go to full form
      await Get.toNamed(AppRoutes.donor);
    }
    fetchUserProfile();
  }

  void handleBecomeVolunteer() async {
    if (isVolunteer.value) {
      return;
    }

    if (volunteerPaymentStatus.value == 'pending') {
      await Get.to(() => const VolunteerStatusView(status: 'pending'));
      fetchUserProfile();
      return;
    } else if (volunteerPaymentStatus.value == 'rejected') {
      await Get.to(() => const VolunteerStatusView(status: 'rejected'));
      fetchUserProfile();
      return;
    }

    if (isDonor.value) {
      await Get.toNamed(
        AppRoutes.quickRegister,
        arguments: {
          'targetRole': 'volunteer',
          'existingRole': 'donor',
        },
      );
    } else {
      await Get.toNamed(AppRoutes.volunteerRegistration);
    }
    fetchUserProfile();
  }

  void logout() async {
    Get.dialog(
      AlertDialog(
        title: const Text('Confirm Logout', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to logout?', style: TextStyle(fontFamily: 'Poppins')),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              final storage = Get.find<StorageService>();
              await storage.clearAuth();
              Get.offAllNamed(AppRoutes.login);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout', style: TextStyle(fontFamily: 'Poppins')),
          ),
        ],
      ),
    );
  }

  void deleteAccount() async {
    Get.back();
    isLoading.value = true;
    try {
      final profileRepo = Get.find<ProfileRepository>();
      final response = await profileRepo.deleteVolunteerAccount();
      debugPrint("Delete Volunteer Account API debug - Code: ${response.statusCode}");
      debugPrint("Delete Volunteer Account API debug - Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 204) {
        final storage = Get.find<StorageService>();
        await storage.clearAuth();
        Get.offAllNamed(AppRoutes.login);

        Get.snackbar(
          'Account Deleted',
          'Your volunteer account has been successfully removed.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFE53935),
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Error',
          'Failed to delete volunteer account: ${response.statusCode}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint("Error during delete volunteer account: $e");
      Get.snackbar(
        'Error',
        'An error occurred while deleting your account: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> changeProfileImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (image == null) return;

      localSelectedImage.value = File(image.path);
      isUploadingImage.value = true;

      final profileRepository = Get.isRegistered<ProfileRepository>()
          ? Get.find<ProfileRepository>()
          : Get.put(ProfileRepository(
              provider: Get.isRegistered<ProfileProvider>()
                  ? Get.find<ProfileProvider>()
                  : Get.put(ProfileProvider())));

      final response = await profileRepository.updateProfileImage(image.path);
      debugPrint("Upload Profile Image Response: ${response.statusCode} - ${response.body}");

      Map<String, dynamic> decoded = {};
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {}

      if (response.statusCode >= 200 && response.statusCode < 300) {
        String? newAvatarUrl;
        if (decoded['data'] is Map) {
          final d = decoded['data'] as Map<String, dynamic>;
          final raw = d['avatar'] ?? d['avatar_url'] ?? d['image'] ?? d['profile_image'] ?? d['photo'];
          newAvatarUrl = ProfileData.sanitizeAvatarUrl(raw);
        } else if (decoded['avatar'] != null || decoded['image'] != null) {
          final raw = decoded['avatar'] ?? decoded['image'] ?? decoded['avatar_url'] ?? decoded['profile_image'];
          newAvatarUrl = ProfileData.sanitizeAvatarUrl(raw);
        }

        if (newAvatarUrl != null && newAvatarUrl.isNotEmpty) {
          avatarUrl.value = newAvatarUrl;
        }

        await fetchUserProfile();

        if (Get.isRegistered<HomeController>()) {
          Get.find<HomeController>().fetchProfile();
        }

        Get.snackbar(
          'Success',
          decoded['message'] ?? 'Profile picture updated successfully!',
          backgroundColor: const Color(0xFF4CAF50),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
      } else {
        localSelectedImage.value = null;
        final errorMsg = decoded['message'] ?? decoded['error'] ?? 'Failed to update profile picture (${response.statusCode})';
        Get.snackbar(
          'Error',
          errorMsg.toString(),
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
      }
    } catch (e) {
      localSelectedImage.value = null;
      Get.snackbar(
        'Error',
        'An error occurred: $e',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } finally {
      isUploadingImage.value = false;
    }
  }
}
