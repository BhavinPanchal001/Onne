import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/inapp_purchase_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/screens/chat_list_screen.dart';
import 'package:onneai_app/screens/home_screen.dart';
import 'package:onneai_app/screens/match_screen.dart';
import 'package:onneai_app/screens/meet_screen.dart';
import 'package:onneai_app/screens/profile_screen.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:showcaseview/showcaseview.dart';

// ignore: must_be_immutable
class MainBottomScreen extends StatefulWidget {
  // MainBottomScreen({super.key, a, o}) : super(a: a, o: o, r: 'MainBottomScreen');
  const MainBottomScreen({super.key});

  @override
  State<MainBottomScreen> createState() => _MainBottomScreenState();
}

class _MainBottomScreenState extends State<MainBottomScreen> {
  final GlobalKey<ShowCaseWidgetState> _showcaseKey =
      GlobalKey<ShowCaseWidgetState>();
  int _currentIndex = 0;
  InAppPurchaseController inAppPurchaseController =
      Get.put(InAppPurchaseController());
  SplashController splashController = Get.put(SplashController());
  LifeCycleController lifeCycleController = Get.put(LifeCycleController());
  BottomNavController bottomNavController = Get.find<BottomNavController>();
  bool? showTutorial = true;

  @override
  void initState() {
    bool? isTutorialShown = global.sp!.getBool('isTutorialShown');
    if (isTutorialShown == null) {
      global.sp!.setBool('isTutorialShown', true);
    } else {
      showTutorial = false;
    }
    super.initState();
  }

  final List<Widget> _pages = [
    HomeScreen(),
    MatchScreen(),
    MeetScreen(), // Profile screen with nested navigation
    ChatListScreen(),
    ProfileScreen(
      name: global.user!.name,
      isForAnotherUser: false,
      userFK: global.user!.userId!,
    )
  ];

  @override
  Widget build(BuildContext context) {
    return ShowCaseWidget(
      builder: (context) => GetBuilder<BottomNavController>(builder: (c) {
        return Scaffold(
          backgroundColor: bottomNavController.currentIndex == 0
              ? theme.secondaryBlueColor
              : Theme.of(context).primaryColorLight,
          // body: GetBuilder<BottomNavController>(builder: (c) {
          //   return IndexedStack(
          //     index: bottomNavController.currentIndex,
          //     children: _pages,
          //   );
          // }),
          body: splashController.assetData.statusBar.isNotEmpty
              ? bottomNavController
                  .getPages()
                  .elementAt(bottomNavController.currentIndex)
              : HomeScreen(),
          // body: _pages.elementAt(bottomNavController.currentIndex),
          bottomNavigationBar: GetBuilder<BottomNavController>(builder: (c) {
            return BottomNavScreen(
                currentIndex: bottomNavController.currentIndex,
                showcaseKey: showTutorial == true ? _showcaseKey : null);
          }),
          // floatingActionButton: FloatingActionButton(
          //   onPressed: navigateToProfileDetail,
          //   child: Icon(Icons.account_circle),
          // ),
        );
      }),
    );
  }
}
