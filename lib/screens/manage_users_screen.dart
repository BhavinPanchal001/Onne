import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/manage_user_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/models/other_user_model.dart';

import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/screens/profile_screen.dart';
import 'package:onneai_app/widgets/common_circalavatar.dart';
import 'package:onneai_app/widgets/common_curve.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/common_dialog.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';

// ignore: must_be_immutable
class ManageUsersScreen extends StatefulWidget {
  // ManageUsersScreen({super.key, a, o}) : super(a: a, o: o, r: 'ManageUsersScreen');
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  ColorController colorController = Get.find<ColorController>();
  ScrollController scrollController = ScrollController();
  final _formKey = GlobalKey<FormState>();
  ManageUserController manageUserController = Get.find<ManageUserController>();

  showNotifiyUserDialog(List<int> userFKs, bool isForBulk, {String? userName}) {
    return showDialog(
      context: context,
      builder: (context) {
        return CommonDialog(
          subTitleText: isForBulk
              ? "Provide details for the notification message you'd like to send to selected users."
              : "Provide details for the notification message you'd like to send to $userName",
          titleText: "Notify user",
          primaryButtonText: "Notify",
          secondaryButtonText: "Cancel",
          voidCallbackForPrimaryButton: () async {
            if (_formKey.currentState!.validate()) {
              // Explicitly remove focus from the current scope
              FocusScope.of(context).unfocus();

              // Optional: Add a very small delay if unfocus() alone isn't enough
              // await Future.delayed(const Duration(milliseconds: 50)); // Try without delay first!

              Get.back(); // Now close the dialog/screen
              global.showOnlyLoaderDialog(context);
              try {
                // Add try-finally to ensure loader hides
                await manageUserController.notifyUser(userFKs, isForBulk, manageUserController.cNotification.text,
                    userName: userName);
              } finally {
                global.hideLoader();
              }
            }
          },
          voidCallbackForSecondayButton: () {
            Get.back();
          },
          secondaryWidget: Form(
            key: _formKey,
            child: Padding(
              padding: const EdgeInsets.only(top: 15),
              child: CommonTextFormField(
                textCapitalization: TextCapitalization.sentences,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter notification';
                  }
                  return null;
                },
                height: 120,
                hintText: "Notification details...",
                maxLines: 5,
                controller: manageUserController.cNotification,
              ),
            ),
          ),
        );
      },
    );
  }

  showSendPasswordResetDialog(List<String> userNames, bool isForBulk, {String? userName}) {
    return showDialog(
      context: context,
      builder: (context) {
        return CommonDialog(
          subTitleText: isForBulk
              ? "Are you sure about sending a password reset email to selected users?"
              : "Are you sure about sending a password reset email to $userName ?",
          titleText: "Send password reset",
          primaryButtonText: "Send Password Reset",
          secondaryButtonText: "Cancel",
          voidCallbackForPrimaryButton: () async {
            Get.back();
            global.showOnlyLoaderDialog(context);
            await manageUserController.sendPasswordReset(userNames, isForBulk, userName: userName);
            global.hideLoader();
          },
          voidCallbackForSecondayButton: () {
            Get.back();
          },
        );
      },
    );
  }

  showDeleteUserConfirmationDialog(List<int> userFks, bool isForBulk, {String? userName, int? selectedUserCount}) {
    return showDialog(
      context: context,
      builder: (context) {
        return CommonDialog(
          subTitleText: isForBulk
              ? "Are you sure you want to delete ${userFks.length} users?"
              : "Are you sure you want to delete $userName",
          titleText: "Delete user",
          primaryButtonText: "Delete",
          secondaryButtonText: "Cancel",
          voidCallbackForPrimaryButton: () async {
            Get.back();
            global.showOnlyLoaderDialog(context);
            await manageUserController.deleteManageUser(userFks, isForBulk, userName: userName);
            global.hideLoader();
          },
          voidCallbackForSecondayButton: () {
            Get.back();
          },
          primaryButtonBgColor: Colors.red,
        );
      },
    );
  }

  Future<void> manageUserSheet({String? userName, bool? isForBulk, List<int>? userFKs, List<String>? userNames}) async {
    return showModalBottomSheet(
        isScrollControlled: true,
        // constraints: BoxConstraints(maxHeight: 300),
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
                            color: colorController.isDarkMode!
                                ? Theme.of(context).primaryColorLight
                                : const Color(0xFFFAFAFA)),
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
                                manageUserController.cNotification.text = "";

                                manageUserController.update();
                                showNotifiyUserDialog(userFKs!, isForBulk!, userName: userName);
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 1,
                                      color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                    ),
                                    borderRadius: BorderRadius.circular(15)),
                                padding: EdgeInsets.all(08),
                                margin: EdgeInsets.only(top: 15),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                            height: 18,
                                            width: 18,
                                            child: Center(
                                                child: Image.asset(
                                              "assets/images/notification-ringing.png",
                                              color: colorController.isDarkMode! ? Colors.white : null,
                                            ))),
                                        Padding(
                                          padding: EdgeInsets.only(left: 15),
                                          child: Text(
                                            "Notify user",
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
                                showSendPasswordResetDialog(
                                  userNames!,
                                  isForBulk!,
                                  userName: userName,
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 1,
                                      color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                    ),
                                    borderRadius: BorderRadius.circular(15)),
                                padding: EdgeInsets.all(08),
                                margin: EdgeInsets.only(top: 15),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                            height: 16,
                                            width: 16,
                                            child: Center(
                                                child: Image.asset(
                                              "assets/images/Rectangle 96.png",
                                              color: colorController.isDarkMode! ? Colors.white : null,
                                            ))),
                                        Padding(
                                          padding: EdgeInsets.only(left: 15),
                                          child: Text(
                                            "Send password reset",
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
                                showDeleteUserConfirmationDialog(
                                  userFKs!,
                                  isForBulk!,
                                  userName: userName,
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 1,
                                      color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                    ),
                                    borderRadius: BorderRadius.circular(15)),
                                padding: EdgeInsets.all(08),
                                margin: EdgeInsets.only(top: 15),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                            height: 20,
                                            width: 20,
                                            child: Center(
                                                child: Image.asset(
                                              "assets/images/user-remove-red.png",
                                              color: colorController.isDarkMode! ? Colors.white : null,
                                            ))),
                                        Padding(
                                          padding: EdgeInsets.only(left: 15),
                                          child: Text(
                                            "Delete user",
                                            style: TextStyle(
                                                color: colorController.isDarkMode! ? Colors.red : Colors.red,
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
                      GestureDetector(
                        onTap: () {
                          Get.back();
                        },
                        child: Container(
                          margin: EdgeInsets.only(top: 10, left: 2, right: 2, bottom: 20),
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
                      )
                    ],
                  ),
                );
              },
            );
          });
        });
  }

  void paginateTask() {
    scrollController.addListener(() async {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent &&
          !manageUserController.isDataActuallyLoadingForFirstTime &&
          !manageUserController.isAllDataLoaded) {
        manageUserController.isMoreDataAvailable = true;
        manageUserController.isDataActuallyLoadingForFirstTime = true;
        manageUserController.update();
        manageUserController.pageNumber++;
        await manageUserController.getManageUsers(true, global.user!.userId!,
            searchText: manageUserController.cSearch.text);
        manageUserController.isDataActuallyLoadingForFirstTime = false;
        manageUserController.update();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    paginateTask();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      init();
    });
  }

  Future init() async {
    manageUserController.cSearch.text = "";
    manageUserController.selectedUsers = [];
    manageUserController.clearDataForLazyLoading();
    manageUserController.getManageUsers(false, global.user!.userId!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColorLight,
      body: CommonCurve(
          appbarWidget: Padding(
            padding: EdgeInsets.only(top: 15, left: global.commonPadding, right: global.commonPadding),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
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
                      Padding(
                        padding: const EdgeInsets.only(left: 15),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "MANAGE USERS",
                              style: Theme.of(context).appBarTheme.titleTextStyle!.copyWith(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GetBuilder<ManageUserController>(builder: (c) {
                            return GestureDetector(
                              onTap: () {
                                manageUserController.isAllSelected = !manageUserController.isAllSelected;
                                manageUserController.update();
                                if (manageUserController.isAllSelected) {
                                  List<int> allUsers =
                                      manageUserController.manageUsers.map((e) => e.numberId!).toList();
                                  manageUserController.selectedUsers = manageUserController.manageUsers;
                                  manageUserController.manageUsers.map(
                                    (e) {
                                      e.isSelected = true;
                                    },
                                  ).toList();
                                } else {
                                  manageUserController.selectedUsers = [];
                                  manageUserController.manageUsers.map(
                                    (e) {
                                      e.isSelected = false;
                                    },
                                  ).toList();
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.only(top: 14, bottom: 14, left: 15, right: 15),
                                child: Center(
                                  child: Text(
                                    manageUserController.isAllSelected ? "Cancel" : "Select all",
                                    style: TextStyle(fontSize: 14, color: Colors.white),
                                  ),
                                ),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(50), color: theme.secondaryLightBlackColor),
                              ),
                            );
                          }),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          if (manageUserController.manageUsers.indexWhere((element) => element.isSelected == true) !=
                              -1) {
                            manageUserController.fSearch.unfocus();
                            manageUserSheet(
                              isForBulk: true,
                              // userFKs: manageUserController.manageUsers
                              //     .where((element) => element.isSelected == true)
                              //     .map((e) => e.numberId ?? 0)
                              //     .toList(),
                              userFKs: manageUserController.selectedUsers.map((e) => e.numberId ?? 0).toList(),
                              // userNames: manageUserController.manageUsers
                              //     .where((element) => element.isSelected == true)
                              //     .map((e) => e.email ?? "")
                              //     .toList(),
                              userNames: manageUserController.selectedUsers.map((e) => e.email ?? "").toList(),
                            );
                          }
                          // if (manageUserController.isAllSelected) {
                          // }
                        },
                        child: Container(
                          margin: EdgeInsets.only(left: 5),
                          height: 42,
                          width: 42,
                          // padding: EdgeInsets.only(top: 15, bottom: 15, left: 15, right: 15),
                          child: Center(
                            child: Container(
                              height: 20,
                              width: 20,
                              child: Image.asset(
                                "assets/images/moreHorizontalWhite.png",
                              ),
                            ),
                          ),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.secondaryLightBlackColor,
                          ),
                        ),
                      )
                    ],
                  )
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
                    Padding(
                      padding: const EdgeInsets.only(top: 25),
                      child: CommonTextFormField(
                        controller: manageUserController.cSearch,
                        focusNode: manageUserController.fSearch,
                        onChanged: (p0) {
                          EasyDebounce.debounce(
                              'my-debouncer', // <-- An ID for this particular debouncer
                              const Duration(milliseconds: 500), // <-- The debounce duration
                              () async {
                            manageUserController.clearDataForLazyLoading();
                            manageUserController.getManageUsers(false, global.user!.userId!, searchText: p0);
                          });
                          if (p0 == "") {
                            manageUserController.fSearch.unfocus();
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
                        focusBorderColor:
                            colorController.isDarkMode! ? Color(0xFFF6F6F6).withOpacity(0.04) : Color(0xFFF6F6F6),
                        enableBorderColor:
                            colorController.isDarkMode! ? Color(0xFFF6F6F6).withOpacity(0.04) : Color(0xFFF6F6F6),
                        fillColor: colorController.isDarkMode!
                            ? Color(0xFFF6F6F6).withOpacity(0.04)
                            : Color(0xFFF6F6F6).withOpacity(0.4),
                        hintText: "Search here...",
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 25),
                        child: RefreshIndicator(
                          onRefresh: () async {
                            manageUserController.clearDataForLazyLoading();
                            manageUserController.getManageUsers(false, global.user!.userId!,
                                searchText: manageUserController.cSearch.text);
                          },
                          child: GetBuilder<ManageUserController>(builder: (c) {
                            return manageUserController.isManageUsersLoaded
                                ? manageUserController.manageUsers.isNotEmpty
                                    ? ListView.builder(
                                        controller: scrollController,
                                        padding: EdgeInsets.zero,
                                        itemCount: manageUserController.manageUsers.length,
                                        shrinkWrap: true,
                                        itemBuilder: (BuildContext context, int index) {
                                          return Column(
                                            children: [
                                              Padding(
                                                padding: EdgeInsets.only(bottom: 25, top: 0),
                                                child: GetBuilder<ManageUserController>(builder: (c) {
                                                  return Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      GestureDetector(
                                                        onTap: () {
                                                          manageUserController.manageUsers[index].isSelected =
                                                              !manageUserController.manageUsers[index].isSelected!;
                                                          manageUserController.update();
                                                          if (manageUserController.manageUsers.indexWhere(
                                                                  (element) => element.isSelected == false) !=
                                                              -1) {
                                                            manageUserController.isAllSelected = false;
                                                          } else {
                                                            manageUserController.isAllSelected = true;
                                                          }
                                                          if (manageUserController.manageUsers[index].isSelected ??
                                                              false) {
                                                            manageUserController.selectedUsers
                                                                .add(manageUserController.manageUsers[index]);
                                                          } else {
                                                            manageUserController.selectedUsers.removeWhere(
                                                              (element) {
                                                                return element.numberId ==
                                                                    manageUserController.manageUsers[index].numberId!;
                                                              },
                                                            );
                                                          }
                                                          manageUserController.update();
                                                        },
                                                        child: Row(
                                                          children: [
                                                            Container(
                                                              margin: EdgeInsets.only(right: 15),
                                                              height: 20,
                                                              width: 20,
                                                              decoration: BoxDecoration(
                                                                color:
                                                                    manageUserController.manageUsers[index].isSelected!
                                                                        ? Theme.of(context).primaryColor
                                                                        : null,
                                                                shape: BoxShape.circle,
                                                                border: Border.all(
                                                                    color: manageUserController
                                                                            .manageUsers[index].isSelected!
                                                                        ? Theme.of(context).primaryColor
                                                                        : const Color(0xFFE4E4E4)),
                                                              ),
                                                              child: manageUserController.manageUsers[index].isSelected!
                                                                  ? Center(
                                                                      child: Container(
                                                                        height: 07,
                                                                        width: 07,
                                                                        child: Image.asset(
                                                                          "assets/images/checked.png",
                                                                          height: 15,
                                                                        ),
                                                                      ),
                                                                    )
                                                                  : const SizedBox(),
                                                            ),
                                                            CommonCircalAvatar(
                                                              image: manageUserController
                                                                  .manageUsers[index].profilePhotoUrl,
                                                              isOnline:
                                                                  manageUserController.manageUsers[index].isOnline,
                                                            ),
                                                            GestureDetector(
                                                              onTap: () async {
                                                                // global.showOnlyLoaderDialog(context);
                                                                // await Get.find<ProfileController>().getGeneralProfileDetail(manageUserController.manageUsers[index].numberId ?? 0);
                                                                // global.hideLoader();
                                                                Navigator.of(context)
                                                                    .push(MaterialPageRoute(
                                                                        builder: (context) => ProfileScreen(
                                                                              isForAnotherUser: true,
                                                                              name: manageUserController
                                                                                          .manageUsers[index].name !=
                                                                                      ""
                                                                                  ? manageUserController
                                                                                      .manageUsers[index].name
                                                                                  : manageUserController
                                                                                      .manageUsers[index].firstName,
                                                                              userFK: manageUserController
                                                                                  .manageUsers[index].numberId!,
                                                                            )))
                                                                    .then(
                                                                  (value) {
                                                                    if (value != null && value == "Blocked") {
                                                                      manageUserController.clearDataForLazyLoading();
                                                                      manageUserController.getManageUsers(
                                                                          false, global.user!.userId!,
                                                                          searchText:
                                                                              manageUserController.cSearch.text);
                                                                    }
                                                                  },
                                                                );
                                                              },
                                                              child: Padding(
                                                                padding: EdgeInsets.only(left: 15),
                                                                child: Column(
                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                  children: [
                                                                    Container(
                                                                      constraints:
                                                                          BoxConstraints(maxWidth: Get.width - 200),
                                                                      child: Text(
                                                                        "${(manageUserController.manageUsers[index].name != null && manageUserController.manageUsers[index].name != "") ? manageUserController.manageUsers[index].name : manageUserController.manageUsers[index].firstName}",
                                                                        style: Theme.of(context)
                                                                            .primaryTextTheme
                                                                            .titleMedium!
                                                                            .copyWith(fontWeight: FontWeight.w500),
                                                                      ),
                                                                    ),
                                                                    Container(
                                                                      // color: Colors.red,
                                                                      constraints:
                                                                          BoxConstraints(maxWidth: Get.width - 200),
                                                                      child: Text(
                                                                        "${manageUserController.manageUsers[index].email}",
                                                                        style:
                                                                            Theme.of(context).textTheme.displaySmall!,
                                                                      ),
                                                                    )
                                                                  ],
                                                                ),
                                                              ),
                                                            )
                                                          ],
                                                        ),
                                                      ),
                                                      GestureDetector(
                                                          onTap: () async {
                                                            FocusScope.of(context).unfocus();
                                                            manageUserController.fSearch.unfocus();
                                                            await Future.delayed(const Duration(milliseconds: 50));
                                                            manageUserSheet(
                                                              isForBulk: false,
                                                              userName: (manageUserController.manageUsers[index].name !=
                                                                          "" &&
                                                                      manageUserController.manageUsers[index].name !=
                                                                          null)
                                                                  ? manageUserController.manageUsers[index].name
                                                                  : manageUserController.manageUsers[index].firstName,
                                                              userFKs: [
                                                                manageUserController.manageUsers[index].numberId ?? 0
                                                              ],
                                                              userNames: [
                                                                manageUserController.manageUsers[index].email ?? ""
                                                              ],
                                                            );
                                                          },
                                                          child: Container(
                                                              color: Colors.transparent,
                                                              margin: EdgeInsets.only(left: 05),
                                                              height: 17,
                                                              width: 17,
                                                              child: Image.asset("assets/images/more-horizontal2.png")))
                                                    ],
                                                  );
                                                }),
                                              ),
                                              manageUserController.isMoreDataAvailable == true &&
                                                      !manageUserController.isAllDataLoaded &&
                                                      index + 1 == manageUserController.manageUsers.length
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
                                        })
                                    : Center(
                                        child: Text(
                                          "No users found",
                                          style: Theme.of(context).textTheme.headlineSmall,
                                        ),
                                      )
                                : const Center(
                                    child: CircularProgressIndicator(),
                                  );
                          }),
                        ),
                      ),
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
