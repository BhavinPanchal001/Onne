//flutter
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:async';
import 'dart:io';
import 'package:date_format/date_format.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
// import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart' as lc;
import 'package:onneai_app/controllers/home_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/meet_controller.dart';
import 'package:onneai_app/models/about_me_insights_model.dart';
import 'package:onneai_app/models/onne_now_model.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/inapp_purchase_controller.dart';
import 'package:onneai_app/controllers/notification_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/models/current_user_model.dart';
import 'package:onneai_app/models/date_time_model.dart';
import 'package:onneai_app/models/location_model.dart';
import 'package:onneai_app/screens/change_password_success_screen.dart';
import 'package:onneai_app/screens/home_screen.dart';
import 'package:onneai_app/screens/instruction_send_screen.dart';
import 'package:onneai_app/screens/login_screen.dart';
import 'package:onneai_app/screens/main_bottom_screen.dart';
import 'package:onneai_app/screens/sign_up_screen.dart';
import 'package:onneai_app/screens/sign_up_success_screen.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/utils/secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginController extends GetxController {
  @override
  void onInit() async {
    super.onInit();
  }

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
  TextEditingController cNewPasswordForForgotChange = TextEditingController();
  TextEditingController cConfirmPasswordForForgotChange = TextEditingController();
  final fEmail = FocusNode();
  final fNewPasswordForgotChange = FocusNode();
  final fConfirmPasswordForgotChange = FocusNode();
  final fCurrentEmail = FocusNode();
  final fNewPassword = FocusNode();
  final fConfirmNewPassword = FocusNode();
  final fGender = FocusNode();
  final fGenderForNewMatch = FocusNode();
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

  DateTime? selectedDate;
  TimeOfDay? selectedBirthTime;
  String? selectedGender;
  String? selectedGenderForNewMatch;
  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      currentDate: selectedDate,
      // builder: (context, child) {
      //   final isDark = Get.find<ColorController>().isDarkMode;
      //   // final isDark = false;
      //   return Theme(
      //     data: Theme.of(context).copyWith(
      //       colorScheme: isDark == true
      //           ? ColorScheme.dark(
      //               primary: Theme.of(context).primaryColor,
      //               secondary: Theme.of(context).primaryColor,
      //               onSecondary: Colors.white,
      //               surface: Colors.grey[850]!,
      //               onSurface: Colors.white,
      //             )
      //           : ColorScheme.light(
      //               primary: Theme.of(context).primaryColor,
      //               secondary: Theme.of(context).primaryColor,
      //               onSecondary: Colors.white,
      //               surface: Colors.white,
      //               onSurface: Colors.black,
      //             ),
      //       inputDecorationTheme: InputDecorationTheme(
      //         labelStyle: TextStyle(
      //             color: isDark == true ? Colors.white : Colors.black),
      //         hintStyle: TextStyle(
      //             color: isDark == true ? Colors.white70 : Colors.black54),
      //       ),
      //       textTheme: Theme.of(context).textTheme.apply(
      //             bodyColor: isDark == true ? Colors.white : Colors.black,
      //             displayColor: isDark == true ? Colors.white : Colors.black,
      //           ),
      //     ),
      //     child: child!,
      //   );
      // },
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
              labelStyle: TextStyle(color: isDark == true ? Colors.white : Colors.black),
              hintStyle: TextStyle(color: isDark == true ? Colors.white70 : Colors.black54),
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
    // final DateTime? picked = await showDatePicker(
    //   context: context,
    //   // initialDate: DateTime.now(),
    //   firstDate: DateTime(1900),
    //   lastDate: DateTime.now(),
    //   builder: (context, child) {
    //     return Theme(
    //       data: Theme.of(context).copyWith(
    //         inputDecorationTheme: const InputDecorationTheme(
    //           labelStyle: TextStyle(color: Colors.black),
    //           floatingLabelBehavior: FloatingLabelBehavior.auto,
    //           // ✅ Add this line:
    //           hintStyle: TextStyle(color: Colors.black),
    //         ),
    //         // textTheme: const TextTheme(
    //         //   // These still help with the dialog's other text
    //         //   bodyMedium: TextStyle(color: Colors.black),
    //         //   titleMedium: TextStyle(color: Colors.black),
    //         // ),
    //         // // ✅ This is the actual fix:
    //         // primaryTextTheme: TextTheme(
    //         //   titleLarge: TextStyle(color: Colors.black), // Material 3
    //         //   bodyLarge: TextStyle(color: Colors.black), // Material 2
    //         // ),
    //       ),
    //       child: child!,
    //     );
    //   },
    // );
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

  List<String> genders = ["Man", "Woman", "Non-binary", "Trans", "Prefer not to say"];
  // List<String> genders = ["Male", "Female"];
  Future<void> selectTime(BuildContext context) async {
    // final TimeOfDay? picked = await showTimePicker(
    //   context: context,
    //   // initialDate: DateTime.now(),
    //   initialTime: const TimeOfDay(hour: 10, minute: 47),
    //   builder: (context, child) {
    //     return Theme(
    //       data: Theme.of(context).copyWith(
    //         colorScheme: ColorScheme.light(
    //           primary: Theme.of(context).primaryColor,
    //           secondary: Theme.of(context).primaryColor, // AM/PM selector color
    //           onSecondary: Colors.white,
    //         ),
    //         textTheme: TextTheme(
    //           titleLarge: TextStyle(color: Colors.black), // "Select time"
    //           bodyLarge: TextStyle(color: Colors.black), // numbers
    //           bodyMedium:
    //               TextStyle(color: Theme.of(context).primaryColor), // AM/PM
    //         ),
    //       ),
    //       child: child!,
    //     );
    //   },
    // );
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedBirthTime ?? TimeOfDay(hour: DateTime.now().hour, minute: DateTime.now().minute),
      // builder: (context, child) {
      //   final isDark = Get.find<ColorController>().isDarkMode;

      //   return Theme(
      //     data: Theme.of(context).copyWith(
      //       colorScheme: isDark == true
      //           ? ColorScheme.dark(
      //               primary: Theme.of(context).primaryColor,
      //               secondary: Theme.of(context).primaryColor,
      //               onSecondary: Colors.white,
      //               surface: Colors.grey[850]!,
      //               onSurface: Colors.white,
      //             )
      //           : ColorScheme.light(
      //               primary: Theme.of(context).primaryColor,
      //               secondary: Theme.of(context).primaryColor,
      //               onSecondary: Colors.white,
      //               surface: Colors.white,
      //               onSurface: Colors.black,
      //             ),
      //       textTheme: Theme.of(context).textTheme.apply(
      //             bodyColor: isDark == true ? Colors.white : Colors.black,
      //             displayColor: isDark == true ? Colors.white : Colors.black,
      //           ),
      //       textButtonTheme: TextButtonThemeData(
      //         style: TextButton.styleFrom(
      //           foregroundColor: Theme.of(context).primaryColor,
      //         ),
      //       ),
      //       timePickerTheme: TimePickerThemeData(
      //         backgroundColor: isDark == true ? Colors.grey[900] : Colors.white,
      //         dialHandColor: Theme.of(context).primaryColor,
      //         dialTextColor: isDark == true ? Colors.white : Colors.black,
      //         entryModeIconColor: Theme.of(context).primaryColor,
      //         hourMinuteTextColor: isDark == true ? Colors.white : Colors.black,
      //         hourMinuteColor:
      //             isDark == true ? Colors.grey[800] : Colors.grey[300],
      //         dayPeriodTextColor: isDark == true ? Colors.white : Colors.black,
      //         dayPeriodColor:
      //             isDark == true ? Colors.grey[800] : Colors.grey[300],
      //       ),
      //     ),
      //     child: child!,
      //   );
      // },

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

  removeDeviceToken() async {
    await apiHelper.removeDeviceToken();
  }

  logout() async {
    print("logout called");

    // Dismiss any active tutorial/showcase before logout
    global.dismissTutorial();

    Get.find<SplashController>().stopLocationTracking();

    // Reset Match controller data
    Get.find<MatchController>().clearDataForLazyLoading();
    Get.find<MatchController>().clearDataForLazyLoadingForPendingInvitation();
    Get.find<MatchController>().totalCountOfPendingInvitations = 0;
    // Get.find<MeetController>().isFiltered = false;
    // Get.find<MeetController>().isSorted = false;

    // Reset Home controller data
    Get.find<HomeController>().clearAllData();

    // Reset Meet controller data
    Get.find<MeetController>().clearDataForLazyLoading();
    Get.find<MeetController>().isMeetinitcalled = false;

    // await apiHelper.removeDeviceToken().then(
    //   (value) async {
    // if (value.errorId == 0) {
    cPassword.text = "";
    if (global.sp != null) {
      global.sp = await SharedPreferences.getInstance();
    }
    global.sp!.remove("currentUser");
    global.sp!.remove("isDarkMode");
    global.sp!.remove("appColor");
    global.sp!.remove("emailForForgotPassword");
    global.sp!.remove("resetPasswordToken");
    global.sp!.remove("isFromInitialLink");
    global.sp!.remove("userPassword");
    await SecureTokenStorage.clear();
    Get.to(() => const LoginScreen());
    // apiHelper.removeDeviceToken();
    // }
    // },
    // );
  }

  Future<void> getBasicAccountInfo() async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.getBasicAccountInfo().then((result) async {
            if (result.errorId == 0) {
              CurrentUser user = result.data;
              if (user.appMode != null && user.appMode != "") {
                Get.find<ColorController>().isDarkMode = user.appMode == "Dark" ? true : false;
                global.sp!.setBool("isDarkMode", Get.find<ColorController>().isDarkMode ?? false);
                //Get.find<ColorController>().selectedColor = user!.appTheme;
                Get.find<ColorController>().selectedColor = user.appTheme ?? "Orange";
                global.sp!.setString("appColor", Get.find<ColorController>().selectedColor);
                Get.find<ColorController>().update();
              } else {
                Get.find<ColorController>().isDarkMode = true;
                global.sp!.setBool("isDarkMode", Get.find<ColorController>().isDarkMode ?? false);
                Get.find<ColorController>().selectedColor = "Orange";
                Get.find<ColorController>().update();
              }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - login_controller.dart - getBasicAccountInfo():$e");
    }
  }

  Future<void> loginAfterSubscriptionChange() async {
    try {
      global.showOnlyLoaderDialog(Get.context!);
      await global.checkBody().then((result) async {
        if (result) {
          if (global.sp!.getString('userPassword') != null) {
            await apiHelper.logIn(global.user!.userName!, global.sp!.getString('userPassword')!).then((result) async {
              print("result : $result");
              global.hideLoader();
              if (result.errorId == 0) {
                global.user!.accessToken = result.data.accessToken;
                global.saveUser(global.user!);
                // Store user password in SharedPreferences for future use
                await apiHelper.storeUserPassword(global.user!.password!);
                print("access token of logged in user : " + global.user!.accessToken.toString());
              } else {
                global.showSnackBar(Text("${result.errorMessage}"), false);
              }
              update();
            });
          }
        }
      });
    } catch (e) {
      print("Exception - login_controller.dart - login():$e");
    }
  }

  Future<void> login(bool? isRequiredPreload) async {
    try {
      global.showOnlyLoaderDialog(Get.context!);
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.logIn(cEmail.text, cPassword.text).then((result) async {
            if (result.errorId == 0) {
              global.user = result.data;
              global.saveUser(global.user!);

              // Store user password in SharedPreferences for future use
              await apiHelper.storeUserPassword(cPassword.text);

              await getBasicAccountInfo();
              global.hideLoader();
              Get.find<InAppPurchaseController>().getPurchaseHistory();
              Get.find<BottomNavController>().currentIndex = 0;
              Get.find<BottomNavController>().isBottomBgBlack = false;
              Get.find<BottomNavController>().update();
              Get.find<ProfileController>().getGeneralProfileDetail(global.user!.userId!);
              Get.find<NotificationController>().getUnReadNotificationCount();
              registerDevice();

              // Preload data after login for better performance
              if (isRequiredPreload != null && isRequiredPreload == true) {
                preloadAppData();
              }

              // Get.to(() => const HomeScreen());
              Get.offAll(() => const MainBottomScreen());
              lc.Location location = lc.Location();
              bool _serviceEnabled;
              _serviceEnabled = await location.serviceEnabled();
              if (!_serviceEnabled) {
                _serviceEnabled = await location.requestService();
              }
              final permission = await Geolocator.checkPermission();
              if (permission == LocationPermission.denied || permission == LocationPermission.whileInUse) {
                await Geolocator.requestPermission();
              }
              // final service = FlutterBackgroundService();
              // service.invoke("stopService");
              // service.startService();
              Get.find<SplashController>().startCurrentLocationFetcingAndUpdating();
              print("access token of logged in user : " + global.user!.accessToken.toString());
            } else {
              global.hideLoader();
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
            update();
          });
        }
      });
    } catch (e) {
      global.hideLoader();
      print("Exception - login_controller.dart - login():$e");
    }
  }

  Future<void> registerDevice() async {
    try {
      // global.showOnlyLoaderDialog(Get.context!);
      String handle = "";
      await global.checkBody().then((result) async {
        if (result) {
          if (Platform.isAndroid) {
            String? fcmToken = await FirebaseMessaging.instance.getToken();
            handle = fcmToken!;
          } else if (Platform.isIOS) {
            String? fcmToken = await FirebaseMessaging.instance.getToken();
            handle = fcmToken!;
          }
          print("fcmtoken : " + handle);
          await apiHelper.registerDevice(handle, []).then((result) async {
            if (result.errorId == 0) {
            } else {
              // global.showSnackBar(Text("${result.errorMessage}"), false);
            }
            update();
          });
        }
      });
    } catch (e) {
      print("Exception - login_controller.dart - RegisterDevice():$e");
    }
  }

  void clearDataForChangePassword() {
    cCurrentPassword.text = "";
    cNewPassword.text = "";
    cConfirmNewPassword.text = "";
    update();
  }

  Future<void> changePassword() async {
    try {
      global.showOnlyLoaderDialog(Get.context!);
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.changePassword(cCurrentPassword.text, cNewPassword.text).then((result) async {
            global.hideLoader();
            if (result.errorId == 0) {
              cCurrentPassword.text = "";
              cNewPassword.text = "";
              cConfirmNewPassword.text = "";
              global.user!.lastPasswordUpdatedDateTime = DateTime.now();
              global.saveUser(global.user!);

              // Store the new password in SharedPreferences
              await apiHelper.storeUserPassword(cNewPassword.text);

              global.showSnackBar(Text("Success! Your password updated."), true);
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
            update();
          });
        }
      });
    } catch (e) {
      print("Exception - login_controller.dart - changePassword():$e");
    }
  }

  Future<void> forgotPassword({String? email}) async {
    try {
      global.showOnlyLoaderDialog(Get.context!);
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.forgotPassword((email != "" && email != null) ? email : cEmail.text).then((result) async {
            global.hideLoader();
            if (result.errorId == 0) {
              String emailUsed = (email != "" && email != null) ? email : cEmail.text;
              global.sp!.setString("emailForForgotPassword", emailUsed);
              Get.to(() => const InstructionSentScreen());
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
            update();
          });
        }
      });
    } catch (e) {
      print("Exception - login_controller.dart - forgotPassword():$e");
    }
  }

  Future<void> resetPassword(String email, String password, String token) async {
    try {
      global.showOnlyLoaderDialog(Get.context!);
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.resetPassword(cEmail.text, password, token).then((result) async {
            global.hideLoader();
            if (result.errorId == 0) {
              Get.to(() => const ChangePasswordSuccessScreen());
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
            update();
          });
        }
      });
    } catch (e) {
      print("Exception - login_controller.dart - resetPassword():$e");
    }
  }

  Future<void> checkUserExist() async {
    try {
      global.showOnlyLoaderDialog(Get.context!);
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.checkUserExist(cEmail.text).then((result) async {
            global.hideLoader();
            if (result.errorId == 0) {
              if (result.data == true) {
                login(true);
              } else {
                global.showSnackBar(Text("User is not exist please signup first"), false);
              }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
            update();
          });
        }
      });
    } catch (e) {
      print("Exception - login_controller.dart - login():$e");
    }
  }

  void clearSignupForm() {
    cPersonName.text = "";
    cBirthPlace.text = "";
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

  // Future<void> signup() async {
  //   try {
  //     CurrentUser tempUser = CurrentUser();
  //     tempUser.firstName = cPersonName.text;
  //     tempUser.password = cPasswordForNew.text;
  //     tempUser.email = cEmailForNew.text;
  //     tempUser.placeOfBirthPlaceName = cTypeAhead.text;
  //     tempUser.gender = selectedGender;
  //     tempUser.placeOfBirthPlaceId = selectedBirthPlaceId;
  //     tempUser.dateOfBirth = DateTimeModel(
  //       day: selectedDate!.day,
  //       month: selectedDate!.month,
  //       year: selectedDate!.year,
  //       hour: selectedBirthTime?.hour,
  //       minute: selectedBirthTime?.minute,
  //     );

  //     global.showOnlyLoaderDialog(Get.context!);
  //     await global.checkBody().then((result) async {
  //       if (result) {
  //         await apiHelper.signup(tempUser).then((result) async {
  //           global.hideLoader();
  //           if (result.errorId == 0) {
  //             // global.user = result.data;
  //             // global.saveUser(global.user!);
  //             Get.to(() => const SignUpSuccessfullScreen());
  //           } else {
  //             global.showSnackBar(Text(result.errorMessage ?? "Something went wrong"), false);
  //           }
  //           update();
  //         });
  //       }
  //     });
  //   } catch (e) {
  //     print("Exception - login_controller.dart - signup():$e");
  //   }
  // }
  Future<void> signup() async {
    try {
      CurrentUser tempUser = CurrentUser();
      tempUser.firstName = cPersonName.text;
      tempUser.password = cPasswordForNew.text;
      tempUser.email = cEmailForNew.text;
      tempUser.placeOfBirthPlaceName = cTypeAhead.text;
      tempUser.gender = selectedGender != null
          ? Get.find<SplashController>().genderTypes.firstWhere((element) => element.text == selectedGender).code!
          : null;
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
          // await apiHelper
          //     .createAccount(tempUser.email!, tempUser.password!)
          //     .then((resultForCreateAccount) async {
          //   // global.hideLoader();
          //   if (resultForCreateAccount.errorId == 0) {
          //     await apiHelper.logIn(tempUser.email!, tempUser.password!).then(
          //       (resultForLogin) async {
          //         if (resultForLogin.errorId == 0) {
          //           global.user = resultForLogin.data;
          //           global.saveUser(global.user!);
          //           tempUser.accountId = resultForLogin.data.accountId;
          //           await apiHelper.signup(tempUser).then(
          //             (resultForSignup) {
          //               if (resultForSignup.errorId == 0) {
          //                 global.hideLoader();
          //                 Get.to(() => const SignUpSuccessfullScreen());
          //               } else {
          //                 global.hideLoader();
          //                 global.showSnackBar(
          //                     Text(resultForSignup.errorMessage ??
          //                         "Something went wrong"),
          //                     false);
          //               }
          //             },
          //           );
          //         } else {
          //           global.hideLoader();
          //           global.showSnackBar(
          //               Text(resultForLogin.errorMessage ??
          //                   "Something went wrong"),
          //               false);
          //         }
          //       },
          //     );
          //   } else {
          //     global.hideLoader();
          //     global.showSnackBar(
          //         Text(resultForCreateAccount.errorMessage ??
          //             "Something went wrong"),
          //         false);
          //   }
          //   update();
          // });
          await apiHelper.createAccount(tempUser.email!, tempUser.password!).then((resultForCreateAccount) async {
            // global.hideLoader();
            if (resultForCreateAccount.errorId == 0) {
              tempUser.accountId = resultForCreateAccount.data['AccountId'];
              await apiHelper.signup(tempUser).then(
                (resultForSignup) async {
                  if (resultForSignup.errorId == 0) {
                    await apiHelper.logIn(tempUser.email!, tempUser.password!).then(
                      (resultForLogin) async {
                        if (resultForLogin.errorId == 0) {
                          global.user = resultForLogin.data;
                          global.saveUser(global.user!);

                          // Store user password in SharedPreferences for future use
                          await apiHelper.storeUserPassword(tempUser.password!);

                          global.hideLoader();
                          Get.to(() => const SignUpSuccessfullScreen());
                          preloadAppData();
                        } else {
                          global.hideLoader();
                          global.showSnackBar(Text(resultForLogin.errorMessage ?? "Something went wrong"), false);
                        }
                      },
                    );
                  } else {
                    global.hideLoader();
                    global.showSnackBar(Text(resultForSignup.errorMessage ?? "Something went wrong"), false);
                  }
                },
              );
            } else {
              global.hideLoader();
              global.showSnackBar(Text(resultForCreateAccount.errorMessage ?? "Something went wrong"), false);
            }
            update();
          });
        }
      });
    } catch (e) {
      print("Exception - login_controller.dart - signup():$e");
    }
  }

  Future<List<Location>> autoLocation(String pattern) async {
    try {
      List<Location> _locationList = [];
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.autoCompleteLocation(pattern).then((result) {
            if (result != null) {
              if (result.errorId == 0) {
                _locationList = result.data;
              } else {
                _locationList = [];
                // if (result.errorMessage != null) {
                //   global.showSnackBar(result.errorMessage);
                // } else {
                //   global.showSnackBar('Place not Found');
                // }
              }
            }
          });
        }
      });
      return _locationList;
    } catch (e) {
      print("Exception - login_controller.dart - _autoLocation():" + e.toString());

      return new List.empty(growable: true);
    }
  }

  /// Preload app data after successful login or app restart
  /// Loads Home (onneNow & aboutMe), Meet users (grid & card view), and Matches in background
  void preloadAppData() {
    try {
      // Preload data asynchronously without blocking navigation
      Future.microtask(() async {
        print("🚀 Starting data preload after login...");

        // Set flag to indicate preloading is in progress
        Get.find<MeetController>().isPreloadingInProgress = true;
        Get.find<HomeController>().isPreloadingInProgress = true;

        // Get HomeController instance
        final homeController = Get.find<HomeController>();
        homeController.onneNowApiCallCount++;
        homeController.aboutMeApiCallCount++;
        // Clear and reset data structures
        homeController.selectedDate = null;
        homeController.onneNow = OnneNow();
        homeController.aboutMeInsights = AboutMeInsights();

        // Preload all data in parallel for maximum performance
        await Future.wait([
          // Home APIs
          homeController.getOnneNow(DateTime.now(), isHideLoader: true),
          homeController.aboutMe(isHideLoader: true),
          // Meet APIs
          Get.find<MeetController>().getMeetUsersGridView(false),
          // Match API
          Get.find<MatchController>().getMatches(false),
        ]);
        Get.find<MeetController>().switchToGridView();
        await Get.find<MeetController>().getMeetUsersCardView(false);

        // Clear flag after preloading is complete
        Get.find<MatchController>().ensureAllMatchesLoaded();
        Get.find<MeetController>().isPreloadingInProgress = false;
        Get.find<HomeController>().isPreloadingInProgress = false;
        print("✅ All data preloaded (Home, Meet, Matches)");
        print("🎉 Data preload completed!");
      });
    } catch (e) {
      print("Exception - login_controller.dart - preloadAppData(): $e");
      // Clear flag on error
      Get.find<MeetController>().isPreloadingInProgress = false;
      Get.find<HomeController>().isPreloadingInProgress = false;
    }
  }
}
