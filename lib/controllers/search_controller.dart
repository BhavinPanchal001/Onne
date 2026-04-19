//flutter
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:onneai_app/models/other_user_model.dart';
import 'package:onneai_app/models/user_filter_model.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;

class SearchUserController extends GetxController {
  @override
  void onInit() async {
    super.onInit();
  }

  List<OtherUser> searchUsers = [];
  UserFilter matchFilter = UserFilter();
  bool isDataActuallyLoadingForFirstTime = false;

  int pageNumber = 0;
  int pageSize = 20;
  APIHelper apiHelper = APIHelper();
  bool isUserLoaded = true;
  TextEditingController cSearchUser = TextEditingController();
  bool isAllDataLoaded = false;

  bool isMoreDataAvailable = false;
  var fcSearchUser = FocusNode();

  clearDataForLazyLoading() {
    isAllDataLoaded = false;
    isDataActuallyLoadingForFirstTime = false;
    isMoreDataAvailable = false;
    searchUsers.clear();
    // cSearch.text = "";
    // update();
  }

  Future<void> getSearchUsers(bool isForLazyloading) async {
    try {
      matchFilter = UserFilter(searchText: cSearchUser.text);
      if (!isForLazyloading) {
        isUserLoaded = false;
        update();
      }
      await global.checkBody().then((result) async {
        if (result) {
          if (searchUsers.isNotEmpty) {
            pageNumber = searchUsers.length + 1;
          }
          await apiHelper.getSearchUsers(matchFilter, pageNumber, pageSize).then((result) async {
            if (result.errorId == 0) {
              if (result.data != null) {
                // searchUsers = result.data;
                searchUsers.addAllIf(result.data != null, result.data);
              } else {
                searchUsers = [];
                isMoreDataAvailable = false;
                isAllDataLoaded = true;
                update();
              }
              final added = <int>{};
              searchUsers = searchUsers.where((item) => added.add(item.numberId!)).toList();
            } else {
              searchUsers = [];
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
            if (!isForLazyloading) {
              isUserLoaded = true;
              update();
            }
          });
        }
      });
    } catch (e) {
      print("Exception - search_controller.dart - getSearchUsers():$e");
    }
  }
}
