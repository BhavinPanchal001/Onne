import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
// import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
// import 'package:intl/find_locale.dart';
import 'package:onneai_app/controllers/account_info_controller.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:location/location.dart' as lc;
import 'package:onneai_app/screens/privacy_policy_screen.dart';
import 'package:onneai_app/screens/terms_of_service.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/controllers/notification_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/screens/account_info_screen.dart';
import 'package:onneai_app/screens/account_privacy_screen.dart';
import 'package:onneai_app/screens/blocked_users_screen.dart';
import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/screens/change_password_screen.dart';
import 'package:onneai_app/screens/manage_users_screen.dart';
import 'package:onneai_app/screens/notification_screen.dart';
import 'package:onneai_app/screens/preference_screen.dart';
import 'package:onneai_app/screens/upgrade_to_premium_screen.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/common_circalavatar.dart';
import 'package:onneai_app/widgets/common_dialog.dart';
import 'package:badges/badges.dart' as badges;

// ignore: must_be_immutable
class SettingScreen extends StatefulWidget {
  // SettingScreen({super.key, a, o}) : super(a: a, o: o, r: 'SettingScreen');
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  SplashController splashController = Get.put(SplashController());
  ColorController colorController = Get.find<ColorController>();
  ProfileController profileController = Get.find<ProfileController>();
  LoginController loginController = Get.find<LoginController>();
  NotificationController notificationController = Get.find<NotificationController>();
  LifeCycleController lifeCycleController = Get.put(LifeCycleController());

  @override
  void initState() {
    super.initState();
    init();
    // startCurrentLocationFetcingAndUpdating();
  }

  init() async {
    // final service = FlutterBackgroundService();

    // if (await service.isRunning()) {
    if (Get.find<SplashController>().isLocationTrackingActive) {
      profileController.isBgServiceStarted = true;
      // profileController.update();
    } else {
      profileController.isBgServiceStarted = false;
      // profileController.update();
    }
  }

  deleteAccountConfirmationDialog() {
    return showDialog(
      context: context,
      builder: (context) {
        return CommonDialog(
          subTitleText: '''Are you sure you want to delete your account and all associated data?

This action cannot be undone.''',
          titleText: "Delete account",
          primaryButtonText: "Delete my account",
          secondaryButtonText: "Cancel",
          voidCallbackForPrimaryButton: () {
            Get.back();
            profileController.deleteAccount();
          },
          voidCallbackForSecondayButton: () {
            Get.back();
          },
          primaryButtonBgColor: Colors.red,
        );
      },
    );
  }

  logoutConfirmationDialog() {
    return showDialog(
      context: context,
      builder: (context) {
        return CommonDialog(
          subTitleText: "Are you sure want to logout?",
          titleText: "Logout",
          primaryButtonText: "Logout",
          secondaryButtonText: "Cancel",
          voidCallbackForPrimaryButton: () async {
            Get.back();
            global.showOnlyLoaderDialog(context);
            await Get.find<LoginController>().removeDeviceToken();
            global.hideLoader();
            Get.find<LoginController>().logout();
          },
          voidCallbackForSecondayButton: () {
            Get.back();
          },
          primaryButtonBgColor: Colors.red,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColorLight,
      body: IntrinsicHeight(
        child: Column(
          children: [
            SizedBox(
              height: 180,
              child: Stack(
                children: [
                  Container(
                    color: Theme.of(context).primaryColorLight,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: theme.secondaryBlueColor,
                      borderRadius: const BorderRadius.only(bottomRight: Radius.circular(80)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20, left: 25, right: 25, bottom: 50),
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () {
                                Get.back();
                              },
                              child: CircleAvatar(
                                backgroundColor: const Color(0xFF242548),
                                // backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                radius: 22,
                                child: Center(
                                  child: Image.asset(
                                    "assets/images/direction-left 01.png",
                                    height: 24,
                                  ),
                                ),
                              ),
                            ),
                            Text(
                              "SETTINGS",
                              style: Theme.of(context).appBarTheme.titleTextStyle!.copyWith(color: Colors.white),
                            ),
                            GestureDetector(
                              onTap: () {
                                Get.to(() => const NotificationScreen());
                              },
                              child: Container(
                                // color: Colors.red,
                                margin: const EdgeInsets.only(right: 5),
                                child: badges.Badge(
                                  showBadge: (notificationController.notificationCount != 0 &&
                                          notificationController.notificationCount != null)
                                      ? true
                                      : false,
                                  position: badges.BadgePosition.topEnd(top: -08, end: -4),
                                  badgeStyle: badges.BadgeStyle(
                                      padding: const EdgeInsets.all(05), badgeColor: Theme.of(context).primaryColor),
                                  badgeContent: GetBuilder<NotificationController>(builder: (c) {
                                    return Padding(
                                      padding: const EdgeInsets.all(1.0),
                                      child: Text(
                                        "${notificationController.notificationCount}",
                                        style:
                                            TextStyle(fontSize: 08, color: Colors.white, fontWeight: FontWeight.w600),
                                      ),
                                    );
                                  }),
                                  child: CircleAvatar(
                                    radius: 21,
                                    backgroundColor: theme.secondaryLightBlackColor,
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 0),
                                      child: Center(
                                        child: Image.asset(
                                          "assets/images/notification-white.png",
                                          height: 22,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
                child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Container(
                  color: theme.secondaryBlueColor,
                ),
                Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColorLight,
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(80)),
                    ),
                    child: GetBuilder<ChatController>(
                      builder: (C) {
                        return Container(
                            // color: Colors.red,
                            width: Get.width,
                            padding: EdgeInsets.only(
                                bottom: global.commonPadding,
                                left: global.commonPadding,
                                right: global.commonPadding,
                                top: 50),
                            child: SingleChildScrollView(
                              // physics: NeverScrollableScrollPhysics(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: EdgeInsets.only(bottom: 20),
                                    color: Theme.of(context).primaryColorLight,
                                    child: Column(
                                      children: [
                                        Center(
                                          child: Padding(
                                            padding: const EdgeInsets.only(top: 30),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                GetBuilder<SplashController>(builder: (c) {
                                                  return Container(
                                                    constraints: BoxConstraints(maxWidth: Get.width - 100),
                                                    child: Text(
                                                      "${global.user!.name}",
                                                      style: Theme.of(context).primaryTextTheme.displayLarge,
                                                    ),
                                                  );
                                                }),
                                                profileController.myUserProfileDetail.isPrivate ?? false
                                                    ? Padding(
                                                        padding: const EdgeInsets.only(left: 10),
                                                        child: Image.asset(
                                                          "assets/images/Frame.png",
                                                          height: 22,
                                                        ),
                                                      )
                                                    : const SizedBox()
                                              ],
                                            ),
                                          ),
                                        ),
                                        GetBuilder<SplashController>(builder: (c) {
                                          // Check if user has default/placeholder coordinates
                                          bool isDefaultLocation = global.user!.placeOfBirthPlaceLatLng == null ||
                                              (global.user!.placeOfBirthPlaceLatLng!["lat"] == 32.2431872 &&
                                                  global.user!.placeOfBirthPlaceLatLng!["lng"] == 77.1891761);
                                          String? locationText = isDefaultLocation ? null : global.user!.placeOfBirthPlaceName;

                                          return locationText != null && locationText.isNotEmpty
                                              ? Container(
                                                  constraints: BoxConstraints(maxWidth: Get.width - 50),
                                                  child: Center(
                                                    child: Padding(
                                                      padding: const EdgeInsets.only(top: 10),
                                                      child: Text(
                                                        locationText,
                                                        style: Theme.of(context).primaryTextTheme.titleSmall,
                                                        textAlign: TextAlign.center,
                                                      ),
                                                    ),
                                                  ),
                                                )
                                              : const SizedBox();
                                        }),
                                      ],
                                    ),
                                  ),

                                  Get.find<SplashController>().assetData.settings.contains("BASIC_PROFILE")
                                      ? GestureDetector(
                                          onTap: () async {
                                            global.showOnlyLoaderDialog(context);
                                            await Get.find<AccountInfoController>().bindExistingData(context);
                                            global.hideLoader();
                                            Get.to(() => const AccountInfoScreen());
                                          },
                                          child: Padding(
                                            padding: EdgeInsets.only(top: 25),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    CircleAvatar(
                                                      radius: 20,
                                                      backgroundColor: Color(0xFFFF87A2),
                                                      child: Image.asset(
                                                        "assets/images/agenda.png",
                                                        height: 22,
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding: EdgeInsets.only(left: 15),
                                                      child: Text(
                                                        "Account Information",
                                                        style: Theme.of(context).primaryTextTheme.titleMedium,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Container(
                                                  height: 40,
                                                  width: 40,
                                                  child: Center(
                                                    child: Image.asset(
                                                      colorController.isDarkMode!
                                                          ? "assets/images/directionRightWhite.png"
                                                          : "assets/images/direction-right 01.png",
                                                      height: 25,
                                                    ),
                                                  ),
                                                  decoration: BoxDecoration(
                                                      shape: BoxShape.circle, color: theme.getCommonGreyBGColor()),
                                                )
                                              ],
                                            ),
                                          ),
                                        )
                                      : const SizedBox(),
                                  Get.find<SplashController>().assetData.settings.contains("BASIC_ACCOUNT")
                                      ? GestureDetector(
                                          onTap: () {
                                            profileController.isPrivateAccount =
                                                profileController.myUserProfileDetail.isPrivate;
                                            profileController.update();
                                            Get.to(() => const AccountPrivacyScreen());
                                          },
                                          child: Container(
                                            color: Colors.transparent,
                                            margin: EdgeInsets.only(top: 25),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    CircleAvatar(
                                                      radius: 20,
                                                      backgroundColor: Color(0xFFFFC641),
                                                      child: Image.asset(
                                                        "assets/images/user-polygon.png",
                                                        height: 22,
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding: EdgeInsets.only(left: 15),
                                                      child: Text(
                                                        "Account Privacy",
                                                        style: Theme.of(context).primaryTextTheme.titleMedium,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Container(
                                                  height: 40,
                                                  width: 40,
                                                  // padding: EdgeInsets.only(top: 07, bottom: 07, left: 15, right: 15),
                                                  child: Center(
                                                    child: Image.asset(
                                                      colorController.isDarkMode!
                                                          ? "assets/images/directionRightWhite.png"
                                                          : "assets/images/direction-right 01.png",
                                                      height: 25,
                                                    ),
                                                  ),
                                                  decoration: BoxDecoration(
                                                      shape: BoxShape.circle, color: theme.getCommonGreyBGColor()),
                                                )
                                              ],
                                            ),
                                          ),
                                        )
                                      : const SizedBox(),
                                  GestureDetector(
                                    onTap: () {
                                      Get.to(() => const PreferenceScreen());
                                    },
                                    child: Padding(
                                      padding: EdgeInsets.only(top: 25),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 20,
                                                backgroundColor: Color(0xFFD94CC1),
                                                child: Image.asset(
                                                  "assets/images/pencil-paper.png",
                                                  height: 22,
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(left: 15),
                                                child: Text(
                                                  "Preferences",
                                                  style: Theme.of(context).primaryTextTheme.titleMedium,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Container(
                                            height: 40,
                                            width: 40,
                                            // padding: EdgeInsets.only(top: 07, bottom: 07, left: 15, right: 15),
                                            child: Center(
                                              child: Image.asset(
                                                colorController.isDarkMode!
                                                    ? "assets/images/directionRightWhite.png"
                                                    : "assets/images/direction-right 01.png",
                                                height: 25,
                                              ),
                                            ),
                                            decoration: BoxDecoration(
                                                shape: BoxShape.circle, color: theme.getCommonGreyBGColor()),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  Get.find<SplashController>().assetData.settings.contains("PREMIUM_UPGRADE")
                                      ? GestureDetector(
                                          onTap: () {
                                            // Always go to premium screen - it will handle both cases
                                            Get.to(() => const UpgradeToPremiumScreen());
                                          },
                                          child: Container(
                                            color: Colors.transparent,
                                            margin: EdgeInsets.only(top: 25),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    CircleAvatar(
                                                      radius: 20,
                                                      backgroundColor: Color(0xFF4CD964),
                                                      child: Image.asset(
                                                        "assets/images/Combo shape.png",
                                                        height: 22,
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding: EdgeInsets.only(left: 15),
                                                      child: Text(
                                                        "Upgrade to Premium",
                                                        style: Theme.of(context).primaryTextTheme.titleMedium,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Container(
                                                  height: 40,
                                                  width: 40,
                                                  // padding: EdgeInsets.only(top: 07, bottom: 07, left: 15, right: 15),
                                                  child: Center(
                                                    child: Image.asset(
                                                      colorController.isDarkMode!
                                                          ? "assets/images/directionRightWhite.png"
                                                          : "assets/images/direction-right 01.png",
                                                      height: 25,
                                                    ),
                                                  ),
                                                  decoration: BoxDecoration(
                                                      shape: BoxShape.circle, color: theme.getCommonGreyBGColor()),
                                                )
                                              ],
                                            ),
                                          ),
                                        )
                                      : const SizedBox(),
                                  Get.find<SplashController>().assetData.settings.contains("BLOCKED_CONTACTS")
                                      ? GestureDetector(
                                          onTap: () {
                                            Get.to(() => const BlockedUsersScreen());
                                          },
                                          child: Padding(
                                            padding: EdgeInsets.only(top: 25),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    CircleAvatar(
                                                      radius: 20,
                                                      backgroundColor: Color(0xFFFF3B30),
                                                      child: Image.asset(
                                                        "assets/images/user-circle-block.png",
                                                        height: 22,
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding: EdgeInsets.only(left: 15),
                                                      child: Text(
                                                        "Blocked Accounts",
                                                        style: Theme.of(context).primaryTextTheme.titleMedium,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Container(
                                                  height: 40,
                                                  width: 40,
                                                  // padding: EdgeInsets.only(top: 07, bottom: 07, left: 15, right: 15),
                                                  child: Center(
                                                    child: Image.asset(
                                                      colorController.isDarkMode!
                                                          ? "assets/images/directionRightWhite.png"
                                                          : "assets/images/direction-right 01.png",
                                                      height: 25,
                                                    ),
                                                  ),
                                                  decoration: BoxDecoration(
                                                      shape: BoxShape.circle, color: theme.getCommonGreyBGColor()),
                                                )
                                              ],
                                            ),
                                          ),
                                        )
                                      : const SizedBox(),
                                  Get.find<SplashController>().assetData.settings.contains("CHANGE_PASSWORD")
                                      ? GestureDetector(
                                          onTap: () {
                                            loginController.clearDataForChangePassword();
                                            Get.to(() => const ChangePasswordScreen());
                                          },
                                          child: Padding(
                                            padding: EdgeInsets.only(top: 25),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    CircleAvatar(
                                                      radius: 20,
                                                      backgroundColor: Color(0xFF00CFEB),
                                                      child: Image.asset(
                                                        "assets/images/security.png",
                                                        height: 22,
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding: EdgeInsets.only(left: 15),
                                                      child: Text(
                                                        "Change Password",
                                                        style: Theme.of(context).primaryTextTheme.titleMedium,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Container(
                                                  height: 40,
                                                  width: 40,
                                                  // padding: EdgeInsets.only(top: 07, bottom: 07, left: 15, right: 15),
                                                  child: Center(
                                                    child: Image.asset(
                                                      colorController.isDarkMode!
                                                          ? "assets/images/directionRightWhite.png"
                                                          : "assets/images/direction-right 01.png",
                                                      height: 25,
                                                    ),
                                                  ),
                                                  decoration: BoxDecoration(
                                                      shape: BoxShape.circle, color: theme.getCommonGreyBGColor()),
                                                )
                                              ],
                                            ),
                                          ),
                                        )
                                      : const SizedBox(),
                                  Get.find<SplashController>().assetData.settings.contains("PRIVACY")
                                      ? Column(
                                          children: [
                                            Padding(
                                              padding: EdgeInsets.only(top: 25),
                                              child: GestureDetector(
                                                onTap: () {
                                                  Get.to(() => PrivacyPolicyScreen());
                                                },
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        CircleAvatar(
                                                          radius: 20,
                                                          backgroundColor: Color(0xFF2CB9B0),
                                                          child: Image.asset(
                                                            "assets/images/lock.png",
                                                            height: 22,
                                                          ),
                                                        ),
                                                        Padding(
                                                          padding: EdgeInsets.only(left: 15),
                                                          child: Text(
                                                            "Privacy Policy",
                                                            style: Theme.of(context).primaryTextTheme.titleMedium,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Container(
                                                      height: 40,
                                                      width: 40,
                                                      // padding: EdgeInsets.only(top: 07, bottom: 07, left: 15, right: 15),
                                                      child: Center(
                                                        child: Image.asset(
                                                          colorController.isDarkMode!
                                                              ? "assets/images/directionRightWhite.png"
                                                              : "assets/images/direction-right 01.png",
                                                          height: 25,
                                                        ),
                                                      ),
                                                      decoration: BoxDecoration(
                                                          shape: BoxShape.circle, color: theme.getCommonGreyBGColor()),
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding: EdgeInsets.only(top: 25),
                                              child: GestureDetector(
                                                onTap: () {
                                                  Get.to(() => TermsOfServiceScreen());
                                                },
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        CircleAvatar(
                                                          radius: 20,
                                                          backgroundColor: Color(0xFF2CB9B0),
                                                          child: Image.asset(
                                                            "assets/images/lock.png",
                                                            height: 22,
                                                          ),
                                                        ),
                                                        Padding(
                                                          padding: EdgeInsets.only(left: 15),
                                                          child: Text(
                                                            "Terms of Service",
                                                            style: Theme.of(context).primaryTextTheme.titleMedium,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Container(
                                                      height: 40,
                                                      width: 40,
                                                      // padding: EdgeInsets.only(top: 07, bottom: 07, left: 15, right: 15),
                                                      child: Center(
                                                        child: Image.asset(
                                                          colorController.isDarkMode!
                                                              ? "assets/images/directionRightWhite.png"
                                                              : "assets/images/direction-right 01.png",
                                                          height: 25,
                                                        ),
                                                      ),
                                                      decoration: BoxDecoration(
                                                          shape: BoxShape.circle, color: theme.getCommonGreyBGColor()),
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        )
                                      : const SizedBox(),

                                  if (global.user!.role == "Admin")
                                    GestureDetector(
                                      onTap: () {
                                        Get.to(() => const ManageUsersScreen());
                                      },
                                      child: Container(
                                        color: Colors.transparent,
                                        padding: const EdgeInsets.only(top: 25),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                CircleAvatar(
                                                  radius: 20,
                                                  backgroundColor: Color(0xFF442CB9),
                                                  child: Image.asset(
                                                    "assets/images/users 02.png",
                                                    height: 22,
                                                  ),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets.only(left: 15),
                                                  child: Text(
                                                    "Manage Users",
                                                    style: Theme.of(context).primaryTextTheme.titleMedium,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Container(
                                              height: 40,
                                              width: 40,
                                              // padding: EdgeInsets.only(top: 07, bottom: 07, left: 15, right: 15),
                                              child: Center(
                                                child: Image.asset(
                                                  colorController.isDarkMode!
                                                      ? "assets/images/directionRightWhite.png"
                                                      : "assets/images/direction-right 01.png",
                                                  height: 25,
                                                ),
                                              ),
                                              decoration: BoxDecoration(
                                                  shape: BoxShape.circle, color: theme.getCommonGreyBGColor()),
                                            )
                                          ],
                                        ),
                                      ),
                                    ),

                                  GetBuilder<ProfileController>(builder: (c) {
                                    return profileController.isBgServiceStarted == false
                                        ? GestureDetector(
                                            onTap: () async {
                                              // Get.to(() => const ManageUsersScreen());
                                              // lc.Location location = lc.Location();
                                              // bool _serviceEnabled;
                                              // _serviceEnabled = await location.serviceEnabled();
                                              // if (!_serviceEnabled) {
                                              //   _serviceEnabled = await location.requestService();
                                              //   if (_serviceEnabled) {
                                              //     final permission = await Geolocator.checkPermission();
                                              //     if (permission == LocationPermission.denied ||
                                              //         permission == LocationPermission.whileInUse) {
                                              //       await Geolocator.requestPermission();
                                              //     }
                                              //     // final service = FlutterBackgroundService();
                                              //     // service.invoke("stopService");
                                              //     // service.startService();
                                              //     Get.find<SplashController>().startCurrentLocationFetcingAndUpdating();
                                              //     profileController.isBgServiceStarted = true;
                                              //     profileController.update();
                                              //     global.showSnackBar(
                                              //         Text("Success! Location tracking service has been started"),
                                              //         true);
                                              //   }
                                              // } else {
                                              //   final permission = await Geolocator.checkPermission();
                                              //   if (permission == LocationPermission.denied ||
                                              //       permission == LocationPermission.whileInUse) {
                                              //     await Geolocator.requestPermission();
                                              //   }
                                              //   // final service = FlutterBackgroundService();
                                              //   // service.invoke("stopService");
                                              //   // service.startService();
                                              //   Get.find<SplashController>().startCurrentLocationFetcingAndUpdating();
                                              //   profileController.isBgServiceStarted = true;
                                              //   profileController.update();
                                              //   global.showSnackBar(
                                              //       Text("Success! Location tracking service has been started"), true);
                                              // }
                                              profileController.isBgServiceStarted = true;
                                              profileController.update();
                                              splashController.resumeLocationTracking();
                                              global.showSnackBar(
                                                  Text("Success! Location tracking service has been started"), true);
                                            },
                                            child: Container(
                                              color: Colors.transparent,
                                              padding: const EdgeInsets.only(top: 25),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Row(
                                                    children: [
                                                      CircleAvatar(
                                                        radius: 20,
                                                        backgroundColor: Color(0xFF442CB9),
                                                        child: Image.asset(
                                                          "assets/images/location.png",
                                                          height: 22,
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding: const EdgeInsets.only(left: 15),
                                                        child: Text(
                                                          "Start Location Tracking",
                                                          style: Theme.of(context).primaryTextTheme.titleMedium,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Container(
                                                    height: 40,
                                                    width: 40,
                                                    // padding: EdgeInsets.only(top: 07, bottom: 07, left: 15, right: 15),
                                                    child: Center(
                                                      child: Image.asset(
                                                        colorController.isDarkMode!
                                                            ? "assets/images/directionRightWhite.png"
                                                            : "assets/images/direction-right 01.png",
                                                        height: 25,
                                                      ),
                                                    ),
                                                    decoration: BoxDecoration(
                                                        shape: BoxShape.circle, color: theme.getCommonGreyBGColor()),
                                                  )
                                                ],
                                              ),
                                            ),
                                          )
                                        : GestureDetector(
                                            onTap: () {
                                              // Get.to(() => const ManageUsersScreen());
                                              // final service = FlutterBackgroundService();
                                              // service.invoke("stopService");
                                              // Get.find<SplashController>().stopLocationTracking();
                                              // global.showSnackBar(
                                              //     Text("Success! Location tracking service has been stopped"), true);
                                              profileController.isBgServiceStarted = false;
                                              profileController.update();
                                              splashController.pauseLocationTracking();
                                              global.showSnackBar(
                                                  Text("Success! Location tracking service has been stopped"), true);
                                            },
                                            child: Container(
                                              color: Colors.transparent,
                                              padding: const EdgeInsets.only(top: 25),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Row(
                                                    children: [
                                                      CircleAvatar(
                                                        radius: 20,
                                                        backgroundColor: Color(0xFF442CB9),
                                                        child: Image.asset(
                                                          "assets/images/location.png",
                                                          height: 22,
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding: const EdgeInsets.only(left: 15),
                                                        child: Text(
                                                          "Stop Location Tracking",
                                                          style: Theme.of(context).primaryTextTheme.titleMedium,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Container(
                                                    height: 40,
                                                    width: 40,
                                                    // padding: EdgeInsets.only(top: 07, bottom: 07, left: 15, right: 15),
                                                    child: Center(
                                                      child: Image.asset(
                                                        colorController.isDarkMode!
                                                            ? "assets/images/directionRightWhite.png"
                                                            : "assets/images/direction-right 01.png",
                                                        height: 25,
                                                      ),
                                                    ),
                                                    decoration: BoxDecoration(
                                                        shape: BoxShape.circle, color: theme.getCommonGreyBGColor()),
                                                  )
                                                ],
                                              ),
                                            ),
                                          );
                                  }),
                                  // : SizedBox(),
                                  GestureDetector(
                                    onTap: () {
                                      deleteAccountConfirmationDialog();
                                    },
                                    child: Container(
                                      color: Colors.transparent,
                                      padding: EdgeInsets.only(top: 25),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 20,
                                                backgroundColor: Color(0xFFEB5B90),
                                                child: Image.asset(
                                                  "assets/images/user-remove.png",
                                                  height: 22,
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(left: 15),
                                                child: Text(
                                                  "Delete My Account",
                                                  style: Theme.of(context).primaryTextTheme.titleMedium,
                                                ),
                                              ),
                                            ],
                                          ),
                                          GestureDetector(
                                            onTap: () {
                                              // Get.to(() => ChatDetailScreen());
                                              deleteAccountConfirmationDialog();
                                            },
                                            child: Container(
                                              height: 40,
                                              width: 40,
                                              // padding: EdgeInsets.only(top: 07, bottom: 07, left: 15, right: 15),
                                              child: Center(
                                                child: Image.asset(
                                                  colorController.isDarkMode!
                                                      ? "assets/images/directionRightWhite.png"
                                                      : "assets/images/direction-right 01.png",
                                                  height: 25,
                                                ),
                                              ),
                                              decoration: BoxDecoration(
                                                  shape: BoxShape.circle, color: theme.getCommonGreyBGColor()),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),

                                  GestureDetector(
                                    onTap: () {
                                      logoutConfirmationDialog();
                                    },
                                    child: Padding(
                                      padding: EdgeInsets.only(top: 25),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 20,
                                                backgroundColor:
                                                    colorController.isDarkMode! ? Colors.white : Color(0xFF28303F),
                                                child: Image.asset(
                                                  colorController.isDarkMode!
                                                      ? "assets/images/logoutBlack.png"
                                                      : "assets/images/logout 01.png",
                                                  height: 22,
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(left: 15),
                                                child: Text(
                                                  "Logout",
                                                  style: Theme.of(context).primaryTextTheme.titleMedium,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Container(
                                            height: 40,
                                            width: 40,
                                            // padding: EdgeInsets.only(top: 07, bottom: 07, left: 15, right: 15),
                                            child: Center(
                                              child: Image.asset(
                                                colorController.isDarkMode!
                                                    ? "assets/images/directionRightWhite.png"
                                                    : "assets/images/direction-right 01.png",
                                                height: 25,
                                              ),
                                            ),
                                            decoration: BoxDecoration(
                                                shape: BoxShape.circle, color: theme.getCommonGreyBGColor()),
                                          )
                                        ],
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ));
                      },
                    )),
                Positioned(
                  top: -50,
                  child: Column(
                    children: [
                      GetBuilder<ProfileController>(builder: (c) {
                        return CommonCircalAvatar(
                          image: profileController.myUserProfileDetail.profilePictureUrl,
                          height: 95,
                          width: 95,
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ))
          ],
        ),
      ),
      bottomNavigationBar: BottomNavScreen(
        currentIndex: Get.find<BottomNavController>().currentIndex,
      ),
    );
  }
}
