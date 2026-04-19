//flutter
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/screens/chat_list_screen.dart';
import 'package:onneai_app/screens/home_screen.dart';
import 'package:onneai_app/screens/login_screen.dart';
import 'package:onneai_app/screens/match_screen.dart';
import 'package:onneai_app/screens/meet_screen.dart';
import 'package:onneai_app/screens/profile_screen.dart';
import 'package:onneai_app/utils/global.dart' as global;

class BottomNavController extends GetxController {
  SplashController splashController = Get.find<SplashController>();
  @override
  void onInit() async {
    super.onInit();
  }

  List<Widget> getPages() {
    try {
      List<Widget> pages = [];
      if (splashController.assetData.statusBar.contains('ONNI_NOW')) {
        pages.add(HomeScreen());
      }
      if (splashController.assetData.statusBar.contains('ONNI_MATCH')) {
        pages.add(MatchScreen());
      }
      if (splashController.assetData.statusBar.contains('ONNI_MEET')) {
        pages.add(MeetScreen());
      }
      if (splashController.assetData.statusBar.contains('CHAT')) {
        pages.add(ChatListScreen());
      }
      if (splashController.assetData.statusBar.contains('USER_PROFILE')) {
        pages.add(ProfileScreen(
          name: global.user!.name,
          isForAnotherUser: false,
          userFK: global.user!.userId!,
        ));
      }
      // for (var i = 0; i < splashController.assetData.statusBar.length; i++) {
      //   if (splashController.assetData.statusBar[i] == "ONNI_NOW") {
      //     pages.add(HomeScreen());
      //   }
      //   if (splashController.assetData.statusBar[i] == "ONNI_MATCH") {
      //     pages.add(MatchScreen());
      //   }
      //   if (splashController.assetData.statusBar[i] == "ONNI_MEET") {
      //     pages.add(MeetScreen());
      //   }
      //   if (splashController.assetData.statusBar[i] == "CHAT") {
      //     pages.add(ChatListScreen());
      //   }
      //   if (splashController.assetData.statusBar[i] == "USER_PROFILE") {
      //     pages.add(ProfileScreen(
      //       name: global.user!.name,
      //       isForAnotherUser: false,
      //       userFK: global.user!.userId!,
      //     ));
      //   }
      // }
      return pages;
    } catch (e) {
      print("Error in getPages() : " + e.toString());
      return [];
    }
  }

  bool isBottomBgBlack = false;
  int currentIndex = 0;
}
