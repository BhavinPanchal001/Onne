import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/notification_controller.dart';
import 'package:onneai_app/screens/chat_detail_screen.dart';
import 'package:onneai_app/screens/notification_screen.dart';
import 'package:onneai_app/screens/search_user_screen.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/common_curve.dart';
import 'package:onneai_app/widgets/common_dialog.dart';
import 'package:onneai_app/widgets/common_dialog2.dart';
import 'package:onneai_app/widgets/common_shadermask_icon.dart';
import 'package:onneai_app/widgets/common_meet_user_widget.dart';
import 'package:badges/badges.dart' as badges;
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/secondary_button.dart';

// ignore: must_be_immutable
class ChatListScreen extends StatefulWidget {
  // ChatListScreen({super.key, a, o}) : super(a: a, o: o, r: 'ChatListScreen');
  const ChatListScreen({super.key});
  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  SplashController splashController = Get.put(SplashController());
  ColorController colorController = Get.find<ColorController>();
  MatchController matchController = Get.find<MatchController>();
  ChatController chatController = Get.find<ChatController>();
  NotificationController notificationController = Get.find<NotificationController>();
  LifeCycleController lifeCycleController = Get.put(LifeCycleController());

  @override
  void initState() {
    super.initState();
    // Ensure ChatController is available
    if (!Get.isRegistered<ChatController>()) {
      Get.lazyPut(() => ChatController());
    }
    init();
  }

  init() async {
    try {
      print("🔥🔥🔥 ChatListScreen init() called at ${DateTime.now()} 🔥🔥🔥");

      bool hasData = chatController.userChats.isNotEmpty;

      if (hasData) {
        print("✅ Chat data already cached (${chatController.userChats.length} users)");
        chatController.isChatUserLoaded = true;
        chatController.update();

        // Refresh in background
        _loadDataInBackground();
      } else {
        if (chatController.isChatInitLoaded == false) {
          chatController.isChatInitLoaded = true;
          chatController.isChatUserLoaded = false;
          chatController.clearDataForLazyLoading();
          await chatController.getChatList(true);
          chatController.isChatInitLoaded = false;
        }
      }
    } catch (e) {
      print("Error in Chat_list_screen init(): $e");
    }
  }

  /// Helper method to load chat data in background without blocking UI
  void _loadDataInBackground() async {
    print("🔄 Starting background chat data refresh...");

    // Set background refresh flag to show indicator
    chatController.isBackgroundRefreshing = true;
    chatController.update();

    try {
      // Fetch data independently without clearing the main list first
      final result = await chatController.apiHelper.getChatList();

      if (result.errorId == 0 && result.data != null) {
        // Atomic update: Clear and replace once we have the results
        chatController.userChats.clear();
        chatController.userChats.addAll(result.data);
      }
    } catch (e) {
      print("Error in background chat refresh: $e");
    }

    // Reset flags and update UI
    chatController.isBackgroundRefreshing = false;
    chatController.isChatUserLoaded = true;
    chatController.update();

    print("✅ Background chat data refresh completed");
  }

  deleteChatConfirmationDialog(int chatFk) {
    return showDialog(
      context: context,
      builder: (context) {
        return CommonDialog(
          subTitleText: '''Are you sure want to remove this chat?''',
          titleText: "Remove Chat",
          primaryButtonText: "Remove",
          secondaryButtonText: "Cancel",
          voidCallbackForPrimaryButton: () async {
            Navigator.of(context).pop(true);
            // Get.back(result: "Deleted");
          },
          voidCallbackForSecondayButton: () {
            // Get.back();
            Navigator.of(context).pop(false);
          },
          primaryButtonBgColor: Colors.red,
        );
      },
    );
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
          appbarWidget: Padding(
            padding: EdgeInsets.only(top: 15, left: global.commonPadding, right: global.commonPadding),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      Get.to(() => const SearchUserScreen(isFromChatList: true))!.then(
                        (value) {
                          Get.find<BottomNavController>().currentIndex = 3;
                          Get.find<BottomNavController>().update();
                        },
                      );
                    },
                    child: CircleAvatar(
                      backgroundColor: const Color(0xFF242548),
                      // backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                      radius: 22,
                      child: Center(
                        child: Image.asset(
                          "assets/images/searchImage.png",
                          height: 21,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    "ONNE CHAT",
                    // style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                    style: Theme.of(context).appBarTheme.titleTextStyle!.copyWith(color: Colors.white),
                  ),
                  GestureDetector(
                    onTap: () {
                      if (colorController.isDarkMode!) {
                        Get.find<BottomNavController>().isBottomBgBlack = false;
                        Get.find<BottomNavController>().update();
                      } else {
                        Get.find<BottomNavController>().isBottomBgBlack = true;
                        Get.find<BottomNavController>().update();
                      }
                      Get.to(() => const NotificationScreen());
                    },
                    child: Container(
                      // color: Colors.red,
                      margin: EdgeInsets.only(right: 5),
                      child: badges.Badge(
                        showBadge: (notificationController.notificationCount != 0 &&
                                notificationController.notificationCount != null)
                            ? true
                            : false,
                        position: badges.BadgePosition.topEnd(top: -08, end: -4),
                        badgeStyle: badges.BadgeStyle(
                          padding: EdgeInsets.all(05),
                        ),
                        badgeContent: GetBuilder<NotificationController>(builder: (c) {
                          return Padding(
                            padding: const EdgeInsets.all(1.0),
                            child: Text(
                              "${notificationController.notificationCount}",
                              style: TextStyle(fontSize: 08, color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                          );
                        }),
                        child: CircleAvatar(
                          radius: 21,
                          backgroundColor: theme.secondaryLightBlackColor,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 0),
                            child: Center(
                              child: Image.asset(
                                "assets/images/notification-white.png",
                                height: 22,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
          child: GetBuilder<ChatController>(
            builder: (C) {
              return Padding(
                padding: EdgeInsets.only(
                    bottom: global.commonPadding, left: global.commonPadding, right: global.commonPadding),
                child: chatController.isChatUserLoaded
                    ? chatController.userChats.isNotEmpty
                        ?
                        // Padding(
                        //     padding: const EdgeInsets.only(top: 25),
                        //     child: RefreshIndicator(
                        //       onRefresh: () async {
                        //         chatController.isChatUserLoaded = false;
                        //         chatController.clearDataForLazyLoading();
                        //         chatController.getChatList(true);
                        //       },
                        //       child: ListView.builder(
                        //           itemCount: chatController.userChats.length,
                        //           padding: EdgeInsets.zero,
                        //           // shrinkWrap: true,
                        //           itemBuilder: (BuildContext context, int index) {
                        //             return Padding(
                        //               padding: EdgeInsets.only(bottom: 25, top: 0),
                        //               child: Row(
                        //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //                 children: [
                        //                   Row(
                        //                     children: [
                        //                       Center(
                        //                           child: CommonMeetUserWidget(
                        //                         percentage: chatController
                        //                             .userChats[index].compatibilityPercentage,
                        //                         radius: 30,
                        //                         isFromMeet: false,
                        //                         isOnline: chatController.userChats[index].isOnline,
                        //                       )),
                        //                       Padding(
                        //                         padding: EdgeInsets.only(left: 15),
                        //                         child: Column(
                        //                           crossAxisAlignment: CrossAxisAlignment.start,
                        //                           children: [
                        //                             Text(
                        //                               "${chatController.userChats[index].firstName}",
                        //                               style: Theme.of(context)
                        //                                   .primaryTextTheme
                        //                                   .titleMedium!
                        //                                   .copyWith(fontWeight: FontWeight.w500),
                        //                             ),
                        //                             GetBuilder<ChatController>(builder: (c) {
                        //                               return Container(
                        //                                 constraints: BoxConstraints(
                        //                                     maxWidth: Get.width - 200),
                        //                                 // color: Colors.red,
                        //                                 child: Text(
                        //                                   (chatController.userChats[index]
                        //                                                   .messages?[0].text !=
                        //                                               "" &&
                        //                                           chatController.userChats[index]
                        //                                                   .messages?[0].text !=
                        //                                               null)
                        //                                       ? "${chatController.userChats[index].messages![0].text}"
                        //                                       : "Start chat",
                        //                                   style: Theme.of(context)
                        //                                       .textTheme
                        //                                       .displaySmall!,
                        //                                   maxLines: 1,
                        //                                   overflow: TextOverflow.ellipsis,
                        //                                 ),
                        //                               );
                        //                             })
                        //                           ],
                        //                         ),
                        //                       )
                        //                     ],
                        //                   ),
                        //                   GestureDetector(
                        //                     onTap: () {
                        //                       Get.to(() => ChatDetailScreen(
                        //                                 userFk: chatController
                        //                                             .userChats[index].user2Fk !=
                        //                                         global.user!.userId
                        //                                     ? chatController
                        //                                         .userChats[index].user2Fk
                        //                                     : chatController
                        //                                         .userChats[index].user1Fk,
                        //                                 userName: chatController
                        //                                     .userChats[index].firstName,
                        //                                 userProfile: chatController
                        //                                     .userChats[index].profilePhotoUrl,
                        //                                 chatFk: chatController
                        //                                     .userChats[index].numberId,
                        //                                 compatibilityPercentage: chatController
                        //                                     .userChats[index]
                        //                                     .compatibilityPercentage,
                        //                               ))!
                        //                           .then(
                        //                         (value) async {
                        //                           chatController.isChatUserLoaded = false;
                        //                           // chatController.update();
                        //                           chatController.clearDataForLazyLoading();
                        //                           await chatController.getChatList(true);
                        //                           chatController.isChatUserLoaded = true;
                        //                           chatController.update();
                        //                         },
                        //                       );
                        //                     },
                        //                     child: Container(
                        //                       height: 40,
                        //                       width: 40,
                        //                       // padding: EdgeInsets.only(top: 07, bottom: 07, left: 15, right: 15),
                        //                       child: Center(
                        //                         child: Image.asset(
                        //                           colorController.isDarkMode!
                        //                               ? "assets/images/directionRightWhite.png"
                        //                               : "assets/images/direction-right 01.png",
                        //                           height: 25,
                        //                         ),
                        //                       ),
                        //                       decoration: BoxDecoration(
                        //                           shape: BoxShape.circle,
                        //                           color: theme.getCommonGreyBGColor()),
                        //                     ),
                        //                   )
                        //                 ],
                        //               ),
                        //             );
                        //           }),
                        //     ),
                        //   )
                        Column(
                            children: [
                              // Background refresh indicator
                              if (chatController.isBackgroundRefreshing)
                                Container(
                                  width: 250,
                                  margin: const EdgeInsets.only(bottom: 10, top: 10),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Theme.of(context).primaryColor.withOpacity(0.1),
                                        Theme.of(context).primaryColor.withOpacity(0.05),
                                      ],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Theme.of(context).primaryColor.withOpacity(0.2),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        height: 16,
                                        width: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            Theme.of(context).primaryColor,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        "Refreshing chats...",
                                        style: TextStyle(
                                          color: Theme.of(context).primaryColor,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 25),
                                  child: RefreshIndicator(
                                    onRefresh: () async {
                                      chatController.isChatUserLoaded = false;
                                      chatController.clearDataForLazyLoading();
                                      chatController.getChatList(true);
                                    },
                                    child: ListView.builder(
                                        itemCount: chatController.userChats.length,
                                        padding: EdgeInsets.zero,
                                        // shrinkWrap: true,
                                        itemBuilder: (BuildContext context, int index) {
                                          final chatItem = chatController.userChats[index];
                                          return Dismissible(
                                            key: Key(chatItem.chatId.toString()), // Unique key for each item
                                            confirmDismiss: (direction) async {
                                              return await deleteChatConfirmationDialog(
                                                  chatController.userChats[index].chatId!);
                                            },
                                            onDismissed: (direction) async {
                                              global.showOnlyLoaderDialog(context);
                                              await chatController.deleteChat(chatController.userChats[index].chatId!);
                                              global.hideLoader();
                                              // This callback is called when the item is dismissed.
                                              // You can implement your delete logic here.
                                              // chatController.deleteChat(chatItem
                                              //     .numberId); // Example delete function

                                              // You might want to show a snackbar to undo the deletion
                                              // ScaffoldMessenger.of(context)
                                              //     .showSnackBar(
                                              //   SnackBar(
                                              //     content: Text(
                                              //         "${chatItem.firstName} dismissed"),
                                              //     action: SnackBarAction(
                                              //       label: "Undo",
                                              //       onPressed: () {
                                              //         // Implement undo logic here if needed
                                              //         chatController.undoDelete(index,
                                              //             chatItem); // Example undo function
                                              //       },
                                              //     ),
                                              //   ),
                                              // );
                                            },
                                            // Background for a right swipe (from left-to-right)
                                            background: Container(
                                              color: Colors.red,
                                              padding: const EdgeInsets.symmetric(horizontal: 20),
                                              alignment: Alignment.centerLeft,
                                              child: const Icon(
                                                Icons.delete,
                                                color: Colors.white,
                                              ),
                                            ),

                                            // Background for a left swipe (from right-to-left)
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
                                              padding: EdgeInsets.only(bottom: 25, top: 0),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Center(
                                                          child: CommonMeetUserWidget(
                                                        percentage:
                                                            chatItem.compatibilityPercentage?.round().toDouble(),
                                                        radius: 30,
                                                        isFromMeet: false,
                                                        isOnline: chatItem.isOnline,
                                                        imageUrl: chatItem.profilePhotoUrl,
                                                      )),
                                                      Padding(
                                                        padding: EdgeInsets.only(left: 15),
                                                        child: Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              "${chatItem.firstName}",
                                                              style: Theme.of(context)
                                                                  .primaryTextTheme
                                                                  .titleMedium!
                                                                  .copyWith(fontWeight: FontWeight.w500),
                                                            ),
                                                            GetBuilder<ChatController>(builder: (c) {
                                                              return Container(
                                                                constraints: BoxConstraints(maxWidth: Get.width - 200),
                                                                // color: Colors.red,
                                                                child: Text(
                                                                  (chatItem.latestMessageText != null &&
                                                                          chatItem.latestMessageText != "")
                                                                      ? "${chatItem.latestMessageText}"
                                                                      : "Start chat",
                                                                  style: Theme.of(context).textTheme.displaySmall!,
                                                                  maxLines: 1,
                                                                  overflow: TextOverflow.ellipsis,
                                                                ),
                                                              );
                                                            })
                                                          ],
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                  GestureDetector(
                                                    onTap: () {
                                                      Get.to(() => ChatDetailScreen(
                                                                userFk: chatItem.user2Fk != global.user!.userId
                                                                    ? chatItem.user2Fk
                                                                    : chatItem.user1Fk,
                                                                userName: chatItem.firstName,
                                                                userProfile: chatItem.profilePhotoUrl,
                                                                chatFk: chatItem.chatId,
                                                                compatibilityPercentage:
                                                                    chatItem.compatibilityPercentage,
                                                                isMatch: chatItem.isMatch,
                                                              ))!
                                                          .then(
                                                        (value) async {
                                                          if (value != null) {
                                                            // Handle the returned value
                                                            print("Last message: ${value['lastMessage']}");
                                                            chatController.userChats[index].latestMessageText =
                                                                value['lastMessage'];
                                                            chatController.update();
                                                          }
                                                          // chatController
                                                          //         .isChatUserLoaded =
                                                          //     false;
                                                          // // chatController.update();
                                                          // chatController
                                                          //     .clearDataForLazyLoading();
                                                          // await chatController
                                                          //     .getChatList(true);
                                                          // chatController
                                                          //         .isChatUserLoaded =
                                                          //     true;
                                                          // chatController.update();
                                                        },
                                                      );
                                                    },
                                                    child: Container(
                                                      height: 40,
                                                      width: 40,
                                                      // padding: EdgeInsets.only(top: 07, bottom: 07, left: 15, right: 15),
                                                      child: Center(
                                                        child: Image.asset(
                                                          colorController.isDarkMode!
                                                              ? "assets/images/directionRightWhite.png"
                                                              : "assets/images/direction-right 01.png",
                                                          height: 25,
                                                        ),
                                                      ),
                                                      decoration: BoxDecoration(
                                                          shape: BoxShape.circle, color: theme.getCommonGreyBGColor()),
                                                    ),
                                                  )
                                                ],
                                              ),
                                            ),
                                          );
                                        }),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 40),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    colorController.isDarkMode!
                                        ? "assets/images/chatWhite.png"
                                        : "assets/images/chatBlack.png",
                                    height: 70,
                                    color: Get.find<ColorController>().isDarkMode == true
                                        ? Colors.white70
                                        : Colors.black54,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    "No conversation yet.",
                                    style: TextStyle(
                                        color: Get.find<ColorController>().isDarkMode == true
                                            ? Colors.white70
                                            : Colors.black),
                                  ),
                                  const SizedBox(height: 40),
                                  PrimaryButton(
                                    text: "Invite Friends",
                                    voidCallback: () {
                                      showInvitationDialog();
                                    },
                                    width: double.infinity,
                                  ),
                                  const SizedBox(height: 15),
                                  SecondaryButton(
                                    text: "Meet New People",
                                    voidCallback: () {
                                      Get.find<BottomNavController>().currentIndex = 2;
                                      Get.find<BottomNavController>().update();
                                    },
                                    width: double.infinity,
                                  ),
                                ],
                              ),
                            ),
                          )
                    : Center(
                        child: CircularProgressIndicator(),
                      ),
              );
            },
          ),
        ),
        // bottomNavigationBar: BottomNavScreen(3),
      ),
    );
  }
}
