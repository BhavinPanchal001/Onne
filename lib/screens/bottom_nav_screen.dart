import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/home_controller.dart';
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/screens/chat_list_screen.dart';
import 'package:onneai_app/screens/home_screen.dart';
import 'package:onneai_app/screens/main_bottom_screen.dart';
import 'package:onneai_app/screens/match_screen.dart';
import 'package:onneai_app/screens/meet_screen.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/screens/profile_screen.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:showcaseview/showcaseview.dart';

class BottomNavScreen extends StatefulWidget {
  final int currentIndex;
  // 1. Make the key optional and nullable
  final GlobalKey<ShowCaseWidgetState>? showcaseKey;

  BottomNavScreen({required this.currentIndex, this.showcaseKey}); // 2. Accept the key in the constructor
  @override
  _BottomNavScreenState createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends State<BottomNavScreen> {
  // === 1. DEFINE ALL KEYS AND CONTROLLERS ===
  final GlobalKey _homeKey = GlobalKey();
  final GlobalKey _matchKey = GlobalKey();
  final GlobalKey _meetKey = GlobalKey();
  final GlobalKey _chatKey = GlobalKey();
  final GlobalKey _profileKey = GlobalKey();

  // Controller instances
  final SplashController splashController = Get.find<SplashController>();
  final BottomNavController bottomNavController = Get.find<BottomNavController>();
  ChatController chatController = Get.put(ChatController());
  final ColorController colorController = Get.find<ColorController>(); // Assuming you have this

  // === 2. CACHING VARIABLES for the widget list and keys ===
  List<Widget> _bottomNavWidgets = [];
  List<GlobalKey> _activeShowcaseKeys = [];

  @override
  void initState() {
    super.initState();
    // Build the navigation bar structure ONCE and cache it.
    _buildAndCacheBottomNavItems();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      bottomNavController.currentIndex = widget.currentIndex;
      // Condition to start the tutorial
      String currentRoute = Get.currentRoute;
      List<String> routeParts = currentRoute.isNotEmpty ? currentRoute.split("/") : [];
      String routeName = routeParts.length > 1 ? routeParts[1] : "";

      if (bottomNavController.currentIndex == 0 &&
          (routeName == "MainBottomScreen" || routeName.isEmpty) &&
          global.user != null &&
          global.sp?.getString("currentUser") != null) {
        bottomNavController.isBottomBgBlack = false;
        bottomNavController.update();
        _startTutorial();
      }
    });
  }

  void _startTutorial() {
    // 1. ADD THIS GUARD CLAUSE AT THE TOP
    // If the key wasn't provided, do nothing and exit immediately.
    if (widget.showcaseKey == null) {
      return;
    }

    // 2. ADD AUTHENTICATION CHECK
    // Check if user is still authenticated before showing tutorial
    if (global.user == null || global.sp?.getString("currentUser") == null) {
      print("Tutorial cancelled: User not authenticated");
      return;
    }

    // Add logic here to check if the tutorial has been shown before
    // e.g., using SharedPreferences
    bool shouldShowTutorial = true;

    if (shouldShowTutorial && _activeShowcaseKeys.isNotEmpty) {
      // The context here is now valid and will find the ShowCaseWidget ancestor
      ShowCaseWidget.of(context).startShowCase(_activeShowcaseKeys);
      // widget.showcaseKey!.currentState?.startShowCase(_activeShowcaseKeys);
    }
  }

  // === 3. BUILDER FUNCTION (RUNS ONLY ONCE) ===
  void _buildAndCacheBottomNavItems() {
    List<Widget> widgetList = [];
    List<GlobalKey> keyList = [];

    try {
      if (splashController.assetData.statusBar.contains('ONNI_NOW')) {
        keyList.add(_homeKey);
        widgetList.add(_buildNavItem(
            showcaseKey: widget.showcaseKey,
            stepIndex: 0,
            totalSteps: 5,
            title: "Home",
            key: _homeKey,
            description: "Your main hub, explore today’s fortune cards and your birth.",
            onTap: () {
              try {
                int index = global.getPageIndex(HomeScreen);
                if (index != -1) bottomNavController.currentIndex = index;
                Get.find<HomeController>().isHomeInitLoaded = false;
                Get.find<HomeController>().update();
                bottomNavController.isBottomBgBlack = false;
                bottomNavController.update();
              } catch (e) {
                print("Error in Home navigation: $e");
              }
              try {
                List<String> routeParts = Get.currentRoute.split("/");
                if (routeParts.length > 1 && routeParts[1] != "MainBottomScreen") {
                  Get.offAll(() => const MainBottomScreen());
                }
              } catch (e) {
                print("Error in route navigation: $e");
                Get.offAll(() => const MainBottomScreen());
              }
            },
            screenType: HomeScreen,
            activeIcon: bottomNavController.currentIndex == global.getPageIndex(HomeScreen)
                ? bottomNavController.isBottomBgBlack
                    ? "assets/images/homeBlack.png"
                    : "assets/images/homeWhite.png"
                : bottomNavController.isBottomBgBlack
                    ? 'assets/images/homeWhite.png'
                    : 'assets/images/homeBlack.png'));
      }

      if (splashController.assetData.statusBar.contains('ONNI_MATCH')) {
        keyList.add(_matchKey);
        widgetList.add(_buildNavItem(
          showcaseKey: widget.showcaseKey,
          stepIndex: 1,
          totalSteps: 5,
          title: "Match",
          key: _matchKey,
          description: "Discover compatible matches tailored to your astrological insights.",
          onTap: () {
            try {
              int index = global.getPageIndex(MatchScreen);
              if (index != -1) bottomNavController.currentIndex = index;
              bottomNavController.isBottomBgBlack = !colorController.isDarkMode!;
              bottomNavController.update();

              String currentRoute = Get.currentRoute;
              List<String> routeParts = currentRoute.isNotEmpty ? currentRoute.split("/") : [];
              String routeName = routeParts.length > 1 ? routeParts[1] : "";

              if (currentRoute.isNotEmpty && routeName.isNotEmpty && routeName != "MainBottomScreen") {
                Get.offAll(() => const MainBottomScreen());
              }
            } catch (e) {
              print("Error in Match navigation: $e");
              Get.offAll(() => const MainBottomScreen());
            }
          },
          screenType: MatchScreen,
          activeIcon: bottomNavController.currentIndex == global.getPageIndex(MatchScreen)
              ? bottomNavController.isBottomBgBlack
                  ? "assets/images/matchBlack.png"
                  : "assets/images/matchWhite.png"
              : bottomNavController.isBottomBgBlack
                  ? 'assets/images/matchWhite.png'
                  : 'assets/images/matchBlack.png',
        ));
      }

      if (splashController.assetData.statusBar.contains('ONNI_MEET')) {
        keyList.add(_meetKey);
        widgetList.add(_buildNavItem(
          showcaseKey: widget.showcaseKey,
          stepIndex: 2,
          totalSteps: 5,
          title: "Meet",
          key: _meetKey,
          description: "Connect with new people based on your astrological compatibility.",
          onTap: () {
            try {
              int index = global.getPageIndex(MeetScreen);
              if (index != -1) bottomNavController.currentIndex = index;
              bottomNavController.isBottomBgBlack = !colorController.isDarkMode!;
              bottomNavController.update();

              String currentRoute = Get.currentRoute;
              List<String> routeParts = currentRoute.isNotEmpty ? currentRoute.split("/") : [];
              String routeName = routeParts.length > 1 ? routeParts[1] : "";

              if (routeName.isNotEmpty && routeName != "MainBottomScreen") {
                Get.offAll(() => const MainBottomScreen());
              } else if (routeName.isEmpty) {
                // Handle case where route is empty - likely means we're already on MainBottomScreen
                // or navigation hasn't been set up with named routes
                print("Current route is empty, assuming we're on MainBottomScreen");
              }
            } catch (e) {
              print("Error in Meet navigation: $e");
              Get.offAll(() => const MainBottomScreen());
            }
          },
          screenType: MeetScreen,
          activeIcon: bottomNavController.currentIndex == 2
              ? bottomNavController.isBottomBgBlack
                  ? "assets/images/meetBlack.png"
                  : "assets/images/meetWhite.png"
              : bottomNavController.isBottomBgBlack
                  ? 'assets/images/meetWhite.png'
                  : 'assets/images/meetBlack.png',
        ));
      }

      if (splashController.assetData.statusBar.contains('CHAT')) {
        keyList.add(_chatKey);
        widgetList.add(_buildNavItem(
          showcaseKey: widget.showcaseKey,
          stepIndex: 3,
          totalSteps: 5,
          title: "Chat",
          key: _chatKey,
          description: "Start chatting with your matches to build deeper connections.",
          onTap: () {
            int index = global.getPageIndex(ChatListScreen);
            if (index != -1) bottomNavController.currentIndex = index;
            bottomNavController.isBottomBgBlack = !colorController.isDarkMode!;
            bottomNavController.update();
            if (Get.currentRoute.split("/")[1] != "MainBottomScreen") Get.offAll(() => const MainBottomScreen());
          },
          screenType: ChatListScreen,
          activeIcon: bottomNavController.currentIndex == global.getPageIndex(ChatListScreen)
              ? bottomNavController.isBottomBgBlack
                  ? "assets/images/chatBlack.png"
                  : "assets/images/chatWhite.png"
              : bottomNavController.isBottomBgBlack
                  ? 'assets/images/chatWhite.png'
                  : 'assets/images/chatBlack.png',
        ));
      }

      if (splashController.assetData.statusBar.contains('USER_PROFILE')) {
        keyList.add(_profileKey);
        widgetList.add(_buildNavItem(
          showcaseKey: widget.showcaseKey,
          stepIndex: 4,
          totalSteps: 5,
          title: "Profile",
          key: _profileKey,
          description: "View and personalize your profile, preferences, and astrological details.",
          onTap: () {
            int index = global.getPageIndex(ProfileScreen);
            if (index != -1) bottomNavController.currentIndex = index;
            bottomNavController.isBottomBgBlack = !colorController.isDarkMode!;
            bottomNavController.update();
            if (Get.currentRoute.split("/")[1] != "MainBottomScreen") Get.offAll(() => const MainBottomScreen());
          },
          screenType: ProfileScreen,
          activeIcon: bottomNavController.currentIndex == global.getPageIndex(ProfileScreen)
              ? bottomNavController.isBottomBgBlack
                  ? "assets/images/profileBlack.png"
                  : "assets/images/profileWhite.png"
              : bottomNavController.isBottomBgBlack
                  ? 'assets/images/profileWhite.png'
                  : 'assets/images/profileBlack.png',
          isProfile: true,
        ));
      }
    } catch (e) {
      print("Exception - bottomNavigation.dart - _buildAndCacheBottomNavItems(): $e");
    }

    // Update the state variables with the built lists. No setState needed in initState.
    _bottomNavWidgets = widgetList;
    _activeShowcaseKeys = keyList;
  }

  // Helper function to reduce code duplication
  // Widget _buildNavItem({
  //   required GlobalKey key,
  //   required String description,
  //   required VoidCallback onTap,
  //   required Type screenType,
  //   required String activeIcon,
  //   required String inactiveIconBlack,
  //   required String inactiveIconWhite,
  //   bool isProfile = false,
  // }) {
  //   return Expanded(
  //     child: Showcase(
  //       key: key,
  //       description: description,
  //       tooltipBackgroundColor: Colors.white,
  //       textColor: Colors.black,
  //       titleTextStyle: TextStyle(
  //         fontWeight: FontWeight.bold,
  //         fontSize: 16,
  //         color: Colors.black,
  //       ),
  //       descTextStyle: TextStyle(
  //         fontSize: 14,
  //         color: Colors.black87,
  //       ),
  //       showArrow: true,
  //       targetShapeBorder: CircleBorder(),
  //       child: InkWell(
  //         onTap: onTap,
  //         child: GetBuilder<BottomNavController>(
  //           // Tightly scoped GetBuilder
  //           builder: (controller) {
  //             bool isSelected = controller.currentIndex == global.getPageIndex(screenType);
  //             String iconAsset;

  //             if (isSelected) {
  //               iconAsset = activeIcon;
  //             } else {
  //               iconAsset = controller.isBottomBgBlack ? inactiveIconWhite : inactiveIconBlack;
  //             }

  //             return Container(
  //               height: 35,
  //               decoration: BoxDecoration(
  //                 shape: BoxShape.circle,
  //                 color: isSelected ? (controller.isBottomBgBlack ? Colors.white : theme.secondaryBlueColor) : null,
  //               ),
  //               child: Center(
  //                 child: Image.asset(
  //                   iconAsset,
  //                   height: isProfile ? 25 : 20,
  //                   width: isProfile ? 25 : 20,
  //                 ),
  //               ),
  //             );
  //           },
  //         ),
  //       ),
  //     ),
  //   );
  // }

  // Widget _buildNavItem({
  //   required GlobalKey key,
  //   required String title,
  //   required String description,
  //   required VoidCallback onTap,
  //   required Type screenType,
  //   required String activeIcon,
  //   required String inactiveIconBlack,
  //   required String inactiveIconWhite,
  //   bool isProfile = false,
  // }) {
  //   return Expanded(
  //     child: Showcase.withWidget(
  //       key: key,
  //       targetShapeBorder: const CircleBorder(),
  //       height: 140, // adjust to fit your design
  //       width: 220,
  //       container: Container(
  //         color: Colors.white,
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Text(
  //               title,
  //               style: const TextStyle(
  //                 fontWeight: FontWeight.bold,
  //                 fontSize: 16,
  //                 color: Colors.black,
  //               ),
  //             ),
  //             const SizedBox(height: 8),
  //             Text(
  //               description,
  //               style: const TextStyle(fontSize: 14, color: Colors.black87),
  //               textAlign: TextAlign.center,
  //             ),
  //             const SizedBox(height: 12),
  //             if (isProfile) // only show "Done" button on last step
  //               ElevatedButton(
  //                 onPressed: () {
  //                   ShowCaseWidget.of(key.currentContext!).dismiss();
  //                 },
  //                 child: const Text("Done"),
  //               ),
  //           ],
  //         ),
  //       ),
  //       child: InkWell(
  //         onTap: onTap,
  //         child: GetBuilder<BottomNavController>(
  //           builder: (controller) {
  //             bool isSelected = controller.currentIndex == global.getPageIndex(screenType);
  //             String iconAsset =
  //                 isSelected ? activeIcon : (controller.isBottomBgBlack ? inactiveIconWhite : inactiveIconBlack);

  //             return Container(
  //               height: 35,
  //               decoration: BoxDecoration(
  //                 shape: BoxShape.circle,
  //                 color: isSelected ? (controller.isBottomBgBlack ? Colors.white : theme.secondaryBlueColor) : null,
  //               ),
  //               child: Center(
  //                 child: Image.asset(
  //                   iconAsset,
  //                   height: isProfile ? 25 : 20,
  //                   width: isProfile ? 25 : 20,
  //                 ),
  //               ),
  //             );
  //           },
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Alignment _getArrowAlignment(int stepIndex, int totalSteps) {
    // stepIndex goes from 0 to totalSteps-1
    double fraction = (stepIndex / (totalSteps - 1)) * 2 - 1;
    return Alignment(fraction, 0);
  }

  Widget _buildNavItem({
    GlobalKey<ShowCaseWidgetState>? showcaseKey,
    required GlobalKey key,
    required String title,
    required String description,
    required VoidCallback onTap,
    required Type screenType,
    required String activeIcon,
    bool isProfile = false, // last step
    required int stepIndex,
    required int totalSteps,
  }) {
    // 2. First, build the core interactive widget (the icon button)
    Widget navItemCore = InkWell(
      onTap: onTap,
      child: GetBuilder<BottomNavController>(
        builder: (c) {
          return Container(
            key: UniqueKey(),
            height: 35,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: bottomNavController.currentIndex == global.getPageIndex(screenType)
                  ? (bottomNavController.isBottomBgBlack ? Colors.white : theme.secondaryBlueColor)
                  : null,
            ),
            child: Center(
              child: Image.asset(
                // iconAsset,
                // bottomNavController.currentIndex == global.getPageIndex(screenType)
                //     ? activeIcon
                //     : (bottomNavController.isBottomBgBlack ? inactiveIconWhite : inactiveIconBlack),
                // activeIcon,
                screenType == HomeScreen
                    ? bottomNavController.currentIndex == global.getPageIndex(HomeScreen)
                        ? bottomNavController.isBottomBgBlack
                            ? "assets/images/homeBlack.png"
                            : "assets/images/homeWhite.png"
                        : bottomNavController.isBottomBgBlack
                            ? 'assets/images/homeWhite.png'
                            : 'assets/images/homeBlack.png'
                    : screenType == MatchScreen
                        ? bottomNavController.currentIndex == global.getPageIndex(MatchScreen)
                            ? bottomNavController.isBottomBgBlack
                                ? "assets/images/matchBlack.png"
                                : "assets/images/matchWhite.png"
                            : bottomNavController.isBottomBgBlack
                                ? 'assets/images/matchWhite.png'
                                : 'assets/images/matchBlack.png'
                        : screenType == MeetScreen
                            ? bottomNavController.currentIndex == global.getPageIndex(MeetScreen)
                                ? bottomNavController.isBottomBgBlack
                                    ? "assets/images/meetBlack.png"
                                    : "assets/images/meetWhite.png"
                                : bottomNavController.isBottomBgBlack
                                    ? 'assets/images/meetWhite.png'
                                    : 'assets/images/meetBlack.png'
                            : screenType == ChatListScreen
                                ? bottomNavController.currentIndex == global.getPageIndex(ChatListScreen)
                                    ? bottomNavController.isBottomBgBlack
                                        ? "assets/images/chatBlack.png"
                                        : "assets/images/chatWhite.png"
                                    : bottomNavController.isBottomBgBlack
                                        ? 'assets/images/chatWhite.png'
                                        : 'assets/images/chatBlack.png'
                                : bottomNavController.currentIndex == global.getPageIndex(ProfileScreen)
                                    ? bottomNavController.isBottomBgBlack
                                        ? "assets/images/profileBlack.png"
                                        : "assets/images/profileWhite.png"
                                    : bottomNavController.isBottomBgBlack
                                        ? 'assets/images/profileWhite.png'
                                        : 'assets/images/profileBlack.png',
                height: isProfile ? 25 : 20,
                width: isProfile ? 25 : 20,
              ),
            ),
          );
        },
      ),
    );

    // 3. Conditionally wrap the core widget with Showcase functionality
    Widget finalNavItem;
    if (showcaseKey != null) {
      // If the key exists, wrap with Showcase.
      finalNavItem = Showcase.withWidget(
        height: 190,
        width: Get.width - 30,
        targetPadding: EdgeInsets.only(top: 12, bottom: 12, left: 0, right: 0),
        targetBorderRadius: BorderRadius.circular(1000),
        key: key,
        container: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Tooltip card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title + Close
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          ShowCaseWidget.of(key.currentContext!).dismiss();
                        },
                        child: const Icon(Icons.close, size: 20, color: Colors.black54),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Description
                  Text(
                    description,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),

                  const SizedBox(height: 16),

                  // Progress + Next button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(
                          totalSteps,
                          (index) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: index == stepIndex ? theme.getCurrentAppColor() : Colors.grey.shade300,
                            ),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          if (isProfile) {
                            ShowCaseWidget.of(key.currentContext!).dismiss();
                          } else {
                            ShowCaseWidget.of(key.currentContext!).next();
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.getCurrentAppColor(),
                          ),
                          child: const Icon(Icons.arrow_forward, color: Colors.white),
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),

            // 🔽 Down arrow
            // Align(
            //   alignment: _getArrowAlignment(stepIndex, totalSteps),
            //   child: ClipPath(
            //     clipper: _TriangleClipper(),
            //     child: Container(
            //       color: Colors.white,
            //       height: 12,
            //       width: 20,
            //     ),
            //   ),
            // ),
          ],
        ),

        child: navItemCore, // The child is the InkWell we just built
      );
    } else {
      // If the key is null, use the core widget directly.
      finalNavItem = navItemCore;
    }

    return Expanded(child: finalNavItem
        //         Center(
        //   child: Showcase.withWidget(
        //     targetPadding: EdgeInsets.only(top: 12, bottom: 12, left: 0, right: 0),
        //     targetBorderRadius: BorderRadius.circular(1000),
        //     key: key,
        //     // targetShapeBorder: const CircleBorder(), // ensures circular focus
        //     // radius: BorderRadius.circular(100),      // smooth circle
        //     height: 190,
        //     width: Get.width - 30,
        //     container: Column(
        //       mainAxisSize: MainAxisSize.min,
        //       children: [
        //         // Tooltip card
        //         Container(
        //           padding: const EdgeInsets.all(16),
        //           decoration: BoxDecoration(
        //             color: Colors.white,
        //             borderRadius: BorderRadius.circular(12),
        //             boxShadow: [
        //               BoxShadow(
        //                 color: Colors.black.withOpacity(0.1),
        //                 blurRadius: 8,
        //                 offset: const Offset(0, 4),
        //               ),
        //             ],
        //           ),
        //           child: Column(
        //             crossAxisAlignment: CrossAxisAlignment.start,
        //             mainAxisSize: MainAxisSize.min,
        //             children: [
        //               // Title + Close
        //               Row(
        //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //                 children: [
        //                   Text(
        //                     title,
        //                     style: const TextStyle(
        //                       fontWeight: FontWeight.bold,
        //                       fontSize: 16,
        //                       color: Colors.black,
        //                     ),
        //                   ),
        //                   GestureDetector(
        //                     onTap: () {
        //                       ShowCaseWidget.of(key.currentContext!).dismiss();
        //                     },
        //                     child: const Icon(Icons.close, size: 20, color: Colors.black54),
        //                   ),
        //                 ],
        //               ),
        //               const SizedBox(height: 8),

        //               // Description
        //               Text(
        //                 description,
        //                 style: const TextStyle(fontSize: 14, color: Colors.black87),
        //               ),

        //               const SizedBox(height: 16),

        //               // Progress + Next button
        //               Row(
        //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //                 children: [
        //                   Row(
        //                     children: List.generate(
        //                       totalSteps,
        //                       (index) => Container(
        //                         margin: const EdgeInsets.symmetric(horizontal: 3),
        //                         width: 8,
        //                         height: 8,
        //                         decoration: BoxDecoration(
        //                           shape: BoxShape.circle,
        //                           color: index == stepIndex ? Colors.teal : Colors.grey.shade300,
        //                         ),
        //                       ),
        //                     ),
        //                   ),
        //                   InkWell(
        //                     onTap: () {
        //                       if (isProfile) {
        //                         ShowCaseWidget.of(key.currentContext!).dismiss();
        //                       } else {
        //                         ShowCaseWidget.of(key.currentContext!).next();
        //                       }
        //                     },
        //                     child: Container(
        //                       padding: const EdgeInsets.all(6),
        //                       decoration: const BoxDecoration(
        //                         shape: BoxShape.circle,
        //                         color: Colors.teal,
        //                       ),
        //                       child: const Icon(Icons.arrow_forward, color: Colors.white),
        //                     ),
        //                   )
        //                 ],
        //               ),
        //             ],
        //           ),
        //         ),

        //         // 🔽 Down arrow
        //         // Align(
        //         //   alignment: _getArrowAlignment(stepIndex, totalSteps),
        //         //   child: ClipPath(
        //         //     clipper: _TriangleClipper(),
        //         //     child: Container(
        //         //       color: Colors.white,
        //         //       height: 12,
        //         //       width: 20,
        //         //     ),
        //         //   ),
        //         // ),
        //       ],
        //     ),

        //     // Child widget (the nav item)
        //     child: InkWell(
        //       onTap: onTap,
        //       child: GetBuilder<BottomNavController>(
        //         builder: (c) {
        //           return Container(
        //             key: UniqueKey(),
        //             height: 35,
        //             decoration: BoxDecoration(
        //               shape: BoxShape.circle,
        //               color: bottomNavController.currentIndex == global.getPageIndex(screenType)
        //                   ? (bottomNavController.isBottomBgBlack ? Colors.white : theme.secondaryBlueColor)
        //                   : null,
        //             ),
        //             child: Center(
        //               child: Image.asset(
        //                 // iconAsset,
        //                 // bottomNavController.currentIndex == global.getPageIndex(screenType)
        //                 //     ? activeIcon
        //                 //     : (bottomNavController.isBottomBgBlack ? inactiveIconWhite : inactiveIconBlack),
        //                 // activeIcon,
        //                 screenType == HomeScreen
        //                     ? bottomNavController.currentIndex == global.getPageIndex(HomeScreen)
        //                         ? bottomNavController.isBottomBgBlack
        //                             ? "assets/images/homeBlack.png"
        //                             : "assets/images/homeWhite.png"
        //                         : bottomNavController.isBottomBgBlack
        //                             ? 'assets/images/homeWhite.png'
        //                             : 'assets/images/homeBlack.png'
        //                     : screenType == MatchScreen
        //                         ? bottomNavController.currentIndex == global.getPageIndex(MatchScreen)
        //                             ? bottomNavController.isBottomBgBlack
        //                                 ? "assets/images/matchBlack.png"
        //                                 : "assets/images/matchWhite.png"
        //                             : bottomNavController.isBottomBgBlack
        //                                 ? 'assets/images/matchWhite.png'
        //                                 : 'assets/images/matchBlack.png'
        //                         : screenType == MeetScreen
        //                             ? bottomNavController.currentIndex == global.getPageIndex(MeetScreen)
        //                                 ? bottomNavController.isBottomBgBlack
        //                                     ? "assets/images/meetBlack.png"
        //                                     : "assets/images/meetWhite.png"
        //                                 : bottomNavController.isBottomBgBlack
        //                                     ? 'assets/images/meetWhite.png'
        //                                     : 'assets/images/meetBlack.png'
        //                             : screenType == ChatListScreen
        //                                 ? bottomNavController.currentIndex == global.getPageIndex(ChatListScreen)
        //                                     ? bottomNavController.isBottomBgBlack
        //                                         ? "assets/images/chatBlack.png"
        //                                         : "assets/images/chatWhite.png"
        //                                     : bottomNavController.isBottomBgBlack
        //                                         ? 'assets/images/chatWhite.png'
        //                                         : 'assets/images/chatBlack.png'
        //                                 : bottomNavController.currentIndex == global.getPageIndex(ProfileScreen)
        //                                     ? bottomNavController.isBottomBgBlack
        //                                         ? "assets/images/profileBlack.png"
        //                                         : "assets/images/profileWhite.png"
        //                                     : bottomNavController.isBottomBgBlack
        //                                         ? 'assets/images/profileWhite.png'
        //                                         : 'assets/images/profileBlack.png',
        //                 height: isProfile ? 25 : 20,
        //                 width: isProfile ? 25 : 20,
        //               ),
        //             ),
        //           );
        //         },
        //       ),
        //     ),
        //   ),
        // )
        );
  }

  // === 4. SIMPLIFIED BUILD METHOD ===
  @override
  Widget build(BuildContext context) {
    // This outer GetBuilder only rebuilds the container for its background color
    return GetBuilder<BottomNavController>(builder: (controller) {
      return Container(
        margin: EdgeInsets.only(left: 15, right: 15, top: 0, bottom: Platform.isIOS ? 27 : 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          color: controller.isBottomBgBlack ? theme.secondaryBlueColor : Colors.white,
        ),
        height: 60,
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          // Use the cached list of widgets. It will not be rebuilt here.
          children: _bottomNavWidgets,
        ),
      );
    });
  }
}

class _TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width / 2, size.height);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
