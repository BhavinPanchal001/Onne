//flutter
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/models/about_me_insights_model.dart';
import 'package:onneai_app/models/insights_model.dart';
import 'package:onneai_app/models/onne_now_model.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class HomeController extends GetxController {
  int currentTabIndex = 0;
  int currentSwipePageIndex = 0;
  int currentSwipePageIndexForTodayOnne = 0;
  int currentCardStepForTodayOnne = 0;
  int currentCardStep = 0;
  DateTime? selectedDate;
  int pageNumberForOnneNow = 1;
  int pageNumberForOnneMe = 1;
  int onneNowApiCallCount = 0;
  int aboutMeApiCallCount = 0;
  bool isLoadingMoreOnneNow = false;
  bool isLoadingMoreAboutMe = false;
  int pageSizeForOnneNow = 5;
  int pageSizeForOnneMe = 5;

  bool isHomeInitLoaded = false;
  bool isInitialized = false;
  DateTime currentOnneNowDate = DateTime.now();
  APIHelper apiHelper = APIHelper();
  AboutMeInsights? aboutMeInsights = AboutMeInsights(insightsList: []);
  OnneNow? onneNow = OnneNow(insightsList: []);
  bool isAboutMeLoaded = false;
  bool isOnneNowLoaded = false;

  // Flag to prevent duplicate API calls during preloading
  bool isPreloadingInProgress = false;

  @override
  void onInit() async {
    super.onInit();
  }

  /// Async initialization method for HomeController
  /// Returns the initialized controller instance
  /// Note: Data loading should be handled in the screen's init method
  Future<HomeController> init() async {
    try {
      isInitialized = true;
      return this;
    } catch (e) {
      print("Exception - home_controller.dart - init(): $e");
      isInitialized = false;
      rethrow;
    }
  }

  void shareHomeOnne(ScreenshotController sc, {Rect? sharePositionOrigin}) async {
    global.showOnlyLoaderDialog(Get.context);
    sc.capture().then((Uint8List? image) async {
      global.hideLoader();
      if (image != null) {
        try {
          final result = await Share.shareXFiles(
            [XFile.fromData(image, mimeType: 'image/jpeg', name: 'offer_share.jpg')],
            text: 'Onne',
            sharePositionOrigin: sharePositionOrigin,
          );
          if (result.status == ShareResultStatus.success) {
            // Get.to(() => const InvitationSuccessfullScreen());
          }
        } catch (e) {
          print('Error sharing: $e');
        }
      }
    }).catchError((onError) {
      global.hideLoader();
      print('Error capturing screenshot: $onError');
    });
  }

  Future<void> aboutMe({bool? isHideLoader}) async {
    try {
      if (isHideLoader == null) {
        isAboutMeLoaded = false;
      }
      update();
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper
              .getAboutMeInsights(
            global.user!.userId!,
            pageNumberForOnneMe,
            global.user!.isPremiumUser ?? false ? 100000 : pageSizeForOnneMe,
          )
              .then((result) async {
            // print("after api call aboutMe, aboutMeApiCallCount:$aboutMeApiCallCount");
            // if (aboutMeApiCallCount == 1) {
            //   aboutMeApiCallCount = 0;
            isLoadingMoreAboutMe = false;
            if (result.errorId == 0 && result.data != null) {
              AboutMeInsights aboutMe = result.data;
              if (aboutMeInsights!.insightsList == null) {
                aboutMeInsights!.insightsList = [];
              }
              aboutMeInsights!.insightsList!.addAll(aboutMe.insightsList!);
              aboutMeInsights!.isLimitReached = aboutMe.isLimitReached;
              aboutMeInsights!.isPremiumAccount = aboutMe.isPremiumAccount;
              if (aboutMe.insightsList!.length < pageSizeForOnneMe) {
                aboutMeInsights!.isAboutMeOnneRecordFinished = true;
              }
              // aboutMeInsights = result.data;
            } else {
              global.showSnackBar(Text("${result.errorMessage ?? "Something went wrong"}"), false);
            }

            if (isHideLoader == null) {
              isAboutMeLoaded = true;
            }

            update();
            // } else {
            //   aboutMeApiCallCount--;
            // }
          });
        }
      });
    } catch (e) {
      print("Exception - home_controller.dart - aboutMe():$e");
    }
  }

  clearLazyloadingForAboutMe() {
    pageNumberForOnneMe = 1;
  }

  clearLazyloadingForOnneNow() {
    pageNumberForOnneNow = 1;
  }

  /// Clear all home data on logout
  void clearAllData() {
    // Clear data
    aboutMeInsights = AboutMeInsights(insightsList: []);
    onneNow = OnneNow(insightsList: []);

    // Reset pagination
    pageNumberForOnneNow = 1;
    pageNumberForOnneMe = 1;

    // Reset API call counters
    onneNowApiCallCount = 0;
    aboutMeApiCallCount = 0;

    // Reset loading states
    isAboutMeLoaded = false;
    isOnneNowLoaded = false;
    isLoadingMoreOnneNow = false;
    isLoadingMoreAboutMe = false;

    // Reset flags
    isHomeInitLoaded = false;
    isInitialized = false;
    isPreloadingInProgress = false;

    // Reset other states
    currentTabIndex = 0;
    currentSwipePageIndex = 0;
    currentSwipePageIndexForTodayOnne = 0;
    currentCardStepForTodayOnne = 0;
    currentCardStep = 0;
    selectedDate = null;
    currentOnneNowDate = DateTime.now();
  }

  Future<void> getOnneNow(DateTime currentDate, {bool? isHideLoader}) async {
    try {
      if (isHideLoader == null) {
        isOnneNowLoaded = false;
      }
      update();
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper
              .getNowInsights(global.user!.userId!, currentDate, pageNumberForOnneNow,
                  global.user!.isPremiumUser ?? false ? 10000 : pageSizeForOnneNow)
              .then((result) async {
            print(
                "DEBUG: getOnneNow called. Premium: ${global.user!.isPremiumUser}, PageSize sent: ${global.user!.isPremiumUser ?? false ? 10000 : pageSizeForOnneNow}");
            // print("after api call getOnneNow, onneNowApiCallCount:$onneNowApiCallCount");
            if (onneNowApiCallCount == 1) {
              onneNowApiCallCount = 0;
              isLoadingMoreOnneNow = false;
              if (result.errorId == 0 && result.data != null) {
                OnneNow temponneNow = result.data;
                if (onneNow!.insightsList == null) {
                  onneNow!.insightsList = [];
                }
                onneNow!.insightsList!.addAll(temponneNow.insightsList!);
                onneNow!.isLimitReached = temponneNow.isLimitReached;
                onneNow!.isPremiumAccount = temponneNow.isPremiumAccount;
                if (temponneNow.insightsList!.length < pageSizeForOnneNow) {
                  onneNow!.isTodayOnneRecordFinished = true;
                }
              } else {
                global.showSnackBar(Text("${result.errorMessage ?? "Something went wrong"}"), false);
              }

              if (isHideLoader == null) {
                isOnneNowLoaded = true;
              }

              update();
            } else {
              onneNowApiCallCount--;
            }
          });
        }
      });
    } catch (e) {
      print("Exception - home_controller.dart - getOnneNow():$e");
    }
  }
}
