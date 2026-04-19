import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/screens/add_match_user_screen.dart';
import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/screens/compatibility_screen.dart';
import 'package:onneai_app/screens/invitation_successfull_screen.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/widgets/common_circalavatar.dart';
import 'package:onneai_app/widgets/common_dialog.dart';
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/common_match_user_widget.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';
import 'package:onneai_app/widgets/common_curve.dart';
import 'package:onneai_app/widgets/primary_secondary_button.dart';
import 'package:onneai_app/widgets/common_dialog2.dart';

// ignore: must_be_immutable
class BlockedUsersScreen extends StatefulWidget {
  // BlockedUsersScreen({super.key, a, o}) : super(a: a, o: o, r: 'BlockedUsersScreen');
  const BlockedUsersScreen({super.key});

  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  SplashController splashController = Get.put(SplashController());
  ColorController colorController = Get.find<ColorController>();
  MatchController matchController = Get.find<MatchController>();
  ProfileController profileController = Get.find<ProfileController>();
  LifeCycleController lifeCycleController = Get.put(LifeCycleController());
  ScrollController scrollController = ScrollController();

  @override
  void initState() {
    paginateTaskForBlockedUsers();
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      init();
    });
  }

  unblockConfirmationDialog(int blockedContactFk, String? userName) {
    return showDialog(
      context: context,
      builder: (context) {
        return CommonDialog(
          subTitleText: "Are you sure you want to unblock $userName?",
          titleText: "Unblock User",
          primaryButtonText: "Unblock",
          secondaryButtonText: "Cancel",
          voidCallbackForPrimaryButton: () async {
            Get.back();
            
            // Optimistic UI update - remove user from blocked list immediately
            profileController.removeUserFromBlockedList(blockedContactFk);
            
            // Unblock user in background
            profileController.unBlockUser(blockedContactFk, userName!);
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

  void paginateTaskForBlockedUsers() {
    scrollController.addListener(() async {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent &&
          !profileController.isDataActuallyLoadingForFirstTimeForBlockedUsers! &&
          !profileController.isAllDataLoadedForBlockedUsers) {
        profileController.isMoreDataAvailablForBlockedUsers = true;
        profileController.isDataActuallyLoadingForFirstTimeForBlockedUsers = true;
        profileController.update();
        profileController.pageNumberForBlockedUsers++;
        await profileController.getBlockedUsers(true, global.user!.userId!,
            searchText: profileController.cBlockedUserSearch.text);
        profileController.isDataActuallyLoadingForFirstTimeForBlockedUsers = false;
        profileController.update();
      }
    });
  }

  Future init() async {
    profileController.cBlockedUserSearch.text = "";
    profileController.clearDataForLazyLoadingForBlockedUsers();
    profileController.getBlockedUsers(false, global.user!.userId!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                        "BLOCKED ACCOUNTS",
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
                    bottom: global.commonPadding, left: global.commonPadding, right: global.commonPadding, top: 35),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      "You can block people anytime from their profiles.",
                      style: Theme.of(context).primaryTextTheme.labelSmall,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 15),
                      child: CommonTextFormField(
                        focusNode: profileController.fBlockedUser,
                        controller: profileController.cBlockedUserSearch,
                        onChanged: (p0) {
                          EasyDebounce.debounce(
                              'my-debouncer', // <-- An ID for this particular debouncer
                              const Duration(milliseconds: 500), // <-- The debounce duration
                              () async {
                            profileController.clearDataForLazyLoadingForBlockedUsers();
                            profileController.getBlockedUsers(false, global.user!.userId!, searchText: p0);
                          });
                          if (p0 == "") {
                            profileController.fBlockedUser.unfocus();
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
                        borderRadius: 16,
                        focusBorderColor: colorController.isDarkMode!
                            ? const Color(0xFFF6F6F6).withOpacity(0.04)
                            : const Color(0xFFF6F6F6),
                        enableBorderColor: colorController.isDarkMode!
                            ? const Color(0xFFF6F6F6).withOpacity(0.04)
                            : const Color(0xFFF6F6F6),
                        fillColor: colorController.isDarkMode!
                            ? const Color(0xFFF6F6F6).withOpacity(0.04)
                            : const Color(0xFFF6F6F6).withOpacity(0.4),
                        hintText: "Search here...",
                      ),
                    ),
                    Expanded(
                      child: GetBuilder<ProfileController>(builder: (c) {
                        return profileController.isBlockedUsersLoaded
                            ? profileController.blockedUsers.isNotEmpty
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 25),
                                    child: RefreshIndicator(
                                      onRefresh: () async {
                                        profileController.clearDataForLazyLoadingForBlockedUsers();
                                        profileController.getBlockedUsers(false, global.user!.userId!,
                                            searchText: profileController.cBlockedUserSearch.text);
                                      },
                                      child: ListView.builder(
                                          controller: scrollController,
                                          padding: EdgeInsets.zero,
                                          itemCount: profileController.blockedUsers.length,
                                          shrinkWrap: true,
                                          itemBuilder: (BuildContext context, int index) {
                                            return Column(
                                              children: [
                                                Padding(
                                                  padding: const EdgeInsets.only(bottom: 25, top: 0),
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          CommonCircalAvatar(
                                                            image:
                                                                profileController.blockedUsers[index].profilePhotoUrl,
                                                            isOnline: profileController.blockedUsers[index].isOnline,
                                                          ),
                                                          Padding(
                                                            padding: const EdgeInsets.only(left: 15),
                                                            child: Column(
                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                              children: [
                                                                Text(
                                                                  "${profileController.blockedUsers[index].name != "" ? profileController.blockedUsers[index].name : profileController.blockedUsers[index].firstName}",
                                                                  style: Theme.of(context)
                                                                      .primaryTextTheme
                                                                      .titleMedium!
                                                                      .copyWith(fontWeight: FontWeight.w500),
                                                                ),
                                                                (profileController.blockedUsers[index].email != "" &&
                                                                        profileController.blockedUsers[index].email !=
                                                                            null)
                                                                    ? Container(
                                                                        // color: Colors.red,
                                                                        constraints:
                                                                            const BoxConstraints(maxWidth: 150),
                                                                        child: Text(
                                                                          // "Includes other accounts they may have or create",
                                                                          profileController.blockedUsers[index].email ??
                                                                              "",
                                                                          style:
                                                                              Theme.of(context).textTheme.displaySmall!,
                                                                          overflow: TextOverflow.ellipsis,
                                                                          maxLines: 2,
                                                                        ),
                                                                      )
                                                                    : SizedBox()
                                                              ],
                                                            ),
                                                          )
                                                        ],
                                                      ),
                                                      GestureDetector(
                                                        onTap: () {
                                                          unblockConfirmationDialog(
                                                              profileController.blockedUsers[index].blockedContactFk ??
                                                                  0,
                                                              profileController.blockedUsers[index].name != ""
                                                                  ? profileController.blockedUsers[index].name!
                                                                  : profileController.blockedUsers[index].firstName!);
                                                          // profileController.unBlockUser(profileController.blockedUsers[index].userFk!, profileController.followees[index].name != "" ? profileController.followees[index].name! : profileController.followees[index].firstName!);
                                                        },
                                                        child: Container(
                                                          padding: const EdgeInsets.only(
                                                              top: 07, bottom: 07, left: 15, right: 15),
                                                          child: Center(
                                                            child: Text(
                                                              "Unblock",
                                                              style: Theme.of(context).textTheme.labelMedium,
                                                            ),
                                                          ),
                                                          decoration: BoxDecoration(
                                                              borderRadius: BorderRadius.circular(50),
                                                              color: theme.getCommonGreyBGColor()),
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                ),
                                                profileController.isMoreDataAvailablForBlockedUsers == true &&
                                                        !profileController.isAllDataLoadedForBlockedUsers &&
                                                        index + 1 == profileController.blockedUsers.length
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
                                            "No blocked users yet.",
                                            style: TextStyle(
                                                color: Get.find<ColorController>().isDarkMode == true
                                                    ? Colors.white70
                                                    : Colors.black),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                            : const Center(
                                child: CircularProgressIndicator(),
                              );
                      }),
                    )
                  ],
                ),
              );
            },
          )),
      bottomNavigationBar: BottomNavScreen(
        currentIndex: Get.find<BottomNavController>().currentIndex,
      ),
    );
  }
}
