// // ignore_for_file: file_names

// import 'dart:async';
// import 'dart:convert';
// import 'dart:developer';
// import 'dart:ui';

// import 'package:flutter/material.dart';
// import 'package:flutter_background_service/flutter_background_service.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:flutter_background_service/flutter_background_service.dart';
// import 'package:get/get.dart';
// import 'package:onneai_app/controllers/splash_controller.dart';
// import 'package:onneai_app/utils/global.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class BackgroundHelper {
//   SplashController splashController = Get.put(SplashController());
//   static Future<void> initializeService() async {
//     try {
//       final service = FlutterBackgroundService();
//       await service.configure(
//         androidConfiguration: AndroidConfiguration(
//           onStart: onStart,
//           autoStart: false,
//           isForegroundMode: true,
//         ),
//         iosConfiguration: IosConfiguration(
//             autoStart: false, onForeground: onStart, onBackground: onIosBackground),
//       );
//       // service.startService();
//     } catch (e) {
//       log("Excpetion - BackgroundHelper.dart - initializeService():" + e.toString());
//     }
//   }

//   static double calculateDistance(
//       double startLatitude, double startLongitude, double endLatitude, double endLongitude) {
//     // Returns the distance in meters
//     double distanceInMeters =
//         Geolocator.distanceBetween(startLatitude, startLongitude, endLatitude, endLongitude);

//     // Convert meters to kilometers if needed
//     double distanceInKm = distanceInMeters / 1000;

//     return distanceInKm;
//   }

//   static bool onIosBackground(ServiceInstance? service) {
//     try {
//       WidgetsFlutterBinding.ensureInitialized();
//       return true;
//     } catch (e) {
//       log("Excpetion - BackgroundHelper.dart - onIosBackground():" + e.toString());
//       return false;
//     }
//   }

//   @pragma('vm:entry-point')
//   static void onStart(ServiceInstance service) async {
//     print("Background service is now started");
//     DartPluginRegistrant.ensureInitialized();
//     service.on('stopService').listen((event) {
//       service.stopSelf();
//       print("background process is now stopped");
//     });
//     Timer.periodic(Duration(seconds: 15), (timer) async {
//       Position? position;

//       SharedPreferences prefs = await SharedPreferences.getInstance();
//       try {
//         position = await Geolocator.getCurrentPosition(
//           desiredAccuracy: LocationAccuracy.high,
//         );
//       } catch (e) {
//         print("Location permission is denied");
//       }
//       print("Location: from timer ${position.toString()}");
//       // GeoFenceHelper().updateGeoFence();
//       if (position != null) {
//         print("Current location : " + position.toString());
//         Get.put(SplashController()).updateCurrentLocation(position.latitude, position.longitude);
//       }
//       // Here, you can send the location data to your server or use it
//     });
//   }

//   static void stopService() {
//     try {
//       final service = FlutterBackgroundService();
//       service.invoke("stopService");
//     } catch (e) {
//       log("Excpetion - BackgroundHelper.dart - stopService():" + e.toString());
//     }
//   }
// }
