//packages
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/account_info_controller.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/home_controller.dart';
import 'package:onneai_app/controllers/in_app_purchase_controller2.dart';
import 'package:onneai_app/controllers/inapp_purchase_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/controllers/manage_user_controller.dart';
import 'package:onneai_app/controllers/meet_controller.dart';
import 'package:onneai_app/controllers/network_controller.dart';
import 'package:onneai_app/controllers/notification_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/controllers/report_controller.dart';
import 'package:onneai_app/controllers/search_controller.dart';
import 'package:onneai_app/controllers/splash_controller.dart';

import '../controllers/match_controller.dart';

class NetworkBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplashController>(
      () => SplashController(),
      fenix: true,
    );
    Get.lazyPut<LoginController>(
      () => LoginController(),
      fenix: true,
    );
    Get.lazyPut<ColorController>(
      () => ColorController(),
      fenix: true,
    );
    Get.lazyPut<LifeCycleController>(
      () => LifeCycleController(),
      fenix: true,
    );
    Get.put<HomeController>(
      HomeController(),
      permanent: true,
    );
    Get.put<MatchController>(
      MatchController(),
      permanent: true,
    );
    Get.lazyPut<ChatController>(
      () => ChatController(),
      fenix: true,
    );
    // Get.lazyPut<BottomNavController>(
    //   () => BottomNavController(),
    //   // fenix: true,
    // );
    Get.put<BottomNavController>(
      BottomNavController(),
      permanent: true,
    );
    Get.lazyPut<NetworkController>(
      () => NetworkController(),
      fenix: true,
    );
    Get.put<MeetController>(
      MeetController(),
      permanent: true,
    );
    Get.lazyPut<ProfileController>(
      () => ProfileController(),
      fenix: true,
    );
    Get.lazyPut<ManageUserController>(
      () => ManageUserController(),
      fenix: true,
    );
    Get.lazyPut<AccountInfoController>(
      () => AccountInfoController(),
      fenix: true,
    );
    Get.lazyPut<SearchUserController>(
      () => SearchUserController(),
      fenix: true,
    );
    Get.lazyPut<NotificationController>(
      () => NotificationController(),
      fenix: true,
    );
    Get.lazyPut<InAppPurchaseController>(
      () => InAppPurchaseController(),
      fenix: true,
    );
    Get.lazyPut<ReportController>(
      () => ReportController(),
      fenix: true,
    );
    Get.lazyPut<InAppPurchaseController2>(
      () => InAppPurchaseController2(),
      fenix: true,
    );
  }
}
