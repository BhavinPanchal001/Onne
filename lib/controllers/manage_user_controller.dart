//flutter
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:onneai_app/models/manage_user_model.dart';
import 'package:onneai_app/models/meet_filter_model.dart';
import 'package:onneai_app/models/other_user_model.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;

class ManageUserController extends GetxController {
  int currentTabIndex = 0;
  int currentSwipePageIndex = 0;
  int currentSwipePageIndexForTodayOnne = 0;
  MeetFilter meetFilter = MeetFilter();
  int currentCardStepForTodayOnne = 0;
  int currentCardStep = 0;
  List<OtherUser> selectedUsers = [];
  APIHelper apiHelper = APIHelper();
  bool isAllSelected = false;
  List<ManageUserModel> users = [
    ManageUserModel(title: "Marilyn Westervelt", subTitle: "Marilyn_Westervelt"),
    ManageUserModel(title: "Marilyn Westervelt", subTitle: "Marilyn_Westervelt"),
    ManageUserModel(title: "Marilyn Westervelt", subTitle: "Marilyn_Westervelt"),
    ManageUserModel(title: "Marilyn Westervelt", subTitle: "Marilyn_Westervelt"),
    ManageUserModel(title: "Marilyn Westervelt", subTitle: "Marilyn_Westervelt"),
    ManageUserModel(title: "Marilyn Westervelt", subTitle: "Marilyn_Westervelt"),
    ManageUserModel(title: "Marilyn Westervelt", subTitle: "Marilyn_Westervelt"),
    ManageUserModel(title: "Marilyn Westervelt", subTitle: "Marilyn_Westervelt"),
    ManageUserModel(title: "Marilyn Westervelt", subTitle: "Marilyn_Westervelt"),
    ManageUserModel(title: "Marilyn Westervelt", subTitle: "Marilyn_Westervelt"),
    ManageUserModel(title: "Marilyn Westervelt", subTitle: "Marilyn_Westervelt"),
    ManageUserModel(title: "Marilyn Westervelt", subTitle: "Marilyn_Westervelt"),
    ManageUserModel(title: "Marilyn Westervelt", subTitle: "Marilyn_Westervelt"),
    ManageUserModel(title: "Marilyn Westervelt", subTitle: "Marilyn_Westervelt"),
  ];

  TextEditingController cNotification = TextEditingController();
  @override
  void onInit() async {
    super.onInit();
  }

  int pageNumber = 1;
  int pageSize = 10;
  List<OtherUser> manageUsers = [];
  bool isMoreDataAvailable = false;
  bool isAllDataLoaded = false;
  TextEditingController cSearch = TextEditingController();
  var fSearch = FocusNode();
  bool isDataActuallyLoadingForFirstTime = false;

  bool isManageUsersLoaded = false;
  clearDataForLazyLoading() {
    isAllDataLoaded = false;
    isDataActuallyLoadingForFirstTime = false;
    isMoreDataAvailable = false;
    pageNumber = 1;
    manageUsers.clear();
    update();
  }

  Future<void> sendPasswordReset(List<String> userNames, bool isForBulk, {String? userName}) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.sendPasswordReset(userNames).then((result) async {
            if (result.errorId == 0) {
              if (isForBulk) {
                global.showSnackBar(
                    Text(
                        "Success! The password reset email has been sent to ${userNames.length} users."),
                    true);
              } else {
                global.showSnackBar(
                    Text("Success! The password reset email has been sent to ${userName}."), true);
              }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - manage_user_controller.dart - sendPasswordReset():$e");
    }
  }

  Future<void> deleteManageUser(List<int> userFKs, bool isForBulk, {String? userName}) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.deleteManageUser(userFKs).then((result) async {
            if (result.errorId == 0) {
              for (var i = 0; i < userFKs.length; i++) {
                manageUsers.removeWhere(
                  (element) => element.numberId == userFKs[i],
                );
              }
              update();
              if (isForBulk) {
                global.showSnackBar(
                    Text("Success! The ${userFKs.length} users has been deleted."), true);
              } else {
                global.showSnackBar(Text("Success! ${userName} has been deleted."), true);
              }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - manage_user_controller.dart - deleteManageUser():$e");
    }
  }

  Future<void> notifyUser(List<int> userFKs, bool isForBulk, String notification,
      {String? userName}) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.notifyUser(userFKs, notification).then((result) async {
            if (result.errorId == 0) {
              if (isForBulk) {
                global.showSnackBar(
                    Text("Success! Your notification has been sent to ${userFKs.length} users."),
                    true);
              } else {
                global.showSnackBar(
                    Text("Success! Your notification to ${userName} has been sent."), true);
              }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - manage_user_controller.dart - notifyUser():$e");
    }
  }

  Future<void> getManageUsers(bool isForLazyloading, int userFK,
      {bool? isRequiredAllData, String? searchText}) async {
    try {
      if (isForLazyloading == false) {
        isManageUsersLoaded = false;
        update();
      }
      await global.checkBody().then((result) async {
        if (result) {
          // pageNumberForFollowees = 1;
          // if (followees.isNotEmpty) {
          //   pageNumberForFollowees = followees.length + 1;
          // }
          await apiHelper
              .getManageUsers(MeetFilter(searchText: searchText), pageNumber, pageSize,
                  searchText: searchText)
              .then((result) async {
            if (result.errorId == 0) {
              if (result.data != null) {
                // OnneMeet = result.data;
                manageUsers.addAll(result.data);
              } else {
                manageUsers.addAll([]);
                isMoreDataAvailable = false;
                isAllDataLoaded = true;
                update();
              }
              final added = <int>{};
              manageUsers = manageUsers.where((item) => added.add(item.numberId!)).toList();
              if (manageUsers.isNotEmpty) {
                for (var i = 0; i < selectedUsers.length; i++) {
                  int index = manageUsers.indexWhere(
                    (element) => element.numberId == selectedUsers[i].numberId,
                  );
                  if (index != -1) {
                    manageUsers[index].isSelected = true;
                  }
                }
              }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
            if (isForLazyloading == false) {
              isManageUsersLoaded = true;
              update();
            }
          });
        }
      });
    } catch (e) {
      print("Exception - manage_user_controller.dart - getManageUsers():$e");
    }
  }
}
