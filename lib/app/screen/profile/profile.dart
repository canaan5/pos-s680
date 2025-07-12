import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/env.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/provider/user.dart';

import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/app-nav-bar.dart';
import 'package:kashpay_pos/app/widget/app-update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:recase/recase.dart';
import 'package:change_case/change_case.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../prefs.dart';

// Constants for better maintainability
class ProfileConstants {
  static const double avatarSize = 15.0;
  static const double iconSize = 7.0;
  static const double borderRadius = 15.0;
  static const int imageQuality = 85;
  static const int imageMinSize = 500;
  static const String supportEmail = 'support@cashbridgemfb.com';
}

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ProfileScreenState createState() => ProfileScreenState();
}

class ProfileScreenState extends ConsumerState<ProfileScreen> {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static final ImagePicker _picker = ImagePicker();

  /// Handles avatar change with improved error handling and optimization
  Future<void> _changeAvatar(String sourceStr) async {
    if (!mounted) return;

    context.pop();

    try {
      final ImageSource source = sourceStr == 'camera'
          ? ImageSource.camera
          : ImageSource.gallery;

      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 90,
      );

      if (image == null || !mounted) return;

      ref.read(loadingProvider.notifier).show(context, 'Updating Avatar, Please wait...');

      final String? token = await _storage.read(
        key: Prefs.accessToken,
        iOptions: AppUtil.getIOSOptions(),
        aOptions: AppUtil.getAndroidOptions(),
      );

      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final File compressedFile = await _compressImage(image);
      await _uploadAvatar(compressedFile, token);

    } catch (e) {
      if (mounted) {
        AppDialog.showToast(
          context,
          ToastificationType.error,
          'Failed to update avatar: ${e.toString()}'
        );
      }
    } finally {
      if (mounted) {
        ref.read(loadingProvider.notifier).hide(context);
      }
    }
  }

  /// Compresses image with optimized settings
  Future<File> _compressImage(XFile image) async {
    final tempDir = await getTemporaryDirectory();
    final targetPath = '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}_compressed.jpeg';

    final compressedFile = await FlutterImageCompress.compressAndGetFile(
      image.path,
      targetPath,
      minWidth: ProfileConstants.imageMinSize,
      minHeight: ProfileConstants.imageMinSize,
      quality: ProfileConstants.imageQuality,
      format: CompressFormat.jpeg,
    );

    if (compressedFile == null) {
      throw Exception('Failed to compress image');
    }

    return File(compressedFile.path);
  }

  /// Uploads avatar to server
  Future<void> _uploadAvatar(File file, String token) async {
    final dio = Dio();
    dio.options.headers['Authorization'] = token;

    final user = ref.read(userProvider);
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: '${user.firstName}-photo-upload.jpeg'
      ),
    });

    final response = await dio.post(
      '${ENV.baseUrl}/v1/profile/photo-upload',
      data: formData
    );

    if (mounted) {
      if (response.data['success'] == true) {
        AppDialog.showToast(
          context,
          ToastificationType.success,
          response.data['message']
        );
        // Uncomment when avatar update is implemented
        // ref.read(userProvider.notifier).onAvatar(response.data['data']['avatar']);
      } else {
        throw Exception(response.data['message'] ?? 'Upload failed');
      }
    }
  }


  /// Checks for app updates with improved error handling
  Future<void> _checkAppUpdate() async {
    if (!mounted) return;

    try {
      ref.read(loadingProvider.notifier).show(context, 'Checking for update...');

      final packageInfo = await PackageInfo.fromPlatform();
      final payload = {
        'version': packageInfo.version,
        'device': ENV.device.snakeCase.toUpperCase()
      };

      final response = await getIt<IUserFacade>().appUpdate(payload: payload);

      if (!mounted) return;

      response.fold(
        (failure) {
          ref.read(loadingProvider.notifier).hide(context);
          failure.map(
            serverError: (e) => AppDialog.showToast(
              context,
              ToastificationType.error,
              e.message
            ),
            apiFailure: (e) => AppDialog.showToast(
              context,
              ToastificationType.error,
              e.message ?? 'Update check failed'
            ),
          );
        },
        (data) {
          ref.read(loadingProvider.notifier).hide(context);

          if (data['success'] == true) {
            AppDialog.showToast(
              context,
              ToastificationType.success,
              data['message']
            );

            AppDialog.openBottomSheet(
              context,
              "App Update",
              AppUpdate(data: data['data'], version: packageInfo.version),
              height: 40,
            );
          }
        },
      );
    } catch (e) {
      if (mounted) {
        ref.read(loadingProvider.notifier).hide(context);
        AppDialog.showToast(
          context,
          ToastificationType.error,
          'Failed to check for updates: ${e.toString()}'
        );
      }
    }
  }

  /// Sets status bar color based on theme
  void _setStatusBarColor(ThemeMode theme) {
    if (theme == ThemeMode.light) {
      AppUtil.setBarColor(
        colorType: 'white',
        colorCode: Colors.white,
        bottomColor: Colors.white
      );
    } else {
      AppUtil.setBarColor(
        colorType: 'dark',
        colorCode: darkColor,
        bottomColor: darkColor
      );
    }
  }

  /// Builds the app navigation bar with logout functionality
  Widget _buildAppNavBar() {
    return AppNavBar(
      title: 'Profile',
      rightIcon: GestureDetector(
        onTap: () {
          ref.read(userProvider.notifier).logout();
          context.go('/login');
        },
        child: SvgPicture.asset(
          Asset.logout,
          width: ProfileConstants.iconSize.w,
          colorFilter: const ColorFilter.mode(errorColour, BlendMode.srcIn),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final theme = ref.watch(appProvider.notifier);

    // Set status bar color based on theme
    _setStatusBarColor(app.theme);

    final user = ref.watch(userProvider);
    final titleStyle = GoogleFonts.manrope(
      fontSize: 16.sp,
      fontWeight: FontWeight.w600
    );

    return Scaffold(
      backgroundColor: theme.isDark() ? darkColor : bgColour,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppNavBar(),
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 5.w),
                child: ListView(
                  children: [
                    Gap(2.h),
                    _ProfileAvatarSection(
                      user: user,
                      onAvatarChange: _changeAvatar,
                    ),

                    Gap(1.5.h),
                    _ProfileMenuSection(
                      titleStyle: titleStyle,
                      theme: theme,
                      app: app,
                      onAppUpdate: _checkAppUpdate,
                    ),
                    Gap(1.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable avatar section widget
class _ProfileAvatarSection extends ConsumerWidget {
  const _ProfileAvatarSection({
    required this.user,
    required this.onAvatarChange,
  });

  final dynamic user;
  final Function(String) onAvatarChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ImageProvider<Object> avatar = user.avatar.isNotEmpty
        ? NetworkImage(user.avatar)
        : const AssetImage(Asset.avatar);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ProfileConstants.borderRadius),
        color: primaryColour[2],
      ),
      padding: EdgeInsets.symmetric(vertical: 6.h),
      width: 100.w,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildAvatarStack(context, avatar),
          Gap(2.h),
          _buildUserInfo(),
          Gap(1.h),
          _buildTierBadge(),
        ],
      ),
    );
  }

  Widget _buildAvatarStack(BuildContext context, ImageProvider avatar) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _buildAvatarImage(context, avatar),
        _buildEditButton(context),
      ],
    );
  }

  Widget _buildAvatarImage(BuildContext context, ImageProvider avatar) {
    return Align(
      alignment: Alignment.center,
      child: GestureDetector(
        onTap: () => _showAvatarPreview(context),
        child: Container(
          width: ProfileConstants.avatarSize.w,
          height: ProfileConstants.avatarSize.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34.w),
            border: Border.all(color: darkColor, width: 1),
          ),
          child: CircleAvatar(
            backgroundColor: secondaryColour,
            backgroundImage: avatar,
          ),
        ),
      ),
    );
  }

  Widget _buildEditButton(BuildContext context) {
    return Positioned(
      bottom: -10,
      left: 0,
      right: 0,
      child: Align(
        child: GestureDetector(
          onTap: () => _showAvatarOptions(context),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10.w),
            ),
            padding: const EdgeInsets.all(5),
            child: SvgPicture.asset(Asset.camera2),
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfo() {
    return Text(
      '${user.firstName} ${user.otherNames.toLowerCase()}'.toCapitalCase(),
      style: GoogleFonts.manrope(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: darkColor,
      ),
    );
  }

  Widget _buildTierBadge() {
    return GestureDetector(
      onTap: () => Clipboard.setData(ClipboardData(text: user.level)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        decoration: BoxDecoration(
          color: bgColour,
          borderRadius: BorderRadius.circular(ProfileConstants.borderRadius),
        ),
        child: Text(
          'TIER ${user.level}',
          style: GoogleFonts.manrope(
            fontSize: 14.sp,
            color: primaryColour,
            letterSpacing: 1,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _showAvatarPreview(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
      ),
      builder: (context) => user.avatar.isEmpty
          ? Image.asset(Asset.avatar)
          : Image.network(user.avatar),
    );
  }

  void _showAvatarOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
      ),
      builder: (context) => _AvatarOptionsModal(onAvatarChange: onAvatarChange),
    );
  }
}

/// Avatar options modal widget
class _AvatarOptionsModal extends StatelessWidget {
  const _AvatarOptionsModal({required this.onAvatarChange});

  final Function(String) onAvatarChange;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Gap(1.h),
        Text(
          'Make a choice',
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            color: darkColor,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        Gap(2.h),
        Expanded(
          child: GestureDetector(
            onTap: () => onAvatarChange('camera'),
            child: Container(
              padding: const EdgeInsets.all(16),
              color: secondaryColour[1],
              child: Row(
                children: [
                  SvgPicture.asset(
                    Asset.camera,
                    width: 20.w,
                    colorFilter: const ColorFilter.mode(secondaryColour, BlendMode.srcIn),
                  ),
                  Gap(2.w),
                  Expanded(
                    child: Text(
                      "Take a selfie",
                      style: GoogleFonts.manrope(
                        color: darkColor[3],
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () => onAvatarChange('gallery'),
            child: Container(
              padding: const EdgeInsets.all(16),
              color: primaryColour[1],
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      "Select from gallery",
                      textAlign: TextAlign.right,
                      style: GoogleFonts.manrope(
                        color: darkColor[3],
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Gap(2.w),
                  SvgPicture.asset(
                    Asset.gallery,
                    width: 20.w,
                    colorFilter: const ColorFilter.mode(primaryColour, BlendMode.srcIn),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Profile menu section widget
class _ProfileMenuSection extends ConsumerWidget {
  const _ProfileMenuSection({
    required this.titleStyle,
    required this.theme,
    required this.app,
    required this.onAppUpdate,
  });

  final TextStyle titleStyle;
  final dynamic theme;
  final dynamic app;
  final VoidCallback onAppUpdate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: theme.isDark() ? darkColor[9] : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Gap(1.h),
          _buildMenuItem(
            title: "Print Manager",
            icon: Asset.printer,
            iconColor: primaryColour[5] ?? primaryColour,
            onTap: () => context.push('/print-manager'),
          ),
          _buildDivider(),
          _buildMenuItem(
            title: "Personal Details",
            icon: Asset.profile,
            iconColor: primaryColour[5] ?? primaryColour,
            onTap: () => context.push('/profile/personal_details'),
          ),
          _buildDivider(),
          _buildMenuItem(
            title: "KYC Upgrade",
            icon: Asset.edit,
            iconColor: yellowColour[4] ?? yellowColour,
            onTap: () => context.push('/kyc'),
          ),
          _buildDivider(),
          _buildMenuItem(
            title: "Transaction pin",
            icon: Asset.lock,
            iconColor: errorColour,
            onTap: () => context.push('/pin'),
          ),
          _buildDivider(),
          _buildMenuItem(
            title: "Admin Pin",
            icon: Asset.lock,
            iconColor: errorColour,
            onTap: () => context.push('/admin-pin'),
          ),
          _buildDivider(),
          _buildThemeSelector(ref),
          _buildDivider(),
          _buildMenuItem(
            title: "Send us a mail",
            icon: Asset.sms,
            iconColor: tertiaryColour,
            onTap: () => launchUrlString('mailto:${ProfileConstants.supportEmail}'),
          ),
          _buildDivider(),
          _buildMenuItem(
            title: "App Update",
            icon: Asset.search,
            iconColor: tertiaryColour,
            onTap: onAppUpdate,
          ),
          Gap(2.h),
          _buildVersionInfo(),
          Gap(1.h),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required String title,
    required String icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      title: Text(title, style: titleStyle),
      trailing: SvgPicture.asset(
        Asset.right,
        width: 18,
        colorFilter: ColorFilter.mode(darkColor[4] ?? darkColor, BlendMode.srcIn),
      ),
      leading: SvgPicture.asset(
        icon,
        width: ProfileConstants.iconSize.w,
        colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
      ),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return Divider(color: theme.isDark() ? darkColor[8] : darkColor[1]);
  }

  Widget _buildVersionInfo() {
    return Center(
      child: Text(
        "Version: ${Prefs.getString(Prefs.version)}",
        textAlign: TextAlign.center,
        style: GoogleFonts.manrope(
          color: theme.isDark() ? Colors.white : darkColor,
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildThemeSelector(WidgetRef ref) {
    return ListTile(
      title: Text("Theme", style: titleStyle),
      leading: SvgPicture.asset(
        Asset.colorFilter,
        width: ProfileConstants.iconSize.w,
        colorFilter: ColorFilter.mode(
          theme.isDark() ? bgColour : darkColor,
          BlendMode.srcIn
        ),
      ),
      trailing: SizedBox(
        width: 30.w,
        child: Container(
          color: bgColour,
          padding: const EdgeInsets.all(2),
          child: Row(
            children: [
              Expanded(
                child: _buildThemeButton(
                  ref: ref,
                  label: 'LIGHT',
                  isSelected: app.theme == ThemeMode.light,
                  onTap: () {
                    if (app.theme != ThemeMode.light) {
                      ref.read(appProvider.notifier).setTheme('LIGHT');
                    }
                  },
                ),
              ),
              Expanded(
                child: _buildThemeButton(
                  ref: ref,
                  label: 'DARK',
                  isSelected: app.theme == ThemeMode.dark,
                  onTap: () {
                    if (app.theme != ThemeMode.dark) {
                      ref.read(appProvider.notifier).setTheme('DARK');
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeButton({
    required WidgetRef ref,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          color: isSelected ? tertiaryColour : bgColour,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            color: isSelected ? Colors.white : darkColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
