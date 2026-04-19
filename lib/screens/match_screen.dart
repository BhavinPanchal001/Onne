import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/search_controller.dart';
import 'package:onneai_app/screens/compatibility_screen.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/screens/search_user_screen.dart';
import 'package:onneai_app/widgets/common_circalavatar.dart';
import 'package:onneai_app/widgets/common_curve.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/common_dialog.dart';
import 'package:onneai_app/widgets/common_dialog2.dart';
import 'package:onneai_app/widgets/common_shadermask_icon.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';

import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/common_match_user_widget.dart';
import 'package:onneai_app/widgets/pending_invitation_item_widget.dart';

// ignore: must_be_immutable6
class MatchScreen extends StatefulWidget {
  // MatchScreen({super.key, a, o}) : super(a: a, o: o, r: 'MatchScreen');
  const MatchScreen({super.key});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> with TickerProviderStateMixin {
  late TabController tabController;
  ScrollController scrollController = ScrollController();
  ScrollController pendingScrollController = ScrollController();
  SplashController splashController = Get.put(SplashController());
  ColorController colorController = Get.find<ColorController>();
  MatchController matchController = Get.find<MatchController>();
  LifeCycleController lifeCycleController = Get.put(LifeCycleController());

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      matchController.currentTabIndex = tabController.index;
      matchController.update();
    });
    init();
  }

  init() async {
    if (matchController.isMatchinitcalled == false) {
      matchController.isMatchinitcalled = true;

      // matchController.update();oh
      print("init call for match screen");
      if (Get.currentRoute.split("/")[1] == "MainBottomScreen") {
        if (colorController.isDarkMode!) {
          Get.find<BottomNavController>().isBottomBgBlack = false;
          // Get.find<BottomNavController>().update();
        } else {
          Get.find<BottomNavController>().isBottomBgBlack = true;
          // Get.find<BottomNavController>().update();
        }
      }
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        // Check if matches have been loaded (not just if data exists)
        // Use isMatchinitcalled to track if API has been called
        if (matchController.isMatchinitcalled == false || matchController.isMatchinitcalled == null) {
          matchController.clearDataForLazyLoading();
          matchController.update();
          await matchController.getMatches(false); // This will set isMatchinitcalled = true
        } else {
          print("✅ Match data already loaded, skipping API call");
        }
      });
    }
    paginateTask();
    paginateTaskForPendingInvitations();
    // Always reload pending invitations (they can change dynamically from other users)
    matchController.clearDataForLazyLoadingForPendingInvitation();
    matchController.isPendingInvitationsLoaded = false;
    matchController.update();
    await matchController.getPendingInvitations(false);
    print("🔄 Pending invitations reloaded (dynamic data)");
  }

  showInvitationDialog() {
    return showDialog(
      context: context,
      builder: (context) {
        matchController.selectedOptionForInvitation = 1;
        return CommonDialog2(
          secondaryPadding: EdgeInsets.only(left: 15, right: 15),
          titleText: "Invite a User",
          subTitleText: "Choose how you want to send the invitation link:",
          primaryButtonText: "Continue",
          secondaryButtonText: "Cancel",
          // voidCallbackForPrimaryButton: () async {
          //   // Your existing code...
          //   Get.back();
          //   if (matchController.selectedOptionForInvitation == 2) {
          //     matchController.showMultiInviteCommonDialog(
          //         context, "Add Invitees", "Enter details for one or more people you want to invite:", false);
          //   } else {
          //     matchController.inviteForOnne();
          //   }
          // },
          voidCallbackForPrimaryButton: null,
          voidCallbackForSecondayButton: null,
          closeButton: GestureDetector(
            onTap: () {
              Get.back();
            },
            child: CircleAvatar(
              backgroundColor: colorController.isDarkMode == true ? Color(0xFF242548) : Colors.transparent,
              radius: 18,
              child: Center(
                child: Image.asset(
                  "assets/images/closeImage.png",
                  height: 15,
                  color: colorController.isDarkMode == true ? Colors.white : Colors.black,
                ),
              ),
            ),
          ),
          secondaryWidget: GetBuilder<MatchController>(builder: (c) {
            return Padding(
              padding: const EdgeInsets.only(top: 00),
              child: Row(
                children: [
                  // Option 1

                  // Option 2
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Get.back();
                        matchController.inviteForOnne();
                      },
                      child: Container(
                        width: Get.width,
                        padding: EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: colorController.isDarkMode! ? Color(0xFF242548) : Colors.transparent,
                          border: Border.all(
                            color: colorController.isDarkMode! ? Colors.transparent : Color(0xFFDFE0E1),
                          ),
                          // border: Border.all(
                          //   color:
                          //       matchController.selectedOptionForInvitation == 1
                          //           ? context.theme.primaryColor
                          //           : colorController.isDarkMode!
                          //               ? Colors.white
                          //               : theme.secondaryBlueColor,
                          // ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Container(
                              margin: const EdgeInsets.only(bottom: 20, top: 20),
                              height: 45,
                              width: 45,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle, color: Theme.of(context).primaryColor.withOpacity(0.1)),
                              child: Center(
                                child: Stack(children: [
                                  CommonShaderMaskIcon(
                                      hasFocus: true,
                                      child: Image.asset(
                                        "assets/images/copyImageTransparent-removebg-preview.png",
                                        height: 42,
                                        // color: Theme.of(context).primaryColor,
                                      ))
                                ]),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 15),
                              child: Text(
                                "Copy invite link",
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: colorController.isDarkMode! ? Colors.white : theme.secondaryBlueColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Get.back();
                        matchController.showMultiInviteCommonDialog(
                            context, "Add Invitees", "Enter details for one or more people you want to invite:", false);
                      },
                      child: Container(
                        width: Get.width,
                        padding: EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: colorController.isDarkMode! ? Color(0xFF242548) : Colors.transparent,
                          border: Border.all(
                            color: colorController.isDarkMode! ? Colors.transparent : Color(0xFFDFE0E1),
                          ),

                          // border: Border.all(
                          //   color:
                          //       matchController.selectedOptionForInvitation == 1
                          //           ? context.theme.primaryColor
                          //           : colorController.isDarkMode!
                          //               ? Colors.white
                          //               : theme.secondaryBlueColor,
                          // ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Container(
                              margin: const EdgeInsets.only(bottom: 20, top: 20),
                              height: 45,
                              width: 45,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle, color: Theme.of(context).primaryColor.withOpacity(0.1)),
                              child: Center(
                                child: Stack(children: [
                                  CommonShaderMaskIcon(
                                      hasFocus: true,
                                      child: Image.asset(
                                        "assets/images/shareEmailImage.png",
                                        height: 42,
                                        // color: Theme.of(context).primaryColor,
                                      ))
                                ]),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 15),
                              child: Text(
                                "Share via email",
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: colorController.isDarkMode! ? Colors.white : theme.secondaryBlueColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }

  multipleDeletInvitationConfirmationDialog() {
    return showDialog(
      context: context,
      builder: (context) {
        return CommonDialog(
          subTitleText: '''Are you sure you want to delete all invitations?''',
          titleText: "Delete All Invitations",
          primaryButtonText: "Delete",
          secondaryButtonText: "Cancel",
          voidCallbackForPrimaryButton: () {
            Get.back();
            List<int> ids = matchController.pendingInvitations.map((e) => e.requestId!).toList();
            // notificationController.deleteNotification(notificationId);
            matchController.deleteInvvitation(ids);
          },
          voidCallbackForSecondayButton: () {
            Get.back();
          },
          primaryButtonBgColor: Colors.red,
        );
      },
    );
  }

  deletInvitationConfirmationDialog(int requestId) {
    return showDialog(
      context: context,
      builder: (context) {
        return CommonDialog(
          subTitleText: '''Are you sure you want to delete this invitation?''',
          titleText: "Delete",
          primaryButtonText: "Delete",
          secondaryButtonText: "Cancel",
          voidCallbackForPrimaryButton: () {
            Get.back();
            matchController.deleteInvvitation([requestId]);
            // notificationController.deleteNotification(notificationId);
          },
          voidCallbackForSecondayButton: () {
            Get.back();
          },
          primaryButtonBgColor: Colors.red,
        );
      },
    );
  }

  void paginateTask() {
    scrollController.addListener(() async {
      // if (matchController.onneMatch!.isPremiumAccount!) {
      if (global.user!.isPremiumUser!) {
        if (scrollController.position.pixels == scrollController.position.maxScrollExtent &&
            !matchController.isDataActuallyLoadingForFirstTime &&
            !matchController.isAllDataLoaded) {
          matchController.isMoreDataAvailable = true;
          matchController.isDataActuallyLoadingForFirstTime = true;
          matchController.update();
          matchController.pageNumber++;
          await matchController.getMatches(true);
          matchController.isDataActuallyLoadingForFirstTime = false;
          matchController.update();
        }
      }
      // }
    });
  }

  void paginateTaskForPendingInvitations() {
    pendingScrollController.addListener(() async {
      // if (pendingScrollController.position.pixels == pendingScrollController.position.maxScrollExtent &&
      //     matchController.isMorePendingInvitationsAvailable &&
      //     !matchController.isAllPendingInvitationsLoaded) {
      //   matchController.pendingInvitationsPageNumber++;
      //   await matchController.getPendingInvitations(true);
      // }
      if (pendingScrollController.position.pixels == pendingScrollController.position.maxScrollExtent &&
          !matchController.isDataActuallyLoadingForFirstTimeForPendingInvitations &&
          !matchController.isAllPendingInvitationsLoaded) {
        matchController.isMoreDataAvailableForPendingInvitations = true;
        matchController.isDataActuallyLoadingForFirstTimeForPendingInvitations = true;
        matchController.update();
        matchController.pendingInvitationsPageNumber++;
        await matchController.getPendingInvitations(true);
        matchController.isDataActuallyLoadingForFirstTimeForPendingInvitations = false;
        matchController.update();
      }
    });
  }

  Future<void> matchSelectionSheet() async {
    return showModalBottomSheet(
        // isScrollControlled: false,
        // constraints: BoxConstraints(maxHeight: 255),
        backgroundColor: Colors.transparent,
        // backgroundColor: colorController.isDarkMode! ? colorController.secondaryBlueColor : Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(70), // Specify the desired radius here
          ),
        ),
        context: context,
        builder: (BuildContext context) {
          return GetBuilder<MatchController>(builder: (C) {
            return StatefulBuilder(
              builder: (context, setState1) {
                return Padding(
                  padding: EdgeInsets.only(left: global.commonPadding, right: global.commonPadding, top: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.only(
                            left: global.commonPadding,
                            right: global.commonPadding,
                            top: 10,
                            bottom: global.commonPadding),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(35),
                            color:
                                colorController.isDarkMode! ? Theme.of(context).primaryColorLight : Color(0xFFFAFAFA)),
                        child: Column(
                          children: [
                            Center(
                              child: Container(
                                width: 70,
                                height: 07,
                                color: theme.getCommonGreyBGColor(),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Get.back();

                                Get.find<SearchUserController>().cSearchUser.text = "";
                                Get.find<SearchUserController>().searchUsers.clear();
                                Get.to(() => const SearchUserScreen())!.then((value) {
                                  // matchController.clearDataForLazyLoading();
                                  // matchController.getMatches(false);
                                }, onError: (e) {
                                  print("Error while navigating back from search user page : $e");
                                });
                                // Get.to(() => const AddMatchUserScreen())!.then(
                                //   (value) {
                                //     if (value != null && value == "Match Added") {
                                //       matchController.clearDataForLazyLoading();
                                //       matchController.getMatches(false);
                                //     }
                                //   },
                                // );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 1,
                                      color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                    ),
                                    borderRadius: BorderRadius.circular(15)),
                                // color: Colors.red,
                                padding: EdgeInsets.all(08),
                                margin: EdgeInsets.only(top: 15),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                            height: 23,
                                            width: 23,
                                            child: Center(
                                                child: Image.asset(
                                              "assets/images/add-circle-white.png",
                                              color: colorController.isDarkMode! ? Colors.white : null,
                                            ))),
                                        Padding(
                                          padding: EdgeInsets.only(left: 15),
                                          child: Text(
                                            "Add New Match",
                                            style: TextStyle(
                                                color:
                                                    colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                                fontSize: 17),
                                          ),
                                        )
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(right: 5),
                                      child: Icon(
                                        Icons.keyboard_arrow_right_outlined,
                                        color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                        size: 25,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Get.back();
                                // matchController.inviteForOnne();
                                showInvitationDialog();
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 1,
                                      color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                    ),
                                    borderRadius: BorderRadius.circular(15)),
                                // color: Colors.red,
                                padding: EdgeInsets.all(08),
                                margin: EdgeInsets.only(top: 15),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                            height: 23,
                                            width: 23,
                                            child: Center(
                                                child: Image.asset(
                                              "assets/images/share-rectangle.png",
                                              color: colorController.isDarkMode! ? Colors.white : null,
                                            ))),
                                        Padding(
                                          padding: EdgeInsets.only(left: 15),
                                          child: Text(
                                            "Invite to Onne",
                                            style: TextStyle(
                                                color:
                                                    colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                                fontSize: 17),
                                          ),
                                        )
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(right: 5),
                                      child: Icon(
                                        Icons.keyboard_arrow_right_outlined,
                                        color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                        size: 25,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: GestureDetector(
                          onTap: () {
                            Get.back();
                          },
                          child: Container(
                            margin: EdgeInsets.only(top: 10, left: 2, right: 2, bottom: Platform.isIOS ? 25 : 0),
                            height: 55,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(35), color: Theme.of(context).primaryColorLight),
                            child: Center(
                              child: Text(
                                "Cancel",
                                style: TextStyle(
                                    color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                    fontSize: 17),
                              ),
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                );
              },
            );
          });
        });
  }

  @override
  void dispose() {
    tabController.dispose();
    scrollController.dispose();
    pendingScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        // global.exitAppConfirmationDialog();
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).primaryColorLight,
        body: CommonCurve(
          height: 200,
          appbarWidget: Padding(
            padding: EdgeInsets.only(top: 15, left: global.commonPadding, right: global.commonPadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          // matchController.isDataLoaded = !matchController.isDataLoaded;
                          // matchController.update();
                          matchSelectionSheet();
                        },
                        child: CircleAvatar(
                          backgroundColor: const Color(0xFF242548),
                          // backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                          radius: 22,
                          child: Center(
                            child: Image.asset(
                              "assets/images/add-circle.png",
                              height: 24,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        "ONNE MATCH",
                        // style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                        style: Theme.of(context).appBarTheme.titleTextStyle!.copyWith(color: Colors.white),
                      ),
                      GestureDetector(
                        onTap: () {
                          Get.find<SearchUserController>().cSearchUser.text = "";
                          Get.find<SearchUserController>().searchUsers.clear();
                          Get.to(() => const SearchUserScreen())!.then((value) {
                            // matchController.clearDataForLazyLoading();
                            // matchController.getMatches(false);
                          }, onError: (e) {
                            print("Error while navigating back from search user page : $e");
                          });
                        },
                        child: CircleAvatar(
                          // backgroundColor: const Color(0xFFFAFAFA).withOpacity(0.15),
                          backgroundColor: const Color(0xFF242548),
                          radius: 22,
                          child: Center(
                            child: Image.asset(
                              "assets/images/searchImage.png",
                              height: 21,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 45, // Set a fixed height for the tab bar container
                  margin: EdgeInsets.only(top: 25, left: global.commonPadding, right: global.commonPadding),
                  decoration: BoxDecoration(
                    // Changed color to match the dark navy blue in the image
                    color: const Color(0xFF242548),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: TabBar(
                    controller: tabController,
                    // The indicator is what colors the selected tab's background
                    indicator: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        color: Theme.of(context).primaryColor,
                        // Using gradient instead of solid color
                        gradient: global.getCommonGradient()),
                    dividerColor: Colors.transparent,
                    indicatorPadding: EdgeInsets.zero,
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white, // Unselected label is plain white
                    labelStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: [
                      const Tab(text: "Matches"),
                      // NEW: Added a Row to include the notification badge
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Pending"),
                            const SizedBox(width: 5), // Space between text and badge
                            GetBuilder<MatchController>(builder: (c) {
                              return (matchController.totalCountOfPendingInvitations > 0 && tabController.index == 0)
                                  ? Container(
                                      padding: const EdgeInsets.all(2),
                                      constraints: const BoxConstraints(
                                        minWidth: 20,
                                        minHeight: 20,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).primaryColor,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${matchController.totalCountOfPendingInvitations}',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: matchController.totalCountOfPendingInvitations >= 10 ? 10 : 11,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    )
                                  : SizedBox();
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          child: Column(
            children: [
              // Tab Bar
              // Container(
              //   margin: EdgeInsets.only(
              //       top: 25,
              //       left: global.commonPadding,
              //       right: global.commonPadding),
              //   decoration: BoxDecoration(
              //     color: colorController.isDarkMode!
              //         ? const Color(0xFF444567)
              //         : Colors.white,
              //     borderRadius: BorderRadius.circular(25),
              //   ),
              //   child: TabBar(
              //     controller: tabController,
              //     indicator: BoxDecoration(
              //       borderRadius: BorderRadius.circular(25),
              //       gradient: global.getCommonGradient(),
              //     ),
              //     labelColor: Colors.white,
              //     unselectedLabelColor: colorController.isDarkMode!
              //         ? Colors.white.withOpacity(0.7)
              //         : theme.secondaryBlueColor,
              //     labelStyle: TextStyle(
              //       fontSize: 14,
              //       fontWeight: FontWeight.w600,
              //     ),
              //     unselectedLabelStyle: TextStyle(
              //       fontSize: 14,
              //       fontWeight: FontWeight.w500,
              //     ),
              //     tabs: [
              //       Tab(text: "Matches"),
              //       Tab(text: "Pending Invitations"),
              //     ],
              //   ),
              // ),

              // Container(
              //   height: 50, // Set a fixed height for the tab bar container
              //   margin: EdgeInsets.only(
              //       top: 25,
              //       left: global.commonPadding,
              //       right: global.commonPadding),
              //   decoration: BoxDecoration(
              //     // Changed color to match the dark navy blue in the image
              //     color: theme.secondaryBlueColor,
              //     borderRadius: BorderRadius.circular(25),
              //   ),
              //   child: TabBar(
              //     controller: tabController,
              //     // The indicator is what colors the selected tab's background
              //     indicator: BoxDecoration(
              //       borderRadius: BorderRadius.circular(25),
              //       // Changed from a gradient to a solid color to match the image
              //       color: Theme.of(context).primaryColor,
              //     ),
              //     indicatorPadding: EdgeInsets.zero,
              //     indicatorSize: TabBarIndicatorSize.tab,
              //     labelColor: Colors.white,
              //     unselectedLabelColor:
              //         Colors.white, // Unselected label is plain white
              //     labelStyle: const TextStyle(
              //       fontSize: 14,
              //       fontWeight: FontWeight.w600,
              //     ),
              //     unselectedLabelStyle: const TextStyle(
              //       fontSize: 14,
              //       fontWeight: FontWeight.w500,
              //     ),
              //     tabs: [
              //       const Tab(text: "Matches"),
              //       // NEW: Added a Row to include the notification badge
              //       Tab(
              //         child: Row(
              //           mainAxisAlignment: MainAxisAlignment.center,
              //           children: [
              //             const Text("Pending"),
              //             const SizedBox(
              //                 width: 5), // Space between text and badge
              //             Container(
              //               padding: const EdgeInsets.all(2),
              //               constraints: const BoxConstraints(
              //                 minWidth: 18,
              //                 minHeight: 18,
              //               ),
              //               decoration: const BoxDecoration(
              //                 color: Colors.red,
              //                 shape: BoxShape.circle,
              //               ),
              //               child: const Text(
              //                 '3',
              //                 style: TextStyle(
              //                   color: Colors.white,
              //                   fontSize: 12,
              //                 ),
              //                 textAlign: TextAlign.center,
              //               ),
              //             ),
              //           ],
              //         ),
              //       ),
              //     ],
              //   ),
              // ),

              // Tab Bar View
              Expanded(
                child: TabBarView(
                  controller: tabController,
                  children: [
                    // Matches Tab
                    GetBuilder<MatchController>(
                      builder: (C) {
                        return matchController.isMatchLoaded
                            ? matchController.onneMatch!.userList!.isNotEmpty
                                ? Column(
                                    children: [
                                      Expanded(
                                        child: Container(
                                          margin: EdgeInsets.only(top: 15),
                                          child: RefreshIndicator(
                                            onRefresh: () async {
                                              matchController.isMatchLoaded = false;
                                              matchController.clearDataForLazyLoading();
                                              matchController.getMatches(false);
                                            },
                                            child: ListView.builder(
                                                padding: EdgeInsets.zero,
                                                controller: scrollController,
                                                itemCount: matchController.onneMatch!.userList!.length,
                                                // itemCount: 1,
                                                shrinkWrap: true,
                                                itemBuilder: (BuildContext context, int index) {
                                                  final matchItem = matchController.onneMatch!.userList![index];
                                                  return Dismissible(
                                                    key: Key('${matchItem.matchFk}_$index'),
                                                    confirmDismiss: (direction) async {
                                                      return await showDialog(
                                                        context: context,
                                                        builder: (context) {
                                                          return CommonDialog(
                                                            subTitleText:
                                                                '''Are you sure you want to remove ${(matchItem.name != null && matchItem.name != "") ? matchItem.name : matchItem.firstName} from your matches?''',
                                                            titleText: "Remove Match",
                                                            primaryButtonText: "Remove",
                                                            secondaryButtonText: "Cancel",
                                                            voidCallbackForPrimaryButton: () {
                                                              Navigator.of(context).pop(true);
                                                            },
                                                            voidCallbackForSecondayButton: () {
                                                              Navigator.of(context).pop(false);
                                                            },
                                                            primaryButtonBgColor: Colors.red,
                                                          );
                                                        },
                                                      );
                                                    },
                                                    onDismissed: (direction) async {
                                                      // Remove item from list immediately to prevent tree issues
                                                      matchController.onneMatch!.userList!.removeAt(index);
                                                      matchController.update();

                                                      await matchController.removeMatch(
                                                          matchItem.matchFk!,
                                                          (matchItem.name != null && matchItem.name != "")
                                                              ? matchItem.name!
                                                              : matchItem.firstName ?? "",
                                                          isFromMatchList: true);
                                                    },
                                                    background: Container(
                                                      color: Colors.red,
                                                      padding: const EdgeInsets.symmetric(horizontal: 20),
                                                      alignment: Alignment.centerLeft,
                                                      child: const Icon(
                                                        Icons.delete,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                    secondaryBackground: Container(
                                                      color: Colors.red,
                                                      padding: const EdgeInsets.symmetric(horizontal: 20),
                                                      alignment: Alignment.centerRight,
                                                      child: const Icon(
                                                        Icons.delete,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                    child: Padding(
                                                      padding: const EdgeInsets.only(bottom: 10),
                                                      child: GestureDetector(
                                                        onTap: () {
                                                          Get.find<BottomNavController>().isBottomBgBlack = false;
                                                          Get.find<BottomNavController>().update();
                                                          Get.find<MatchController>().currentCompatibilityUserFk =
                                                              matchItem.matchFk!;
                                                          Get.to(() => CompatibilityScreen(
                                                                    otherUserFK: matchItem.matchFk!,
                                                                    otherUserName:
                                                                        (matchItem.name != null && matchItem.name != "")
                                                                            ? matchItem.name!
                                                                            : matchItem.firstName ?? "",
                                                                    otherUserProfilePic:
                                                                        matchItem.profilePhotoUrl ?? "",
                                                                  ))!
                                                              .then((value) {
                                                            // Handle return value if needed
                                                          });
                                                        },
                                                        child: Column(
                                                          children: [
                                                            Center(
                                                              child: CommonMatchUserWidget(
                                                                radius: 50,
                                                                percentage: double.parse(matchItem
                                                                    .compatibilityPercentage!
                                                                    .round()
                                                                    .toString()),
                                                                width: 240,
                                                                otherUserImageUrl: matchItem.profilePhotoUrl,
                                                                otherUserName: matchItem.firstName,
                                                                isOnline: matchItem.isOnline,
                                                                isFromCompatibility: false,
                                                              ),
                                                            ),
                                                            matchController.isMoreDataAvailable == true &&
                                                                    !matchController.isAllDataLoaded &&
                                                                    index + 1 ==
                                                                        matchController.onneMatch!.userList!.length
                                                                ? Center(
                                                                    child: Container(
                                                                      margin: const EdgeInsets.only(top: 10),
                                                                      height: 20,
                                                                      width: 20,
                                                                      child: const CircularProgressIndicator(),
                                                                    ),
                                                                  )
                                                                : const SizedBox(),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                }),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        // color: Colors.red,
                                        margin: const EdgeInsets.only(top: 10, bottom: 10),
                                        padding: EdgeInsets.only(bottom: 0, left: 25, right: 25),
                                        child: Center(
                                          child: PrimaryButton(
                                            width: Get.width - 80,
                                            text: "Invite",
                                            voidCallback: () {
                                              // matchController.inviteForOnne();
                                              showInvitationDialog();
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                :
                                //  Center(
                                //     child: Text(
                                //       "No matches found",
                                //       style: TextStyle(
                                //         color: colorController.isDarkMode!
                                //             ? Colors.white
                                //             : theme.secondaryBlueColor,
                                //         fontSize: 16,
                                //       ),
                                //     ),
                                //   )
                                Padding(
                                    padding: const EdgeInsets.only(bottom: 70, left: 25, right: 25),
                                    child: Center(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            margin: const EdgeInsets.only(bottom: 35),
                                            height: 80,
                                            width: 80,
                                            decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Theme.of(context).primaryColor.withOpacity(0.1)),
                                            child: Center(
                                              child: Stack(children: [
                                                CommonShaderMaskIcon(
                                                    hasFocus: true,
                                                    child: Image.asset(
                                                      "assets/images/matchUserTransparentImage.png",
                                                      height: 42,
                                                      // color: Theme.of(context).primaryColor,
                                                    ))
                                              ]),
                                            ),
                                          ),
                                          Text(
                                            "Let’s add your first compatibility match",
                                            style: Theme.of(context).primaryTextTheme.displayLarge,
                                            textAlign: TextAlign.center,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(top: 35, left: 25, right: 25),
                                            child: Text(
                                              "Simply click on invite below to start",
                                              style: Theme.of(context).textTheme.headlineSmall!,
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                          // GestureDetector(
                                          //   onTap: () {
                                          //     Get.to(() => AddMatchUserScreen());
                                          //   },
                                          //   child: Container(
                                          //     height: 55,
                                          //     width: 170,
                                          //     margin: const EdgeInsets.only(top: 30),
                                          //     padding: const EdgeInsets.only(),
                                          //     decoration: BoxDecoration(borderRadius: BorderRadius.circular(50), color: Theme.of(context).primaryColor),
                                          //     child: const Center(
                                          //         child: Text(
                                          //       'Add Match',
                                          //       style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                          //     )),
                                          //   ),
                                          // ),
                                          PrimaryButton(
                                            margine: EdgeInsets.only(top: 30),
                                            text: "Invite",
                                            width: Get.width * 0.45,
                                            voidCallback: () {
                                              // Get.to(() => const AddMatchUserScreen())!.then(
                                              //   (value) {
                                              //     if (value != null && value == "Match Added") {
                                              //       matchController.clearDataForLazyLoading();
                                              //       matchController.getMatches(false);
                                              //     }
                                              //   },
                                              // );
                                              // matchController.inviteForOnne();
                                              showInvitationDialog();
                                            },
                                          ),
                                          // GestureDetector(
                                          //   onTap: () {
                                          //     Get.to(() => InvitationSuccessfullScreen());
                                          //   },
                                          //   child: Container(
                                          //     height: 55,
                                          //     width: 170,
                                          //     margin: const EdgeInsets.only(top: 10),
                                          //     padding: const EdgeInsets.only(),
                                          //     decoration: BoxDecoration(
                                          //         borderRadius: BorderRadius.circular(50),
                                          //         color:
                                          //             //  colorController.isDarkMode! ? Color(0xFF60607D) : Color(0xFFF3F3F5)

                                          //             colorController.getCommonGreyBGColor()),
                                          //     child: Center(
                                          //         child: Text(
                                          //       'Invite to Onne',
                                          //       style: TextStyle(color: colorController.isDarkMode! ? Colors.white : colorController.secondaryBlueColor, fontWeight: FontWeight.bold),
                                          //     )),
                                          //   ),
                                          // ),
                                          // SecondaryButton(
                                          //   margine: EdgeInsets.only(top: 10),
                                          //   width: Get.width * 0.45,
                                          //   text: "Invite to Onne",
                                          //   voidCallback: () {
                                          //     matchController.inviteForOnne();
                                          //   },
                                          // )
                                        ],
                                      ),
                                    ),
                                  )
                            : Center(
                                child: CircularProgressIndicator(),
                              );
                      },
                    ),

                    // Pending Invitations Tab
                    GetBuilder<MatchController>(
                      builder: (C) {
                        return matchController.isPendingInvitationsLoaded
                            ? matchController.pendingInvitations.isNotEmpty
                                ? Padding(
                                    padding: EdgeInsets.only(left: global.commonPadding, right: global.commonPadding),
                                    child: Column(
                                      children: [
                                        Container(
                                          margin: EdgeInsets.only(top: 35, left: 10),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Builder(builder: (context) {
                                                return GetBuilder<MatchController>(builder: (c) {
                                                  return Text(
                                                    matchController.pendingInvitations.length > 0
                                                        ? matchController.totalCountOfPendingInvitations != 0
                                                            ? "Pending invites (${matchController.totalCountOfPendingInvitations})"
                                                            : "Pending invites"
                                                        : "Pending invites",
                                                    style: TextStyle(
                                                        color: colorController.isDarkMode! == false
                                                            ? theme.secondaryBlueColor.withOpacity(0.4)
                                                            : Color(0xFFFFFFF).withOpacity(0.8),
                                                        fontSize: 15),
                                                  );
                                                });
                                              }),
                                              GestureDetector(
                                                onTap: () {
                                                  multipleDeletInvitationConfirmationDialog();
                                                },
                                                child: Text(
                                                  "Delete all",
                                                  style: TextStyle(color: Theme.of(context).primaryColor, fontSize: 15),
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Container(
                                            margin: EdgeInsets.only(
                                              top: 15,
                                            ),
                                            child: RefreshIndicator(
                                              onRefresh: () async {
                                                matchController.isPendingInvitationsLoaded = false;
                                                matchController.clearPendingInvitationsForLazyLoading();
                                                matchController.getPendingInvitations(false);
                                              },
                                              child: ListView.builder(
                                                padding: EdgeInsets.zero,
                                                shrinkWrap: true,
                                                controller: pendingScrollController,
                                                itemCount: matchController.pendingInvitations.length,
                                                itemBuilder: (BuildContext context, int index) {
                                                  final invitation = matchController.pendingInvitations[index];
                                                  return Column(
                                                    children: [
                                                      GestureDetector(
                                                        onTap: () async {},
                                                        child: Padding(
                                                          padding: EdgeInsets.only(bottom: 25, top: 0),
                                                          child: Row(
                                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                            children: [
                                                              Row(
                                                                children: [
                                                                  CommonCircalAvatar(
                                                                    image: matchController
                                                                        .pendingInvitations[index].profilePhotoUrl,
                                                                    isOnline: matchController
                                                                        .pendingInvitations[index].isOnline,
                                                                  ),
                                                                  Padding(
                                                                    padding: EdgeInsets.only(left: 15),
                                                                    child: Column(
                                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                                      children: [
                                                                        Container(
                                                                          // color: Colors.red,
                                                                          constraints:
                                                                              BoxConstraints(maxWidth: Get.width - 250),
                                                                          child: Text(
                                                                            "${matchController.pendingInvitations[index].requesteeName != "" ? matchController.pendingInvitations[index].requesteeName : "Unknown"}",
                                                                            style: Theme.of(context)
                                                                                .primaryTextTheme
                                                                                .titleMedium!
                                                                                .copyWith(fontWeight: FontWeight.w500),
                                                                          ),
                                                                        ),
                                                                        Container(
                                                                          constraints:
                                                                              BoxConstraints(maxWidth: Get.width - 250),
                                                                          child: Text(
                                                                            matchController.pendingInvitations[index]
                                                                                    .requesteeEmail ??
                                                                                "",
                                                                            style: Theme.of(context)
                                                                                .textTheme
                                                                                .displaySmall!,
                                                                          ),
                                                                        )
                                                                      ],
                                                                    ),
                                                                  )
                                                                ],
                                                              ),
                                                              Row(
                                                                children: [
                                                                  GestureDetector(
                                                                    onTap: () async {
                                                                      matchController.resendInvitation(index);
                                                                    },
                                                                    child: Container(
                                                                      padding: EdgeInsets.only(
                                                                          top: 07, bottom: 07, left: 15, right: 15),
                                                                      child: Center(
                                                                        child: Text(
                                                                          "Resend",
                                                                          style:
                                                                              Theme.of(context).textTheme.labelMedium,
                                                                        ),
                                                                      ),
                                                                      decoration: BoxDecoration(
                                                                          borderRadius: BorderRadius.circular(50),
                                                                          color: theme.getCommonGreyBGColor()),
                                                                    ),
                                                                  ),
                                                                  GestureDetector(
                                                                      onTap: () async {
                                                                        deletInvitationConfirmationDialog(
                                                                            matchController
                                                                                .pendingInvitations[index].requestId!);
                                                                      },
                                                                      child: Container(
                                                                          margin: EdgeInsets.only(left: 05),
                                                                          height:
                                                                              !colorController.isDarkMode! ? 17 : 25,
                                                                          width: !colorController.isDarkMode! ? 17 : 25,
                                                                          child: Image.asset(
                                                                            !colorController.isDarkMode!
                                                                                ? "assets/images/more-horizontal2.png"
                                                                                : "assets/images/more-horizontal.png",
                                                                            // color: colorController.getCommonGreyBGColor(),
                                                                          )))
                                                                ],
                                                              )
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                      matchController.isMoreDataAvailableForPendingInvitations ==
                                                                  true &&
                                                              !matchController.isAllPendingInvitationsLoaded &&
                                                              index + 1 == matchController.pendingInvitations.length
                                                          ? Center(
                                                              child: Container(
                                                                margin: const EdgeInsets.only(top: 10, bottom: 5),
                                                                height: 20,
                                                                width: 20,
                                                                child: const CircularProgressIndicator(),
                                                              ),
                                                            )
                                                          : const SizedBox(),
                                                      // matchController.isMorePendingInvitationsAvailable ==
                                                      //             true &&
                                                      //         !matchController
                                                      //             .isAllPendingInvitationsLoaded &&
                                                      //         index + 1 ==
                                                      //             matchController
                                                      //                 .pendingInvitations
                                                      //                 .length
                                                      //     ? Center(
                                                      //         child: Container(
                                                      //           margin: const EdgeInsets
                                                      //               .only(bottom: 10),
                                                      //           height: 20,
                                                      //           width: 20,
                                                      //           child:
                                                      //               const CircularProgressIndicator(),
                                                      //         ),
                                                      //       )
                                                      //     : const SizedBox()
                                                    ],
                                                  );
                                                },
                                              ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 10,
                                        )
                                      ],
                                    ),
                                  )
                                : Center(
                                    child: Text(
                                      "No pending invitations",
                                      style: TextStyle(
                                        color: colorController.isDarkMode! ? Colors.white : theme.secondaryBlueColor,
                                        fontSize: 16,
                                      ),
                                    ),
                                  )
                            : Center(
                                child: CircularProgressIndicator(),
                              );
                      },
                    ),

                    // Pending Invitations Tab
                    // GetBuilder<MatchController>(
                    //   builder: (C) {
                    //     return matchController.isPendingInvitationsLoaded
                    //         ? matchController.pendingInvitations.isNotEmpty
                    //             ? Container(
                    //                 margin: EdgeInsets.only(top: 15),
                    //                 child: RefreshIndicator(
                    //                   onRefresh: () async {
                    //                     matchController
                    //                         .isPendingInvitationsLoaded = false;
                    //                     matchController
                    //                         .clearPendingInvitationsForLazyLoading();
                    //                     matchController
                    //                         .getPendingInvitations(false);
                    //                   },
                    //                   child: ListView.builder(
                    //                     controller: pendingScrollController,
                    //                     itemCount: matchController
                    //                         .pendingInvitations.length,
                    //                     itemBuilder:
                    //                         (BuildContext context, int index) {
                    //                       final invitation = matchController
                    //                           .pendingInvitations[index];
                    //                       return PendingInvitationItemWidget(
                    //                         invitation: invitation,
                    //                         onResend: () {
                    //                           matchController.resendInvitation(
                    //                               invitation.invitationId!);
                    //                         },
                    //                         onDelete: () {
                    //                           matchController.deleteInvitation(
                    //                               invitation.invitationId!);
                    //                         },
                    //                       );
                    //                     },
                    //                   ),
                    //                 ),
                    //               )
                    //             : Center(
                    //                 child: Text(
                    //                   "No pending invitations",
                    //                   style: TextStyle(
                    //                     color: colorController.isDarkMode!
                    //                         ? Colors.white
                    //                         : theme.secondaryBlueColor,
                    //                     fontSize: 16,
                    //                   ),
                    //                 ),
                    //               )
                    //         : Center(
                    //             child: CircularProgressIndicator(),
                    //           );
                    //   },
                    // ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // bottomNavigationBar: BottomNavScreen(1),
      ),
    );
  }
}
