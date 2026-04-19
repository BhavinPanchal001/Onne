import 'package:flutter/material.dart';
// import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';

class LifeCycleController extends FullLifeCycleController with FullLifeCycleMixin {
  @override
  void onDetached() {
    // TODO: implement onDetached
  }

  @override
  void onHidden() {
    // TODO: implement onHidden
  }

  @override
  void onInactive() {
    // TODO: implement onInactive
  }

  @override
  void onPaused() {
    // TODO: implement onPaused
  }

  @override
  void onResumed() async {
    // TODO: implement onResumed
    // final service = FlutterBackgroundService();
    // bool isServiceRunning = await service.isRunning();
    // final permission = await Geolocator.checkPermission();
    // if ((permission == LocationPermission.denied || permission == LocationPermission.whileInUse) &&
    //     isServiceRunning) {
    //   await Geolocator.requestPermission();
    // }
    // Get.find<ColorController>().isDarkMode = (WidgetsBinding.instance.window.platformBrightness) == Brightness.dark;
    // if (Get.find<ColorController>().isDarkMode!) {
    //   Get.find<BottomNavController>().isBottomBgBlack = false;
    // } else {
    //   if (Get.currentRoute.split("/")[1] != "HomeScreen" && Get.currentRoute.split("/")[1] != "CompatibilityScreen") {
    //     Get.find<BottomNavController>().isBottomBgBlack = true;
    //   } else {
    //     Get.find<BottomNavController>().isBottomBgBlack = false;
    //   }
    // }
    // Get.find<BottomNavController>().update();
    // Get.find<ColorController>().update();
    // print("Current page" + Get.currentRoute);
  }
}
