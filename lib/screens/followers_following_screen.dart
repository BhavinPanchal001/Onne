// ignore_for_file: use_build_context_synchronously

import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/home_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/screens/chat_detail_screen.dart';
import 'package:onneai_app/screens/main_bottom_screen.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/screens/profile_screen.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/common_circalavatar.dart';
import 'package:onneai_app/widgets/common_dialog.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';
import 'package:onneai_app/widgets/common_curve.dart';
import 'package:onneai_app/widgets/common_dialog2.dart';
import 'package:onneai_app/widgets/primary_button.dart';

// ignore: must_be_immutable
class FollowersFollowingScreen extends StatefulWidget {
  // FollowersFollowingScreen({super.key, a, o}) : super(a: a, o: o, r: 'FollowersFollowingScreen');
  final int? userFK;
  final String? name;
  final int? selectedTab;
  FollowersFollowingScreen({super.key, this.userFK, this.name, this.selectedTab});

  @override
  State<FollowersFollowingScreen> createState() => _FollowersFollowingScreenState();
}

class _FollowersFollowingScreenState extends State<FollowersFollowingScreen> with SingleTickerProviderStateMixin {
  TabController? tabController;
  ColorController colorController = Get.find<ColorController>();
  ProfileController profileController = Get.find<ProfileController>();
  LifeCycleController lifeCycleController = Get.put(LifeCycleController());
  ScrollController scrollControllerForFollowees = ScrollController();
  ChatController chatController = Get.find<ChatController>();
  ScrollController scrollControllerForFollowers = ScrollController();
  void paginateTaskForFollowees() {
    scrollControllerForFollowees.addListener(() async {
      if (scrollControllerForFollowees.position.pixels == scrollControllerForFollowees.position.maxScrollExtent &&
          !profileController.isDataActuallyLoadingForFirstTimeForFollowees &&
          !profileController.isAllDataLoadedForFollowees) {
        profileController.isMoreDataAvailableForFollowees = true;
        profileController.isDataActuallyLoadingForFirstTimeForFollowees = true;
        profileController.update();
        profileController.pageNumberForFollowees++;
        await profileController.getFolloweesFromAPI(true, widget.userFK!,
            searchText: profileController.cFollowersSearch.text);
        profileController.isDataActuallyLoadingForFirstTimeForFollowees = false;
        profileController.update();
      }
    });
  }

  unFollowConfirmationDialog(int followeesId, String? userName) {
    return showDialog(
      context: context,
      builder: (context) {
        return CommonDialog(
          subTitleText: "Are you sure you want to unfollow $userName?",
          titleText: "UnFollow User",
          primaryButtonText: "Unfollow",
          secondaryButtonText: "Cancel",
          voidCallbackForPrimaryButton: () async {
            Get.back();
            
            // Optimistic UI update - remove user from followees list immediately
            profileController.removeUserFromFolloweesList(followeesId);
            
            // Unfollow user in background
            await profileController.unFollowUser(followeesId, userName!);
          },
          voidCallbackForSecondayButton: () {
            Get.back();
          },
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

  void paginateTaskForFollowers() {
    scrollControllerForFollowers.addListener(() async {
      if (scrollControllerForFollowers.position.pixels == scrollControllerForFollowers.position.maxScrollExtent &&
          !profileController.isDataActuallyLoadingForFirstTimeForFollowers &&
          !profileController.isAllDataLoadedForFollowers) {
        profileController.isMoreDataAvailableForFollowers = true;
        profileController.isDataActuallyLoadingForFirstTimeForFollowers = true;
        profileController.update();
        profileController.pageNumberForFollowers++;
        await profileController.getFollowersFromAPI(true, widget.userFK!,
            searchText: profileController.cFollowersSearch.text);
        profileController.isDataActuallyLoadingForFirstTimeForFollowers = false;
        profileController.update();
      }
    });
  }

  @override
  void initState() {
    paginateTaskForFollowees();
    paginateTaskForFollowers();
    profileController.currentTabIndex = 0;
    tabController = TabController(length: 2, vsync: this);
    tabController!.addListener(
      () {
        print("Tab changed");
        profileController.currentTabIndex = tabController!.index;
        profileController.update();
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      tabController!.animateTo(widget.selectedTab!);
      init();
    });
    super.initState();
  }

  Future init() async {
    profileController.clearDataForLazyLoadingForFollwees();
    profileController.getFolloweesFromAPI(false, widget.userFK!);
    profileController.clearDataForLazyLoadingForFollowers();
    profileController.cFollowersSearch.text = "";
    profileController.cFollowersSearch.text = "";
    profileController.getFollowersFromAPI(false, widget.userFK!);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        print("global.generalPayload " + global.generalPayload.toString());
        if (global.generalPayload != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => MainBottomScreen()),
          );
          global.generalPayload = null;
          return false;
        } else {
          return true;
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).primaryColorLight,
        body: CommonCurve(
            appbarWidget: Padding(
              padding: EdgeInsets.only(top: 15, left: global.commonPadding, right: global.commonPadding),
              child: Center(
                child: Stack(
                  alignment: Alignment.centerLeft,
                  // mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Center(
                      child: Container(
                        child: Text(
                          "${widget.name}",
                          style: Theme.of(context).appBarTheme.titleTextStyle!.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      child: GestureDetector(
                        onTap: () {
                          Get.back();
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
                    ),
                  ],
                ),
              ),
            ),
            child: GetBuilder<MatchController>(
              builder: (C) {
                return Padding(
                  padding: EdgeInsets.only(
                      bottom: global.commonPadding, left: global.commonPadding, right: global.commonPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      GetBuilder<ProfileController>(
                        builder: (c) {
                          return Container(
                            margin: const EdgeInsets.only(left: 0, right: 0, top: 25),
                            width: Get.width,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      if (profileController.currentTabIndex != 0) {
                                        profileController.currentTabIndex = 0;
                                        profileController.update();
                                        tabController!.animateTo(0);
                                        setState(() {});
                                      }
                                    },
                                    child: Container(
                                      height: 45,
                                      decoration: BoxDecoration(
                                          gradient: profileController.currentTabIndex == 0
                                              ? global.getCommonGradient()
                                              : null,
                                          borderRadius: BorderRadius.circular(50),
                                          color: profileController.currentTabIndex == 0
                                              ? Theme.of(context).primaryColor
                                              :
                                              //  colorController.isDarkMode!
                                              //     ? Color(0xFF29294C)
                                              //     : const Color(0xFFF3F3F5)
                                              theme.getCommonGreyBGColor()),
                                      child: Center(
                                          child: Text(
                                        "Following",
                                        style: Theme.of(context).primaryTextTheme.labelSmall!.copyWith(
                                            color: profileController.currentTabIndex == 0 ? Colors.white : null,
                                            fontWeight: FontWeight.w500),
                                      )),
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 15,
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      if (profileController.currentTabIndex != 1) {
                                        Get.height;
                                        tabController!.animateTo(1);
                                        profileController.currentTabIndex = 1;
                                        profileController.update();

                                        Get.height;
                                      }
                                    },
                                    child: Container(
                                      height: 45,
                                      decoration: BoxDecoration(
                                          gradient: profileController.currentTabIndex == 1
                                              ? global.getCommonGradient()
                                              : null,
                                          borderRadius: BorderRadius.circular(50),
                                          color: profileController.currentTabIndex == 1
                                              ? Theme.of(context).primaryColor
                                              :
                                              //  colorController.isDarkMode!
                                              //     ? Color(0xFF29294C)
                                              //     : const Color(0xFFF3F3F5)
                                              theme.getCommonGreyBGColor()),
                                      child: Center(
                                          child: Text(
                                        "Followers",
                                        style: Theme.of(context).primaryTextTheme.labelSmall!.copyWith(
                                            color: profileController.currentTabIndex == 1 ? Colors.white : null,
                                            fontWeight: FontWeight.w500),
                                      )),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 25),
                        child: CommonTextFormField(
                          focusNode: profileController.fFollowersSearch,
                          controller: profileController.cFollowersSearch,
                          onChanged: (p0) {
                            if (profileController.currentTabIndex == 0) {
                              EasyDebounce.debounce(
                                  'my-debouncer', // <-- An ID for this particular debouncer
                                  Duration(milliseconds: 500), // <-- The debounce duration
                                  () async {
                                profileController.clearDataForLazyLoadingForFollwees();
                                profileController.getFolloweesFromAPI(false, widget.userFK!, searchText: p0);
                              });
                            } else {
                              EasyDebounce.debounce(
                                  'my-debouncer', // <-- An ID for this particular debouncer
                                  Duration(milliseconds: 500), // <-- The debounce duration
                                  () async {
                                profileController.clearDataForLazyLoadingForFollowers();
                                profileController.getFollowersFromAPI(false, widget.userFK!, searchText: p0);
                              });
                            }
                            if (p0 == "") {
                              profileController.fFollowersSearch.unfocus();
                            }
                          },
                          prefixIcon: Container(
                            width: 25,
                            height: 25,
                            child: Center(
                              child: Image.asset(
                                colorController.isDarkMode!
                                    ? "assets/images/searchWhite.png"
                                    : "assets/images/search.png",
                                height: 20,
                              ),
                            ),
                          ),
                          focusBorderColor:
                              colorController.isDarkMode! ? Color(0xFFF6F6F6).withOpacity(0.04) : Color(0xFFF6F6F6),
                          enableBorderColor:
                              colorController.isDarkMode! ? Color(0xFFF6F6F6).withOpacity(0.04) : Color(0xFFF6F6F6),
                          fillColor: colorController.isDarkMode!
                              ? Color(0xFFF6F6F6).withOpacity(0.04)
                              : Color(0xFFF6F6F6).withOpacity(0.4),
                          borderRadius: 16,
                          hintText: "Search here...",
                        ),
                      ),
                      Expanded(
                        child: TabBarView(controller: tabController, children: [
                          GetBuilder<ProfileController>(builder: (c) {
                            return profileController.isFolloweesLoaded
                                ? profileController.followees.isNotEmpty
                                    ? Padding(
                                        padding: const EdgeInsets.only(top: 25),
                                        child: RefreshIndicator(
                                          onRefresh: () async {
                                            profileController.clearDataForLazyLoadingForFollwees();
                                            profileController.getFolloweesFromAPI(false, widget.userFK!,
                                                searchText: profileController.cFollowersSearch.text);
                                          },
                                          child: ListView.builder(
                                              controller: scrollControllerForFollowees,
                                              padding: EdgeInsets.zero,
                                              itemCount: profileController.followees.length,
                                              shrinkWrap: true,
                                              itemBuilder: (BuildContext context, int index) {
                                                return Column(
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () async {
                                                        // global
                                                        //     .showOnlyLoaderDialog(
                                                        //         context);
                                                        // await profileController
                                                        //     .getGeneralProfileDetail(
                                                        //         profileController
                                                        //             .followees[
                                                        //                 index]
                                                        //             .followeeFk!);
                                                        // global.hideLoader();
                                                        Navigator.of(context)
                                                            .push(MaterialPageRoute(
                                                                builder: (context) => ProfileScreen(
                                                                      isForAnotherUser: true,
                                                                      name:
                                                                          profileController.followees[index].name != ""
                                                                              ? profileController.followees[index].name
                                                                              : profileController
                                                                                  .followees[index].firstName,
                                                                      userFK: profileController
                                                                          .followees[index].followeeFk!,
                                                                    )))
                                                            .then(
                                                          (value) {
                                                            profileController.clearDataForLazyLoadingForFollwees();
                                                            profileController.getFollowersFromAPI(false, widget.userFK!,
                                                                searchText: profileController.cFollowersSearch.text);
                                                            profileController.clearDataForLazyLoadingForFollowers();
                                                            profileController.getFolloweesFromAPI(false, widget.userFK!,
                                                                searchText: profileController.cFollowersSearch.text);
                                                          },
                                                        );
                                                      },
                                                      child: Padding(
                                                        padding: EdgeInsets.only(bottom: 25, top: 0),
                                                        child: Row(
                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                          children: [
                                                            Row(
                                                              children: [
                                                                CommonCircalAvatar(
                                                                  image: profileController
                                                                      .followees[index].profilePhotoUrl,
                                                                  isOnline: profileController.followees[index].isOnline,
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
                                                                          "${profileController.followees[index].name != "" ? profileController.followees[index].name : profileController.followees[index].firstName}",
                                                                          style: Theme.of(context)
                                                                              .primaryTextTheme
                                                                              .titleMedium!
                                                                              .copyWith(fontWeight: FontWeight.w500),
                                                                        ),
                                                                      ),
                                                                      global.user!.role == "Admin"
                                                                          ? Container(
                                                                              // color: Colors.red,
                                                                              constraints: BoxConstraints(
                                                                                  maxWidth: Get.width - 250),
                                                                              child: Text(
                                                                                profileController
                                                                                        .followees[index].email ??
                                                                                    "",
                                                                                style: Theme.of(context)
                                                                                    .textTheme
                                                                                    .displaySmall!,
                                                                              ),
                                                                            )
                                                                          : SizedBox()
                                                                    ],
                                                                  ),
                                                                )
                                                              ],
                                                            ),
                                                            Row(
                                                              children: [
                                                                GestureDetector(
                                                                  onTap: () async {
                                                                    global.showOnlyLoaderDialog(context);
                                                                    await chatController.getChatByUsers(
                                                                        global.user!.userId!,
                                                                        profileController.followees[index].followeeFk!);
                                                                    global.hideLoader();
                                                                    if (chatController.singleChatUser.chatId != null) {
                                                                      Get.to(() => ChatDetailScreen(
                                                                            userFk: chatController
                                                                                        .singleChatUser.user2Fk !=
                                                                                    global.user!.userId
                                                                                ? chatController.singleChatUser.user2Fk
                                                                                : chatController.singleChatUser.user1Fk,
                                                                            userName:
                                                                                chatController.singleChatUser.firstName,
                                                                            userProfile: chatController
                                                                                .singleChatUser.profilePhotoUrl,
                                                                            chatFk:
                                                                                chatController.singleChatUser.chatId,
                                                                            compatibilityPercentage: chatController
                                                                                .singleChatUser.compatibilityPercentage,
                                                                          ));
                                                                    } else {
                                                                      global.showOnlyLoaderDialog(context);
                                                                      await chatController.addChat(profileController
                                                                          .followees[index].followeeFk!);
                                                                      global.hideLoader();
                                                                      if (chatController.singleChatUser.chatId !=
                                                                          null) {
                                                                        Get.to(() => ChatDetailScreen(
                                                                              userFk: chatController
                                                                                          .singleChatUser.user2Fk !=
                                                                                      global.user!.userId
                                                                                  ? chatController
                                                                                      .singleChatUser.user2Fk
                                                                                  : chatController
                                                                                      .singleChatUser.user1Fk,
                                                                              userName: chatController
                                                                                  .singleChatUser.firstName,
                                                                              userProfile: chatController
                                                                                  .singleChatUser.profilePhotoUrl,
                                                                              chatFk:
                                                                                  chatController.singleChatUser.chatId,
                                                                              compatibilityPercentage: chatController
                                                                                  .singleChatUser
                                                                                  .compatibilityPercentage,
                                                                            ));
                                                                      }
                                                                    }
                                                                  },
                                                                  child: Container(
                                                                    padding: EdgeInsets.only(
                                                                        top: 07, bottom: 07, left: 15, right: 15),
                                                                    child: Center(
                                                                      child: Text(
                                                                        "Message",
                                                                        style: Theme.of(context).textTheme.labelMedium,
                                                                      ),
                                                                    ),
                                                                    decoration: BoxDecoration(
                                                                        borderRadius: BorderRadius.circular(50),
                                                                        color: theme.getCommonGreyBGColor()),
                                                                  ),
                                                                ),
                                                                widget.userFK == global.user!.userId
                                                                    ? GestureDetector(
                                                                        onTap: () async {
                                                                          // show dialog for unfollow user
                                                                          if (widget.userFK == global.user!.userId) {
                                                                            await unFollowConfirmationDialog(
                                                                                profileController
                                                                                    .followees[index].followeeFk!,
                                                                                profileController
                                                                                            .followees[index].name !=
                                                                                        ""
                                                                                    ? profileController
                                                                                        .followees[index].name
                                                                                    : profileController
                                                                                        .followees[index].firstName);
                                                                          }
                                                                        },
                                                                        child: Container(
                                                                            margin: EdgeInsets.only(left: 05),
                                                                            height:
                                                                                !colorController.isDarkMode! ? 17 : 25,
                                                                            width:
                                                                                !colorController.isDarkMode! ? 17 : 25,
                                                                            child: Image.asset(
                                                                              !colorController.isDarkMode!
                                                                                  ? "assets/images/more-horizontal2.png"
                                                                                  : "assets/images/more-horizontal.png",
                                                                              // color: colorController.getCommonGreyBGColor(),
                                                                            )))
                                                                    : const SizedBox()
                                                              ],
                                                            )
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    profileController.isMoreDataAvailableForFollowees == true &&
                                                            !profileController.isAllDataLoadedForFollowees &&
                                                            index + 1 == profileController.followees.length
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
                                                );
                                              }),
                                        ),
                                      )
                                    : Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Image.asset(
                                              colorController.isDarkMode!
                                                  ? "assets/images/profileWhite.png"
                                                  : "assets/images/profileBlack.png",
                                              height: 70,
                                              color: Get.find<ColorController>().isDarkMode == true
                                                  ? Colors.white70
                                                  : Colors.black54,
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.only(top: 15),
                                              child: Text(
                                                "No following yet.",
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
                          GetBuilder<ProfileController>(builder: (c) {
                            return profileController.isFollowersLoaded
                                ? profileController.followers.isNotEmpty
                                    ? Padding(
                                        padding: const EdgeInsets.only(top: 25),
                                        child: RefreshIndicator(
                                          onRefresh: () async {
                                            profileController.clearDataForLazyLoadingForFollowers();
                                            profileController.getFollowersFromAPI(false, widget.userFK!,
                                                searchText: profileController.cFollowersSearch.text);
                                          },
                                          child: ListView.builder(
                                              controller: scrollControllerForFollowers,
                                              padding: EdgeInsets.zero,
                                              itemCount: profileController.followers.length,
                                              shrinkWrap: true,
                                              itemBuilder: (BuildContext context, int index) {
                                                return Column(
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () async {
                                                        // global.showOnlyLoaderDialog(context);
                                                        // await profileController.getGeneralProfileDetail(
                                                        //     profileController.followers[index].followerFk!);
                                                        // global.hideLoader();
                                                        Navigator.of(context)
                                                            .push(MaterialPageRoute(
                                                                builder: (context) => ProfileScreen(
                                                                      isForAnotherUser: true,
                                                                      name:
                                                                          profileController.followers[index].name != ""
                                                                              ? profileController.followers[index].name
                                                                              : profileController
                                                                                  .followers[index].firstName,
                                                                      userFK: profileController
                                                                          .followers[index].followerFk!,
                                                                    )))
                                                            .then(
                                                          (value) {
                                                            profileController.clearDataForLazyLoadingForFollwees();
                                                            profileController.getFolloweesFromAPI(false, widget.userFK!,
                                                                searchText: profileController.cFollowersSearch.text);
                                                            profileController.clearDataForLazyLoadingForFollowers();
                                                            profileController.getFollowersFromAPI(false, widget.userFK!,
                                                                searchText: profileController.cFollowersSearch.text);
                                                          },
                                                        );
                                                      },
                                                      child: Padding(
                                                        padding: EdgeInsets.only(bottom: 25, top: 0),
                                                        child: Row(
                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                          children: [
                                                            Row(
                                                              children: [
                                                                CommonCircalAvatar(
                                                                  image: profileController
                                                                      .followers[index].profilePhotoUrl,
                                                                  isOnline: profileController.followers[index].isOnline,
                                                                ),
                                                                Padding(
                                                                  padding: EdgeInsets.only(left: 15),
                                                                  child: Column(
                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                    children: [
                                                                      Container(
                                                                        constraints:
                                                                            BoxConstraints(maxWidth: Get.width - 250),
                                                                        child: Text(
                                                                          "${profileController.followers[index].name != "" ? profileController.followers[index].name : profileController.followers[index].firstName}",
                                                                          style: Theme.of(context)
                                                                              .primaryTextTheme
                                                                              .titleMedium!
                                                                              .copyWith(fontWeight: FontWeight.w500),
                                                                        ),
                                                                      ),
                                                                      global.user!.role == "Admin"
                                                                          ? Container(
                                                                              constraints: BoxConstraints(
                                                                                  maxWidth: Get.width - 250),
                                                                              child: Text(
                                                                                profileController
                                                                                        .followers[index].email ??
                                                                                    "",
                                                                                style: Theme.of(context)
                                                                                    .textTheme
                                                                                    .displaySmall!,
                                                                              ),
                                                                            )
                                                                          : SizedBox()
                                                                    ],
                                                                  ),
                                                                )
                                                              ],
                                                            ),
                                                            Row(
                                                              children: [
                                                                GestureDetector(
                                                                  onTap: () async {
                                                                    global.showOnlyLoaderDialog(context);
                                                                    await chatController.getChatByUsers(
                                                                        global.user!.userId!,
                                                                        profileController.followers[index].followerFk!);
                                                                    global.hideLoader();
                                                                    if (chatController.singleChatUser.chatId != null) {
                                                                      Get.to(() => ChatDetailScreen(
                                                                            userFk: chatController
                                                                                        .singleChatUser.user2Fk !=
                                                                                    global.user!.userId
                                                                                ? chatController.singleChatUser.user2Fk
                                                                                : chatController.singleChatUser.user1Fk,
                                                                            userName:
                                                                                chatController.singleChatUser.firstName,
                                                                            userProfile: chatController
                                                                                .singleChatUser.profilePhotoUrl,
                                                                            chatFk:
                                                                                chatController.singleChatUser.chatId,
                                                                            compatibilityPercentage: chatController
                                                                                .singleChatUser.compatibilityPercentage,
                                                                          ));
                                                                    } else {
                                                                      global.showOnlyLoaderDialog(context);
                                                                      await chatController.addChat(profileController
                                                                          .followers[index].followerFk!);
                                                                      global.hideLoader();
                                                                      if (chatController.singleChatUser.chatId !=
                                                                          null) {
                                                                        Get.to(() => ChatDetailScreen(
                                                                              userFk: chatController
                                                                                          .singleChatUser.user2Fk !=
                                                                                      global.user!.userId
                                                                                  ? chatController
                                                                                      .singleChatUser.user2Fk
                                                                                  : chatController
                                                                                      .singleChatUser.user1Fk,
                                                                              userName: chatController
                                                                                  .singleChatUser.firstName,
                                                                              userProfile: chatController
                                                                                  .singleChatUser.profilePhotoUrl,
                                                                              chatFk:
                                                                                  chatController.singleChatUser.chatId,
                                                                              compatibilityPercentage: chatController
                                                                                  .singleChatUser
                                                                                  .compatibilityPercentage,
                                                                            ));
                                                                      }
                                                                    }
                                                                  },
                                                                  child: Container(
                                                                    padding: EdgeInsets.only(
                                                                        top: 07, bottom: 07, left: 15, right: 15),
                                                                    child: Center(
                                                                      child: Text(
                                                                        "Message",
                                                                        style: Theme.of(context).textTheme.labelMedium,
                                                                      ),
                                                                    ),
                                                                    decoration: BoxDecoration(
                                                                        borderRadius: BorderRadius.circular(50),
                                                                        color: theme.getCommonGreyBGColor()),
                                                                  ),
                                                                ),
                                                                // GestureDetector(
                                                                //     onTap: () {
                                                                //       // show dialog for unfollow user
                                                                //     },
                                                                //     child: Container(
                                                                //         margin: EdgeInsets.only(left: 05),
                                                                //         height: !colorController.isDarkMode! ? 17 : 25,
                                                                //         width: !colorController.isDarkMode! ? 17 : 25,
                                                                //         child: Image.asset(
                                                                //           !colorController.isDarkMode! ? "assets/images/more-horizontal2.png" : "assets/images/more-horizontal.png",
                                                                //           // color: colorController.getCommonGreyBGColor(),
                                                                //         )))
                                                              ],
                                                            )
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    profileController.isMoreDataAvailableForFollowers == true &&
                                                            !profileController.isAllDataLoadedForFollowers &&
                                                            index + 1 == profileController.followers.length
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
                                                );
                                              }),
                                        ),
                                      )
                                    : Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Image.asset(
                                              colorController.isDarkMode!
                                                  ? "assets/images/profileWhite.png"
                                                  : "assets/images/profileBlack.png",
                                              height: 70,
                                              color: Get.find<ColorController>().isDarkMode == true
                                                  ? Colors.white70
                                                  : Colors.black54,
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.only(top: 15),
                                              child: Text(
                                                "No followers yet.",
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
                        ]),
                      )
                    ],
                  ),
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
