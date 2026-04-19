// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/home_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/screens/followers_following_screen.dart';
import 'package:onneai_app/widgets/common_dialog.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:onneai_app/controllers/notification_controller.dart';
import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/screens/chat_detail_screen.dart';
import 'package:onneai_app/screens/home_screen.dart';
import 'package:onneai_app/screens/main_bottom_screen.dart';

import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/widgets/common_circalavatar.dart';
import 'package:onneai_app/widgets/common_curve.dart';
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/common_meet_user_widget.dart';
import 'package:badges/badges.dart' as badges;
import 'package:onneai_app/widgets/common_dialog2.dart';
import 'package:onneai_app/widgets/primary_button.dart';

// ignore: must_be_immutable
class NotificationScreen extends StatefulWidget {
  // NotificationScreen({super.key, a, o}) : super(a: a, o: o, r: 'NotificationScreen');
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  SplashController splashController = Get.put(SplashController());
  ColorController colorController = Get.find<ColorController>();
  MatchController matchController = Get.find<MatchController>();
  NotificationController notificationController = Get.find<NotificationController>();
  LifeCycleController lifeCycleController = Get.put(LifeCycleController());
  ScrollController scrollController = ScrollController();

  void paginateTask() {
    scrollController.addListener(() async {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent &&
          !notificationController.isDataActuallyLoadingForFirstTime! &&
          !notificationController.isAllDataLoaded!) {
        notificationController.isMoreDataAvailable = true;
        notificationController.isDataActuallyLoadingForFirstTime = true;
        notificationController.update();
        notificationController.pageNumber++;
        await notificationController.getNotifications(true, global.user!.userId!);
        notificationController.isDataActuallyLoadingForFirstTime = false;
        notificationController.update();
      }
    });
  }

  deleteAccountConfirmationDialog(int notificationId) {
    return showDialog(
      context: context,
      builder: (context) {
        return CommonDialog(
          subTitleText: '''Are you sure you want to delete notification?''',
          titleText: "Delete",
          primaryButtonText: "Delete",
          secondaryButtonText: "Cancel",
          voidCallbackForPrimaryButton: () {
            Get.back();
            notificationController.deleteNotification(notificationId);
          },
          voidCallbackForSecondayButton: () {
            Get.back();
          },
          primaryButtonBgColor: Colors.red,
        );
      },
    );
  }

  void showInvitationDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return CommonDialog2(
          titleText: "Invite Friends",
          subTitleText: "Invite friends to join Onne",
          primaryButtonText: "Copy invite link",
          secondaryButtonText: "Share via email",
          voidCallbackForPrimaryButton: () {
            Get.back();
            Get.find<MatchController>().inviteForOnne();
          },
          voidCallbackForSecondayButton: () {
            Get.back();
            Get.find<MatchController>().showMultiInviteCommonDialog(
                context, "Add Invitees", "Enter details for one or more people you want to invite:", false);
          },
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    paginateTask();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (colorController.isDarkMode!) {
        Get.find<BottomNavController>().isBottomBgBlack = false;
        Get.find<BottomNavController>().update();
      } else {
        Get.find<BottomNavController>().isBottomBgBlack = true;
        Get.find<BottomNavController>().update();
      }
      init();
    });
  }

  Future init() async {
    notificationController.clearDataForLazyLoading();
    notificationController.getNotifications(false, global.user!.userId!);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Get.find<NotificationController>().getUnReadNotificationCount();
        print("global.generalPayload " + global.generalPayload.toString());
        if (global.generalPayload != null) {
          // Get.to(() => const HomeScreen());
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(builder: (context) => HomeScreen()),
          // );
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => MainBottomScreen()),
          );
          global.generalPayload = null;
          return false;
        } else {
          print("Get.find<NotificationController>().previousPage : " +
              Get.find<NotificationController>().previousPage.toString());
          // Get.find<BottomNavController>().currentIndex = 0;
          // Get.find<BottomNavController>().update();
          if (Get.find<NotificationController>().previousPage == "HomeScreen") {
            Get.find<BottomNavController>().isBottomBgBlack = false;
            Get.find<BottomNavController>().update();
          }
          // Get.find<NotificationController>().previousPage = "";
          // Navigator.of(context).pop();
          return true;
        }
        // print("ddd----ddd" + Get.currentRoute.tosri);
        // if (colorController.isDarkMode!) {
        //   Get.find<BottomNavController>().isBottomBgBlack = false;
        //   Get.find<BottomNavController>().update();
        // } else {
        //   Get.find<BottomNavController>().isBottomBgBlack = true;
        //   Get.find<BottomNavController>().update();
        // }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).primaryColorLight,
        body: CommonCurve(
            appbarWidget: Padding(
              padding: EdgeInsets.only(top: 15, left: global.commonPadding, right: global.commonPadding),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Get.find<NotificationController>().getUnReadNotificationCount();
                        print("global.generalPayload from top left " + global.generalPayload.toString());
                        // Get.back();
                        // Navigator.of(context).pop();
                        if (global.generalPayload != null) {
                          // Get.to(() => const HomeScreen());
                          // Navigator.push(
                          //   context,
                          //   MaterialPageRoute(builder: (context) => HomeScreen()),
                          // );
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => MainBottomScreen()),
                          );
                          global.generalPayload = null;
                        } else {
                          if (Get.find<NotificationController>().previousPage == "HomeScreen") {
                            Get.find<BottomNavController>().isBottomBgBlack = false;
                            Get.find<BottomNavController>().update();
                          }
                          Get.find<NotificationController>().previousPage = "";
                          // Navigator.of(context).pop();
                          Navigator.of(context).pop();
                        }
                      },
                      child: CircleAvatar(
                        backgroundColor: const Color(0xFF242548),
                        // backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                        radius: 22,
                        child: Center(
                          child: Image.asset(
                            "assets/images/direction-left 01.png",
                            height: 24,
                          ),
                        ),
                      ),
                    ),
                    Text(
                      "Notifications",
                      // style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                      style: Theme.of(context).appBarTheme.titleTextStyle!.copyWith(color: Colors.white),
                    ),
                    GetBuilder<NotificationController>(builder: (controller) {
                      return GestureDetector(
                        onTap: (controller.notificationCount != null && controller.notificationCount! > 0)
                            ? () {
                                showDialog(
                                  context: context,
                                  builder: (context) {
                                    return CommonDialog(
                                      titleText: "Mark all as read",
                                      subTitleText: "Are you sure you want to mark all notifications as read?",
                                      primaryButtonText: "Yes",
                                      secondaryButtonText: "No",
                                      voidCallbackForPrimaryButton: () {
                                        Get.back();
                                        Get.find<NotificationController>().markAllAsRead();
                                      },
                                      voidCallbackForSecondayButton: () {
                                        Get.back();
                                      },
                                    );
                                  },
                                );
                              }
                            : null,
                        child: CircleAvatar(
                          backgroundColor: const Color(0xFF242548),
                          // backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                          radius: 22,
                          child: Center(
                            child: Icon(
                              Icons.done_all,
                              color: (controller.notificationCount != null && controller.notificationCount! > 0)
                                  ? Colors.white
                                  : Colors.grey,
                              size: 21,
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            child: GetBuilder<NotificationController>(
              builder: (C) {
                return Padding(
                    padding: EdgeInsets.only(
                        bottom: global.commonPadding, left: global.commonPadding, right: global.commonPadding),
                    child:
                        // chatController.isChatUserLoaded
                        //     ? chatController.userChats.isEmpty
                        //         ?
                        Padding(
                      padding: const EdgeInsets.only(top: 25),
                      child: RefreshIndicator(
                        onRefresh: () async {
                          notificationController.clearDataForLazyLoading();
                          notificationController.getNotifications(false, global.user!.userId!);
                        },
                        child: GetBuilder<NotificationController>(builder: (c) {
                          return notificationController.isNotificationLoaded!
                              ? notificationController.notifications.isNotEmpty
                                  ? ListView.builder(
                                      itemCount: notificationController.notifications.length,
                                      controller: scrollController,
                                      padding: EdgeInsets.zero,
                                      // shrinkWrap: true,
                                      itemBuilder: (BuildContext context, int index) {
                                        return GestureDetector(
                                          onTap: () async {
                                            // notificationController
                                            //     .notifications[index]
                                            //     .notificationType = "1";
                                            // notificationController
                                            //     .notifications[index]
                                            //     .senderId = "3957";
                                            if (notificationController.notifications[index].notificationType ==
                                                "1") // suppose this for chat redictions
                                            {
                                              global.showOnlyLoaderDialog(context);
                                              await Get.find<ChatController>().getChatByUsers(global.user!.userId!,
                                                  int.parse(notificationController.notifications[index].senderId!));
                                              global.hideLoader();
                                              if (Get.find<ChatController>().singleChatUser.chatId != null) {
                                                Get.to(() => ChatDetailScreen(
                                                      userFk: Get.find<ChatController>().singleChatUser.user2Fk !=
                                                              global.user!.userId
                                                          ? Get.find<ChatController>().singleChatUser.user2Fk
                                                          : Get.find<ChatController>().singleChatUser.user1Fk,
                                                      userName: Get.find<ChatController>().singleChatUser.firstName,
                                                      userProfile:
                                                          Get.find<ChatController>().singleChatUser.profilePhotoUrl,
                                                      chatFk: Get.find<ChatController>().singleChatUser.chatId,
                                                      compatibilityPercentage: Get.find<ChatController>()
                                                          .singleChatUser
                                                          .compatibilityPercentage,
                                                    ));
                                              } else {
                                                global.showOnlyLoaderDialog(context);
                                                await Get.find<ChatController>().addChat(
                                                    int.parse(notificationController.notifications[index].senderId!));
                                                global.hideLoader();
                                                if (Get.find<ChatController>().singleChatUser.chatId != null) {
                                                  Get.to(() => ChatDetailScreen(
                                                        userFk: Get.find<ChatController>().singleChatUser.user2Fk !=
                                                                global.user!.userId
                                                            ? Get.find<ChatController>().singleChatUser.user2Fk
                                                            : Get.find<ChatController>().singleChatUser.user1Fk,
                                                        userName: Get.find<ChatController>().singleChatUser.firstName,
                                                        userProfile:
                                                            Get.find<ChatController>().singleChatUser.profilePhotoUrl,
                                                        chatFk: Get.find<ChatController>().singleChatUser.chatId,
                                                        compatibilityPercentage: Get.find<ChatController>()
                                                            .singleChatUser
                                                            .compatibilityPercentage,
                                                      ));
                                                }
                                              }
                                            } else if (notificationController.notifications[index].notificationType ==
                                                "2") // While user start following to someone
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
                                            } else if (notificationController.notifications[index].notificationType ==
                                                "3") // for schedule notification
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
                                              }
                                            } else if (notificationController.notifications[index].notificationType ==
                                                "4") // for add match notification
                                            {
                                              try {
                                                if (notificationController.notifications[index].senderId != null) {
                                                  int matchUserId =
                                                      int.parse(notificationController.notifications[index].senderId!);
                                                  String matchUserName =
                                                      notificationController.notifications[index].senderName ??
                                                          "Unknown User";

                                                  // Call add match API
                                                  await Get.find<MatchController>()
                                                      .addMatch(matchUserId, matchUserName, isFreshOne: true);

                                                  // Navigate to matches screen to show the updated list
                                                  int homeIndex = global.getPageIndex(HomeScreen);
                                                  if (homeIndex != -1) {
                                                    Get.find<BottomNavController>().currentIndex = homeIndex;
                                                  }
                                                  Get.find<BottomNavController>().isBottomBgBlack = false;
                                                  Get.find<BottomNavController>().update();
                                                  if (Get.currentRoute.split("/")[1] != "MainBottomScreen") {
                                                    Get.offAll(() => const MainBottomScreen());
                                                  }
                                                }
                                              } catch (e) {
                                                print(
                                                    "Error handling add match notification from notification screen: $e");
                                                global.hideLoader();
                                              }
                                            }
                                          },
                                          child: Container(
                                            color: Colors.transparent,
                                            child: Column(
                                              children: [
                                                Padding(
                                                  padding: EdgeInsets.only(bottom: 25, top: 0),
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          notificationController.notifications[index].isRead ?? false
                                                              ? const SizedBox()
                                                              : Padding(
                                                                  padding: const EdgeInsets.only(right: 7),
                                                                  child: CircleAvatar(
                                                                    radius: 3,
                                                                    backgroundColor: Theme.of(context).primaryColor,
                                                                  ),
                                                                ),
                                                          CommonCircalAvatar(
                                                            image: notificationController.notifications[index].image,
                                                          ),
                                                          Padding(
                                                            padding: EdgeInsets.only(left: 15),
                                                            child: Column(
                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                              children: [
                                                                Container(
                                                                  // color: Colors
                                                                  //     .red,
                                                                  constraints:
                                                                      BoxConstraints(maxWidth: Get.width - 200),
                                                                  child: Text(
                                                                    (notificationController
                                                                                    .notifications[index].senderName !=
                                                                                "" &&
                                                                            notificationController
                                                                                    .notifications[index].senderName !=
                                                                                null)
                                                                        ? "${notificationController.notifications[index].title} from ${notificationController.notifications[index].senderName}"
                                                                        : "${notificationController.notifications[index].title}",
                                                                    style: Theme.of(context)
                                                                        .primaryTextTheme
                                                                        .titleMedium!
                                                                        .copyWith(
                                                                            fontWeight: FontWeight.w500, height: 1.2),
                                                                  ),
                                                                ),
                                                                Text(
                                                                  timeago.format(notificationController
                                                                      .notifications[index].createdAt!),
                                                                  style: Theme.of(context).textTheme.displaySmall!,
                                                                )
                                                              ],
                                                            ),
                                                          )
                                                        ],
                                                      ),
                                                      GestureDetector(
                                                        onTap: () {
                                                          deleteAccountConfirmationDialog(notificationController
                                                              .notifications[index].notificationId!);
                                                        },
                                                        child: Container(
                                                          // color: Colors.red,
                                                          child: Icon(
                                                            Icons.delete,
                                                            color: Theme.of(context).primaryColor,
                                                          ),
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                ),
                                                notificationController.isMoreDataAvailable == true &&
                                                        !notificationController.isAllDataLoaded! &&
                                                        index + 1 == notificationController.notifications.length
                                                    ? Center(
                                                        child: Container(
                                                          margin: const EdgeInsets.only(bottom: 10),
                                                          height: 20,
                                                          width: 20,
                                                          child: const CircularProgressIndicator(),
                                                        ),
                                                      )
                                                    : const SizedBox()
                                              ],
                                            ),
                                          ),
                                        );
                                      })
                                  : Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Image.asset(
                                            colorController.isDarkMode!
                                                ? "assets/images/notification-white.png"
                                                : "assets/images/notification.png",
                                            height: 70,
                                            color: Get.find<ColorController>().isDarkMode == true
                                                ? Colors.white70
                                                : Colors.black54,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(top: 15),
                                            child: Text(
                                              "No notifications yet.",
                                              style: TextStyle(
                                                  color: Get.find<ColorController>().isDarkMode == true
                                                      ? Colors.white70
                                                      : Colors.black),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                              : Center(
                                  child: CircularProgressIndicator(),
                                );
                        }),
                      ),
                    )
                    // : Center(
                    //     child: Column(
                    //       crossAxisAlignment: CrossAxisAlignment.center,
                    //       mainAxisAlignment: MainAxisAlignment.center,
                    //       children: [
                    //         Padding(
                    //           padding: const EdgeInsets.only(top: 35, left: 25, right: 25),
                    //           child: Text(
                    //             "No chat found",
                    //             style: Theme.of(context).textTheme.headlineSmall,
                    //             textAlign: TextAlign.center,
                    //           ),
                    //         ),
                    //       ],
                    //     ),
                    //   )
                    // : Center(
                    //     child: CircularProgressIndicator(),
                    //   ),
                    );
              },
            )),
        bottomNavigationBar: BottomNavScreen(
          currentIndex: Get.find<BottomNavController>().currentIndex,
        ),
      ),
    );
  }
}
