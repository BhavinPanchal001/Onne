//flutter
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:async';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/home_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/models/about_me_insights_model.dart';
import 'package:onneai_app/models/current_user_model.dart';
import 'package:onneai_app/models/date_time_model.dart';
import 'package:onneai_app/models/onne_now_model.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:onneai_app/utils/api_helper.dart';

class AccountInfoController extends GetxController {
  @override
  void onInit() async {
    super.onInit();
  }

  List<Map<String, dynamic>> lookingForList = [
    {"name": "Love", "isSelected": false},
    {"name": "Friends", "isSelected": false},
    {"name": "Networking", "isSelected": false},
    {"name": "Women", "isSelected": false},
    {"name": "Men", "isSelected": false},
    {"name": "Nature", "isSelected": false}
  ];
  APIHelper apiHelper = APIHelper();
  bool isRemembered = false;
  TextEditingController cEmail = TextEditingController();
  TextEditingController cCurrentPassword = TextEditingController();
  TextEditingController cNewPassword = TextEditingController();
  TextEditingController cConfirmNewPassword = TextEditingController();
  TextEditingController cPassword = TextEditingController();
  TextEditingController cPasswordForNew = TextEditingController();
  TextEditingController cConfirmPassword = TextEditingController();
  TextEditingController cEmailForNew = TextEditingController();
  TextEditingController cPersonName = TextEditingController();
  TextEditingController cBirthPlace = TextEditingController();
  TextEditingController cTypeAhead = TextEditingController();
  final fEmail = FocusNode();
  final fGender = FocusNode();
  final fCurrentEmail = FocusNode();
  final fNewPassword = FocusNode();
  final fConfirmNewPassword = FocusNode();
  final fPersonName = FocusNode();
  final fEmailForNew = FocusNode();
  final fPassword = FocusNode();
  final fPasswordForNew = FocusNode();
  final fBirthPlace = FocusNode();
  final fConfirmPassword = FocusNode();
  final fBirthDate = FocusNode();
  final fBirthTime = FocusNode();
  final fTypeAhead = FocusNode();
  bool hideSuggestions = false;

  String? selectedBirthPlaceId;
  TextEditingController cBirthdate = TextEditingController();
  TextEditingController cBirthTime = TextEditingController();
  bool isEmailValidated = false;
  bool? isDayBorn;

  bindExistingData(context) async {
    Map<String, dynamic> place = await apiHelper.getPlaceDetail(
        Get.find<ProfileController>().myUserProfileDetail.placeOfBirthPlaceId ??
            "",
        global.googleAPIKey);
    cTypeAhead.text = place['placeName'];
    // if (global.user!.placeOfBirthPlaceName == "" ||
    //     global.user!.placeOfBirthPlaceName == null) {
    //   Map<String, dynamic> place = await apiHelper.getPlaceDetail(
    //       Get.find<ProfileController>()
    //               .myUserProfileDetail
    //               .placeOfBirthPlaceId ??
    //           "",
    //       global.googleAPIKey);
    //   cTypeAhead.text = place['placeName'];
    // } else {
    //   cTypeAhead.text = global.user!.placeOfBirthPlaceName!;
    // }
    selectedBirthPlaceId =
        Get.find<ProfileController>().myUserProfileDetail.placeOfBirthPlaceId;
    cPersonName.text = (global.user!.name != null && global.user!.name != "")
        ? global.user!.name!
        : global.user!.firstName!;
    selectedDate = DateTime(global.user!.dateOfBirth!.year!,
        global.user!.dateOfBirth!.month!, global.user!.dateOfBirth!.day!);
    // Use locale-based date formatting
    cBirthdate.text = global.formatDateByLocale(selectedDate!, context);
    final localizations = MaterialLocalizations.of(context);
    cBirthTime.text = localizations.formatTimeOfDay(TimeOfDay(
        hour: global.user!.dateOfBirth!.hour ?? 12,
        minute: global.user!.dateOfBirth!.minute ?? 0));
    selectedBirthTime = TimeOfDay(
        hour: global.user!.dateOfBirth!.hour ?? 12,
        minute: global.user!.dateOfBirth!.minute ?? 0);
    selectedGender = global.user!.gender!;
    // if (selectedGender == 'Male') {
    //   selectedGender = 'Man';
    // } else if (selectedGender == 'Female') {
    //   selectedGender = 'Woman';
    // } else if (selectedGender == 'Trans') {
    //   selectedGender = 'Trans';
    // }
    if (selectedGender == 'Male' || selectedGender == 'MAN') {
      selectedGender = 'Man';
    } else if (selectedGender == 'Female' || selectedGender == 'WOMAN') {
      selectedGender = 'Woman';
    } else if (selectedGender == 'Trans' || selectedGender == 'TRANS') {
      selectedGender = 'Trans';
    }
    cEmail.text = Get.find<ProfileController>().myUserProfileDetail.email ?? "";
    if (cEmail.text != "") {
      isEmailValidated = EmailValidator.validate(cEmail.text);
    }
    update();
    // cBirthPlace.text  =
  }

  Future<void> updateAccount(bool? isFromAccountInfo) async {
    try {
      CurrentUser tempUser = CurrentUser();
      tempUser.firstName = cPersonName.text;
      tempUser.name = cPersonName.text;
      tempUser.placeOfBirthPlaceName = cTypeAhead.text;
      tempUser.gender = selectedGender != null
          ? Get.find<SplashController>()
              .genderTypes
              .firstWhere((element) => element.text == selectedGender)
              .code!
          : null;
      tempUser.email = cEmail.text;
      tempUser.appMode =
          Get.find<ColorController>().isDarkMode == true ? "Dark" : "Light";
      tempUser.appTheme = Get.find<ColorController>().selectedColor;
      tempUser.placeOfBirthPlaceId = selectedBirthPlaceId;
      tempUser.dateOfBirth = DateTimeModel(
        day: selectedDate!.day,
        month: selectedDate!.month,
        year: selectedDate!.year,
        hour: selectedBirthTime?.hour,
        minute: selectedBirthTime?.minute,
      );

      global.showOnlyLoaderDialog(Get.context!);
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.updateAccountInfo(tempUser).then((result) async {
            if (result.errorId == 0) {
              global.user!.firstName = tempUser.firstName;
              global.user!.dateOfBirth = tempUser.dateOfBirth;
              global.user!.placeOfBirthPlaceName = cTypeAhead.text;
              global.user!.placeOfBirthPlaceId = selectedBirthPlaceId;
              global.user!.gender = selectedGender;
              global.user!.name = tempUser.name;
              global.user!.email = tempUser.email;
              global.user!.userName = tempUser.email;
              Get.find<SplashController>().update();
              global.saveUser(global.user!);

              Get.find<ProfileController>()
                  .getGeneralProfileDetail(global.user!.userId!);

              // Reload home data since astrological profile changed
              _reloadHomeData();

              global.hideLoader();
              if (isFromAccountInfo != null && isFromAccountInfo == true) {
                global.showSnackBar(
                    const Text(
                        "Success! Account information updated successfully"),
                    true);
              }
            } else {
              global.hideLoader();
              global.showSnackBar(
                  Text(
                    result.errorMessage ?? "Something went wrong",
                  ),
                  false);
            }
            update();
          });
        }
      });
    } catch (e) {
      print("Exception - account_info_controller.dart - updateAccount():$e");
    }
  }

  DateTime? selectedDate;
  TimeOfDay? selectedBirthTime;
  String? selectedGender;
  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      currentDate: selectedDate,
      builder: (context, child) {
        final isDark = Get.find<ColorController>().isDarkMode;
        // final isDark = false;
        return Theme(
          data: Theme.of(context).copyWith(
            /// 🔥 This is the important addition

            colorScheme: isDark == true
                ? ColorScheme.dark(
                    primary: Theme.of(context).primaryColor,
                    secondary: Theme.of(context).primaryColor,
                    onSecondary: Colors.white,
                    surface: Colors.grey[850]!,
                    onSurface: Colors.white,
                    onPrimary: Colors.white)
                : ColorScheme.light(
                    primary: Theme.of(context).primaryColor,
                    secondary: Theme.of(context).primaryColor,
                    onSecondary: Colors.white,
                    surface: Colors.white,
                    onSurface: const Color(0xFF2A2B52),
                    onPrimary: const Color(0xFF2A2B52)),
            inputDecorationTheme: InputDecorationTheme(
              labelStyle: TextStyle(
                  color: isDark == true ? Colors.white : Colors.black),
              hintStyle: TextStyle(
                  color: isDark == true ? Colors.white70 : Colors.black54),
            ),
            textTheme: Theme.of(context).textTheme.apply(
                  bodyColor: isDark == true ? Colors.white : Colors.black,
                  displayColor: isDark == true ? Colors.white : Colors.black,
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      if (DateTime.now().difference(picked).inDays >= 6570) {
        selectedDate = picked;
        // Use locale-based date formatting
        cBirthdate.text = global.formatDateByLocale(selectedDate!, context);
      } else {
        selectedDate = null;
        cBirthdate.text = "";
        global.showSnackBar(Text("The age must be 18 years or older."), false);
      }
    }
  }

  List<String> genders = [
    "WOMAN",
    "MAN",
    "NON_BINARY",
    "TRANS",
    "PREFER_NOT_TO_SAY"
  ];

  // List<String> genders = ["Male", "Female"];

  Future<void> selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedBirthTime ??
          TimeOfDay(hour: DateTime.now().hour, minute: DateTime.now().minute),
      builder: (context, child) {
        final isDark = Get.find<ColorController>().isDarkMode;

        return Theme(
          data: Theme.of(context).copyWith(
            dialogBackgroundColor: Colors.white,
            colorScheme: isDark == true
                ? ColorScheme.dark(
                    primary: Theme.of(context).primaryColor,
                    secondary: Theme.of(context).primaryColor,
                    onSecondary: Colors.white,
                    surface: Colors.grey[850]!,
                    onSurface: Colors.white,
                  )
                : ColorScheme.light(
                    primary: Theme.of(context).primaryColor,
                    secondary: Theme.of(context).primaryColor,
                    onSecondary: Colors.white,
                    surface: Colors.white,
                    onSurface: Colors.black,
                  ),
            textTheme: Theme.of(context).textTheme.apply(
                  bodyColor: isDark == true ? Colors.white : Colors.black,
                  displayColor: isDark == true ? Colors.white : Colors.black,
                ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).primaryColor,
              ),
            ),
            // timePickerTheme: TimePickerThemeData(
            //   backgroundColor: Theme.of(context).primaryColorLight,
            //   dialHandColor: Theme.of(context).primaryColor,
            //   dialTextColor: isDark == true ? Colors.white : Colors.black,
            //   entryModeIconColor: Theme.of(context).primaryColor,
            //   hourMinuteTextColor: isDark == true ? Colors.white : Colors.black,
            //   hourMinuteColor:
            //       isDark == true ? Colors.grey[800] : Colors.grey[300],
            //   dayPeriodTextColor: isDark == true ? Colors.white : Colors.black,
            //   dayPeriodColor:
            //       isDark == true ? Colors.grey[800] : Colors.grey[300],
            // ),
            /// 🔥 Set proper background using TimePickerThemeData
            // timePickerTheme: TimePickerThemeData(
            //     backgroundColor: Theme.of(context).primaryColorLight,
            //     // hourMinuteTextColor: isDark! ? Colors.white : Colors.black,
            //     hourMinuteColor: Theme.of(context).primaryColorLight,
            //     dayPeriodTextColor:  Colors.white,
            //     dayPeriodColor: Theme.of(context).primaryColor,
            //     dialBackgroundColor: Theme.of(context).primaryColorLight,
            //     dialTextColor: Colors.white
            //     // entryModeIconColor: isDark ? Colors.white : Colors.black,
            //     ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      selectedBirthTime = picked;
      // selectedBirthTime.
      // cBirthTime.text = TimeOfDay.fromDateTime(selectedBirthTime!, [dd, '-', mm, '-', yyyy]);
      // cBirthTime.text = DateFormat.yMd().add_jm().format(DateTime.now());
      final localizations = MaterialLocalizations.of(context);
      final formattedTime = localizations.formatTimeOfDay(selectedBirthTime!);
      cBirthTime.text = formattedTime;
      update();
    }
  }

  void clearSignupForm() {
    cPersonName.text = "";
    cTypeAhead.text = "";
    cBirthdate.text = "";
    selectedDate = null;
    selectedBirthTime = null;
    cBirthTime.text = "";
    selectedGender = null;
    cEmailForNew.text = "";
    cPasswordForNew.text = "";
    cConfirmPassword.text = "";
    update();
  }

  /// Reload home data after account info update
  /// Since astrological data depends on birth info, we need fresh insights
  void _reloadHomeData() {
    try {
      Future.microtask(() async {
        print("🔄 Reloading home data after account update...");

        final homeController = Get.find<HomeController>();
        final matchController = Get.find<MatchController>();

        // Clear existing data to force reload
        homeController.onneNowApiCallCount++;
        homeController.aboutMeApiCallCount++;
        homeController.onneNow = OnneNow(insightsList: []);
        homeController.aboutMeInsights = AboutMeInsights(insightsList: []);
        homeController.clearLazyloadingForOnneNow();
        homeController.clearLazyloadingForAboutMe();
        homeController.isInitialized = false;

        // Reload home and match APIs
        await Future.wait([
          homeController.getOnneNow(DateTime.now(), isHideLoader: true),
          homeController.aboutMe(isHideLoader: true),
          matchController.refreshMatchDataAfterAccountUpdate(),
        ]);

        homeController.isInitialized = true;
        print("✅ Home data reloaded successfully");
      });
    } catch (e) {
      print("Exception - account_info_controller.dart - _reloadHomeData(): $e");
    }
  }
}
