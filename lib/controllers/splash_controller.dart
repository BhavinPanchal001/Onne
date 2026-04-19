//flutter
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
// import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:location/location.dart' as lc;
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/home_controller.dart';
import 'package:onneai_app/controllers/in_app_purchase_controller2.dart';
import 'package:onneai_app/controllers/inapp_purchase_controller.dart';
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/notification_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/controllers/report_controller.dart';
import 'package:onneai_app/models/asset_data_model.dart';
import 'package:onneai_app/models/current_user_model.dart';
import 'package:onneai_app/models/gender_model.dart';
import 'package:onneai_app/screens/chat_detail_screen.dart';
import 'package:onneai_app/screens/followers_following_screen.dart';
import 'package:onneai_app/screens/forgot_change_password_screen.dart';
import 'package:onneai_app/screens/main_bottom_screen.dart';
import 'package:onneai_app/screens/home_screen.dart';
import 'package:onneai_app/screens/login_screen.dart';
import 'package:onneai_app/screens/notification_screen.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:shared_preferences/shared_preferences.dart';

class SplashController extends GetxController {
  @override
  void onInit() async {
    super.onInit();
  }

  APIHelper apiHelper = APIHelper();
  AssetData assetData = AssetData();
  ReportController reportController = Get.put(ReportController());

  InAppPurchaseController inAppPurchaseController = Get.put(InAppPurchaseController());
  InAppPurchaseController2 inAppPurchaseController2 = Get.put(InAppPurchaseController2());
  // List<String> bottomNavData = ["ONNI_NOW", "ONNI_MATCH", "ONNI_MEET", "CHAT", "USER_PROFILE"];
  // List<String> bottomNavData = [
  //   "ONNI_NOW",
  //   "ONNI_MATCH",
  //   "ONNI_MEET",
  //   "CHAT",
  // ];
  StreamSubscription<Position>? _positionSubscription;
  Position? _lastUploadedPosition;
  Timer? _locationServiceCheckTimer;
  StreamSubscription<ServiceStatus>? _serviceStatusSubscription;

  bool get isLocationTrackingActive => _positionSubscription != null;
  void _listenServiceStatus() {
    _serviceStatusSubscription = Geolocator.getServiceStatusStream().listen((ServiceStatus status) async {
      print("Location service status changed: $status");

      if (status == ServiceStatus.enabled) {
        // Wait a moment for OS sensor to settle
        await Future.delayed(const Duration(seconds: 1));
        _positionSubscription?.resume();
      } else {
        print("Location disabled → Pausing stream");
        _positionSubscription?.pause();
      }
    });
  }

  void startCurrentLocationFetcingAndUpdating() {
    _positionSubscription?.cancel();
    _initialiseCurrentLocation();
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100, // Reduce stream emissions - filters GPS noise at stream level
      ),
    ).listen(
      (Position position) {
        if (_shouldSendUpdate(position)) {
          _lastUploadedPosition = position;
          updateCurrentLocation(position.latitude, position.longitude);
        }
      },
      onError: (error) {
        print("Error receiving location updates: $error");
        // Check if location service is disabled and restart when enabled
        _checkAndRestartLocationTracking();
      },
      cancelOnError: false,
    );

    // Periodically check location service status and restart if needed
    _startLocationServiceMonitoring();
  }

  void _startLocationServiceMonitoring() {
    _locationServiceCheckTimer?.cancel();
    // Only check periodically if stream is having issues (less frequent to save battery)
    // Check every 2 minutes instead of 30 seconds
    _locationServiceCheckTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      // Only check if stream should be active but might have issues
      if (global.user != null && _positionSubscription == null) {
        _checkAndRestartLocationTracking();
      } else if (global.user == null) {
        // User logged out, stop monitoring
        timer.cancel();
        _locationServiceCheckTimer = null;
      }
    });
  }

  Future<void> _checkAndRestartLocationTracking() async {
    try {
      // Only check if user is logged in
      if (global.user == null) {
        return;
      }

      lc.Location location = lc.Location();
      bool serviceEnabled = await location.serviceEnabled();

      if (!serviceEnabled) {
        // Location service is disabled - wait for it to be enabled
        print("Location service is disabled, waiting for re-enable...");
        return;
      }

      // Check permission
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        print("Location permission denied, cannot restart tracking");
        return;
      }

      // If stream is null but service is enabled - restart it
      if (_positionSubscription == null) {
        print("Location service re-enabled, restarting location tracking...");
        startCurrentLocationFetcingAndUpdating();
      }
      // If stream exists, it should be working (onError will handle issues)
    } catch (e) {
      print("Error checking location service status: $e");
    }
  }

  void pauseLocationTracking() {
    print("Location disabled → Pausing stream");
    _positionSubscription?.pause();
  }

  void resumeLocationTracking() {
    print("Location enabled → Resuming stream");
    _positionSubscription?.resume();
  }

  void stopLocationTracking() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _lastUploadedPosition = null; // Reset for new user login
    _locationServiceCheckTimer?.cancel();
    _locationServiceCheckTimer = null;
  }

  List<Gender> genderTypes = [];
  List<String> genderTypesNameList = [];
  List<String> genderTypesCodeList = [];

  Future<void> getAssetData() async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.getAssetData().then((result) async {
            if (result.errorId == 0) {
              assetData = result.data;
              genderTypes = assetData.genderTypes;

              // Sort gender types to put "man" first, then "woman", then others
              genderTypes.sort((a, b) {
                String aText = a.text?.toLowerCase() ?? '';
                String bText = b.text?.toLowerCase() ?? '';

                // Man comes first
                if (aText == 'man' && bText != 'man') return -1;
                if (bText == 'man' && aText != 'man') return 1;

                // Woman comes second
                if (aText == 'woman' && bText != 'woman' && bText != 'man') return -1;
                if (bText == 'woman' && aText != 'woman' && aText != 'man') return 1;

                // All others maintain their original order
                return 0;
              });

              genderTypesNameList = genderTypes.map((e) => e.text!).toList();
              genderTypesCodeList = genderTypes.map((e) => e.code!).toList();
              update();
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - splash_controller.dart - getAssetData():$e");
    }
  }

  Future<void> updateCurrentLocation(double lat, double lng) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.updateCurrentLocation(lat, lng).then((result) async {
            if (result.errorId == 0) {
              // global.locationUpdatesCount = global.locationUpdatesCount + 1;
              // global.showSnackBar(
              //   Text("Location has been updated ${global.locationUpdatesCount}"),
              //   false,
              // );
              // // Add to local notification
              // Get.find<NotificationController>().addLocalNotification(
              //   "Location updated ${global.locationUpdatesCount} times",
              //   "Location has been updated ${global.locationUpdatesCount}",
              // );
              if (global.user!.placeOfBirthPlaceLatLng!["lat"] == 32.2431872 &&
                  global.user!.placeOfBirthPlaceLatLng!["lng"] == 77.1891761) {
                // defualt for new register user
                global.user!.placeOfBirthPlaceLatLng!["lat"] = lat;
                global.user!.placeOfBirthPlaceLatLng!["lng"] = lng;
                Get.find<ProfileController>().getAddressFromLatLng(lat, lng).then((address) {
                  global.user!.placeOfBirthPlaceName = address;
                  update();
                });
                update();
              }
            } else {
              // global.showSnackBar(Text("${result.errorMessage}"), false);
            }
            // update();
          });
        }
      });
    } catch (e) {
      print("Exception - splash_controller.dart - updateCurrentLocation():$e");
    }
  }

  Stream<Position> positionStream = Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // in meters, to reduce noise or battery usage
    ),
  );

  void startForegroundLocationTracking() {
    positionStream.listen((Position position) {
      print("Current position lat : " + position.latitude.toString() + " lng : " + position.longitude.toString());
      // Here, you can call your API to update the location
      // _updateLocationToServer(position);
    });
  }

  Future<void> _initialiseCurrentLocation() async {
    try {
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (_shouldSendUpdate(position)) {
        _lastUploadedPosition = position;
        updateCurrentLocation(position.latitude, position.longitude);
      }
    } catch (e) {
      print("Initial location fetch failed: $e");
    }
  }

  bool _shouldSendUpdate(Position position) {
    // First update always sends
    if (_lastUploadedPosition == null) {
      return true;
    }

    // Calculate distance from last uploaded position
    final double distance = Geolocator.distanceBetween(
      _lastUploadedPosition!.latitude,
      _lastUploadedPosition!.longitude,
      position.latitude,
      position.longitude,
    );

    // Only update if moved at least 250 meters (filters GPS noise/drift)
    // GPS can show significant drift (e.g., 77m) even when stationary
    // Higher threshold ensures only real movement triggers API calls
    return distance >= 250;
  }

  init() async {
    try {
      global.checkBody2().then((result) async {
        if (result) {
          global.sp = await SharedPreferences.getInstance();
          if (global.sp!.containsKey("isDarkMode")) {
            Get.find<ColorController>().isDarkMode = global.sp!.getBool("isDarkMode");
            Get.find<ColorController>().update();
          } else {
            global.sp!.setBool("isDarkMode", Get.find<ColorController>().isDarkMode ?? false);
          }
          if (global.sp!.containsKey("appColor")) {
            Get.find<ColorController>().selectedColor = global.sp!.getString("appColor")!;
            Get.find<ColorController>().update();
          } else {
            // Get.find<ColorController>().selectedColor = theme.availableColors[0]['colorName'];
            // Get.find<ColorController>().update();
            global.sp!.setString("appColor", Get.find<ColorController>().selectedColor);
          }
          await global.checkBody().then((result) async {
            if (result) {
              inAppPurchaseController.initInAppPurchase(isDowngradeCheck: true);
              // inAppPurchaseController2.initConnection();
              // await Future.delayed(Duration(seconds: 2));
              await getAssetData();
              Future.delayed(const Duration(seconds: 0), () async {
                if (global.sp!.getString('currentUser') != null) {
                  global.user = CurrentUser.fromJson(json.decode(global.sp!.getString("currentUser")!));
                  global.saveUser(global.user!);
                  reportController.getReportTypes();
                  Get.put(LoginController()).registerDevice();

// here call updateCurrentLocation()
                  lc.Location location = lc.Location();
                  bool _serviceEnabled;
                  _serviceEnabled = await location.serviceEnabled();
                  if (!_serviceEnabled) {
                    _serviceEnabled = await location.requestService();
                    if (_serviceEnabled) {
                      final permission = await Geolocator.checkPermission();
                      if (permission == LocationPermission.denied || permission == LocationPermission.whileInUse) {
                        await Geolocator.requestPermission();
                      }
                      // final service = FlutterBackgroundService();
                      // service.invoke("stopService");
                      // service.startService();
                      Get.find<SplashController>().startCurrentLocationFetcingAndUpdating();
                    }
                  } else {
                    final permission = await Geolocator.checkPermission();
                    if (permission == LocationPermission.denied || permission == LocationPermission.whileInUse) {
                      await Geolocator.requestPermission();
                    }
                    // final service = FlutterBackgroundService();
                    // service.invoke("stopService");
                    // service.startService();
                    // over here
                    // startForegroundLocationTracking();
                    _listenServiceStatus();
                    startCurrentLocationFetcingAndUpdating();
                  }

                  Get.find<ProfileController>().getGeneralProfileDetail(global.user!.userId!);

                  // Preload app data after auto-login on app restart
                  Get.find<LoginController>().preloadAppData();

                  if (global.generalPayload != null) {
                    Map<String, dynamic> convetedPayLoad = json.decode(global.generalPayload);
                    // global.generalPayload = null;
                    // if (convetedPayLoad != {} &&
                    //     convetedPayLoad['notificationType'] != null) {
                    //   if (convetedPayLoad['notificationType'] ==
                    //       "1") // suppose this for chat redirection
                    //   {
                    //     global.showOnlyLoaderDialog(Get.context);
                    //     await Get.find<ChatController>().getChatByUsers(
                    //         global.user!.userId!,
                    //         int.parse(convetedPayLoad['senderId']));
                    //     global.hideLoader();
                    //     if (Get.find<ChatController>().singleChatUser.numberId !=
                    //         null) {
                    //       Get.to(() => ChatDetailScreen(
                    //             userFk: Get.find<ChatController>()
                    //                         .singleChatUser
                    //                         .user2Fk !=
                    //                     global.user!.userId
                    //                 ? Get.find<ChatController>()
                    //                     .singleChatUser
                    //                     .user2Fk
                    //                 : Get.find<ChatController>()
                    //                     .singleChatUser
                    //                     .user1Fk,
                    //             userName: Get.find<ChatController>()
                    //                 .singleChatUser
                    //                 .firstName,
                    //             userProfile: Get.find<ChatController>()
                    //                 .singleChatUser
                    //                 .profilePhotoUrl,
                    //             chatFk: Get.find<ChatController>()
                    //                 .singleChatUser
                    //                 .numberId,
                    //             compatibilityPercentage: Get.find<ChatController>()
                    //                 .singleChatUser
                    //                 .compatibilityPercentage,
                    //           ));
                    //     } else {
                    //       global.showOnlyLoaderDialog(Get.context);
                    //       await Get.find<ChatController>()
                    //           .addChat(int.parse(convetedPayLoad['senderId']));
                    //       global.hideLoader();
                    //       if (Get.find<ChatController>().singleChatUser.numberId !=
                    //           null) {
                    //         Get.to(() => ChatDetailScreen(
                    //               userFk: Get.find<ChatController>()
                    //                           .singleChatUser
                    //                           .user2Fk !=
                    //                       global.user!.userId
                    //                   ? Get.find<ChatController>()
                    //                       .singleChatUser
                    //                       .user2Fk
                    //                   : Get.find<ChatController>()
                    //                       .singleChatUser
                    //                       .user1Fk,
                    //               userName: Get.find<ChatController>()
                    //                   .singleChatUser
                    //                   .firstName,
                    //               userProfile: Get.find<ChatController>()
                    //                   .singleChatUser
                    //                   .profilePhotoUrl,
                    //               chatFk: Get.find<ChatController>()
                    //                   .singleChatUser
                    //                   .numberId,
                    //               compatibilityPercentage:
                    //                   Get.find<ChatController>()
                    //                       .singleChatUser
                    //                       .compatibilityPercentage,
                    //             ));
                    //       }
                    //     }
                    //   }
                    // } else {
                    //   // Get.find<NotificationController>().previousPage = Get.currentRoute.split("/")[1];
                    //   Get.to(() => const NotificationScreen());
                    // }

                    // convetedPayLoad['notificationType'] = "1";
                    // convetedPayLoad['senderId'] = "3927";
                    if (convetedPayLoad != {} && convetedPayLoad['notificationType'] != null) {
                      if (convetedPayLoad['notificationType'] == "1") // suppose this for chat redictions
                      {
                        try {
                          if (Get.context != null) {
                            global.showOnlyLoaderDialog(Get.context);
                          }
                          await Get.find<ChatController>()
                              .getChatByUsers(global.user!.userId!, int.parse(convetedPayLoad['senderId']));
                          if (Get.find<ChatController>().singleChatUser.chatId != null) {
                            Get.to(() => ChatDetailScreen(
                                  userFk: Get.find<ChatController>().singleChatUser.user2Fk != global.user!.userId
                                      ? Get.find<ChatController>().singleChatUser.user2Fk
                                      : Get.find<ChatController>().singleChatUser.user1Fk,
                                  userName: Get.find<ChatController>().singleChatUser.firstName,
                                  userProfile: Get.find<ChatController>().singleChatUser.profilePhotoUrl,
                                  chatFk: Get.find<ChatController>().singleChatUser.chatId,
                                  compatibilityPercentage:
                                      Get.find<ChatController>().singleChatUser.compatibilityPercentage,
                                ));
                          } else {
                            if (Get.context != null) {
                              global.showOnlyLoaderDialog(Get.context);
                            }
                            await Get.find<ChatController>().addChat(int.parse(convetedPayLoad['senderId']));
                            if (Get.find<ChatController>().singleChatUser.chatId != null) {
                              Get.to(() => ChatDetailScreen(
                                    userFk: Get.find<ChatController>().singleChatUser.user2Fk != global.user!.userId
                                        ? Get.find<ChatController>().singleChatUser.user2Fk
                                        : Get.find<ChatController>().singleChatUser.user1Fk,
                                    userName: Get.find<ChatController>().singleChatUser.firstName,
                                    userProfile: Get.find<ChatController>().singleChatUser.profilePhotoUrl,
                                    chatFk: Get.find<ChatController>().singleChatUser.chatId,
                                    compatibilityPercentage:
                                        Get.find<ChatController>().singleChatUser.compatibilityPercentage,
                                  ));
                            }
                          }
                        } finally {
                          global.hideLoader();
                        }
                      } else if (convetedPayLoad['notificationType'] == "2") // While user start following to someone
                      {
                        Get.to(() => FollowersFollowingScreen(
                                  name: global.user!.name,
                                  userFK: global.user!.userId!,
                                  selectedTab: 1,
                                ))!
                            .then(
                          (value) async {
                            // global.showOnlyLoaderDialog(context);
                            // await profileController.getGeneralProfileDetail(widget.userFK);
                            // init(); //  this is for update about me,looking for
                            // profileController.clearDataForLazyLoadingForFollwees();
                            // profileController.clearDataForLazyLoadingForFollowers();
                            // await profileController.getFollowers(false, widget.userFK,
                            //     isRequiredAllData: true);
                            // await profileController.getFollowees(false, widget.userFK,
                            //     isRequiredAllData: true);
                            // global.hideLoader();
                          },
                        );
                      } else if (convetedPayLoad['notificationType'] == "3") // for schedule notification
                      {
// here go to the home page
                        int index = global.getPageIndex(HomeScreen);
                        if (index != -1) {
                          Get.find<BottomNavController>().currentIndex = index;
                        }
                        Get.find<HomeController>().isHomeInitLoaded = false;
                        Get.find<HomeController>().update();
                        // bottomNavController.currentIndex = bottomNavController.getPages().where((element) {
                        //   return element.
                        // });
                        // HomeScreen.onTabSwitched();
                        Get.find<BottomNavController>().isBottomBgBlack = false;
                        Get.find<BottomNavController>().update();
                        if (Get.currentRoute.split("/")[1] != "MainBottomScreen") {
                          Get.offAll(() => const MainBottomScreen());
                        } else {
                          if (global.resetPasswordToken != "") {
                            Get.to(() => ForgotChangePasswordScreen(
                                  token: global.resetPasswordToken,
                                ));
                            global.resetPasswordToken = "";
                          }
                        }
                      } else if (convetedPayLoad['notificationType'] == "4") // for add match notification
                      {
                        try {
                          if (convetedPayLoad['matchUserId'] != null && convetedPayLoad['matchUserName'] != null) {
                            int matchUserId = int.parse(convetedPayLoad['matchUserId']);
                            String matchUserName = convetedPayLoad['matchUserName'];

                            // Call add match API
                            await Get.find<MatchController>().addMatch(matchUserId, matchUserName, isFreshOne: true);

                            // Navigate to matches screen to show the updated list
                            int index = global.getPageIndex(HomeScreen);
                            if (index != -1) {
                              Get.find<BottomNavController>().currentIndex = index;
                            }
                            Get.find<BottomNavController>().isBottomBgBlack = false;
                            Get.find<BottomNavController>().update();
                            if (Get.currentRoute.split("/")[1] != "MainBottomScreen") {
                              Get.offAll(() => const MainBottomScreen());
                            } else {
                              if (global.resetPasswordToken != "") {
                                Get.to(() => ForgotChangePasswordScreen(
                                      token: global.resetPasswordToken,
                                    ));
                                global.resetPasswordToken = "";
                              }
                            }
                          }
                        } catch (e) {
                          print("Error handling add match notification from splash: $e");
                          global.hideLoader();
                        }
                      }
                    } else {
                      Get.find<NotificationController>().previousPage = Get.currentRoute.split("/")[1];
                      Get.to(() => const NotificationScreen());
                    }
                    // Get.to(() => const NotificationScreen());
                  } else {
                    Get.find<NotificationController>().getUnReadNotificationCount();
                    // Get.to(() => const HomeScreen());
                    Get.find<BottomNavController>().isBottomBgBlack = false;
                    Get.find<BottomNavController>().update();
                    print("isBottomBgBlack value : " + Get.find<BottomNavController>().isBottomBgBlack.toString());
                    if (global.resetPasswordToken != "") {
                      Get.to(() => ForgotChangePasswordScreen(
                            token: global.resetPasswordToken,
                          ));
                      global.resetPasswordToken = "";
                    } else {
                      Get.to(() => const MainBottomScreen());
                    }
                  }
                } else {
                  if (global.resetPasswordToken != "") {
                    Get.to(() => ForgotChangePasswordScreen(
                          token: global.resetPasswordToken,
                        ));
                    global.resetPasswordToken = "";
                  } else {
                    Get.to(() => const LoginScreen());
                  }
                }
                // Get.toNamed("/login");
              });
              // } else {
              //   Get.to(() => const LoginScreen());
            }
          });
        } else {
          global.showSnackBar(Text("No internet connection"), false);
        }
      });
    } catch (e) {
      print("Exception - splash_screen.dart - _init():$e");
    }
  }
}
