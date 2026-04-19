//flutter
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/inapp_purchase_controller.dart';
import 'package:onneai_app/controllers/notification_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/models/asset_data_model.dart';
import 'package:onneai_app/models/current_user_model.dart';
import 'package:onneai_app/models/report_type_model.dart';
import 'package:onneai_app/screens/home_screen.dart';
import 'package:onneai_app/screens/login_screen.dart';
import 'package:onneai_app/screens/notification_screen.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/widgets/common_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReportController extends GetxController {
  @override
  void onInit() async {
    super.onInit();
  }

  clearData() {
    cCommnet.text = "";
    reportTypes.map((e) => e.isSelected = false).toList();
  }

  APIHelper apiHelper = APIHelper();
  TextEditingController cCommnet = TextEditingController();
  var fComment = FocusNode();
  List<ReprortType> reportTypes = [];

  // List<String> bottomNavData = ["ONNI_NOW", "ONNI_MATCH", "ONNI_MEET", "CHAT", "USER_PROFILE"];
  // List<String> bottomNavData = [
  //   "ONNI_NOW",
  //   "ONNI_MATCH",
  //   "ONNI_MEET",
  //   "CHAT",
  // ];
  Future<void> getReportTypes() async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.getReportTypes().then((result) async {
            if (result.errorId == 0) {
              reportTypes = result.data;
              update();
            } else {
              reportTypes = [];
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - report_controller.dart - getReportTypes():$e");
    }
  }

  reportSuccessDialog() {
    return showDialog(
      context: Get.context!,
      builder: (context) {
        return CommonDialog(
          subTitleText: '''Thank you for contributing to making Onne a safe space. We have received your report and will review it shortly.''',
          titleText: "Report submitted",
          primaryButtonText: "Got it",
          secondaryButtonText: "",
          voidCallbackForPrimaryButton: () {
            Get.back();
          },
          voidCallbackForSecondayButton: () {
            Get.back();
          },
          // primaryButtonBgColor: Colors.red,
        );
      },
    );
  }

  Future<void> reporUser(int reportUserId, int reportTypeId, String reportText, String reportUserName, bool isRequiredSuccessDialog) async {
    try {
      global.showOnlyLoaderDialog(Get.context);
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.reportUser(reportUserId, reportTypeId, reportText).then((result) async {
            global.hideLoader();
            if (result.errorId == 0) {
              // global.showSnackBar(
              //   Text("Success! You have reported $reportUserName."),
              //   Image.asset(
              //     "assets/images/warning.png",
              //     height: 20,
              //   ),
              // );
              Get.back();
              if (isRequiredSuccessDialog) {
                reportSuccessDialog();
              }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        } else {
          global.hideLoader();
        }
      });
    } catch (e) {
      print("Exception - report_controller.dart - reporUser():$e");
    }
  }
}
