//flutter
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_inapp_purchase/flutter_inapp_purchase.dart';
import 'package:get/get.dart';
import 'package:googleapis_auth/auth.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/home_controller.dart';
import 'package:http/http.dart' as http;
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/meet_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/models/about_me_insights_model.dart';
import 'package:onneai_app/models/compatibility_model.dart';
import 'package:onneai_app/models/current_user_model.dart';
import 'package:flutter/services.dart';
import 'package:onneai_app/models/in_app_purchase_response_ios_model.dart';
import 'package:onneai_app/models/in_app_purchase_response_model.dart';
import 'package:onneai_app/models/onne_now_model.dart';
import 'package:onneai_app/screens/home_screen.dart';
import 'package:onneai_app/screens/login_screen.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class InAppPurchaseController extends GetxController {
  @override
  void onInit() async {
    super.onInit();
  }

  HomeController homeController = Get.put(HomeController());
  MatchController matchController = Get.put(MatchController());
  StreamSubscription? purchaseUpdatedSubscription;
  StreamSubscription? purchaseErrorSubscription;
  StreamSubscription? conectionSubscription;
  List<IAPItem> items = [];
  String? subscriptionPeriodNumberIOS;
  String? subscriptionPeriodUnitIOS;
  DateTime? latestDate;
  APIHelper apiHelper = APIHelper();
  List<PurchasedItem> purchaseHistory = [];
  bool isSubscriptionIsActivated = false;
  List<PurchasedItem> purchases = [];
  String? env;

  // Store subscription response data for access by UI
  InAppPurchaseResponseIOS? inappPurchaseResponse;
  InAppPurchaseResponse? inAppPurchaseResponse;
  Future getPurchaseHistory() async {
    try {
      List<PurchasedItem>? items = await FlutterInappPurchase.instance.getPurchaseHistory();

      print("_getPurchaseHistory ${items?.length}");
      for (var item in items ?? []) {
        this.purchaseHistory.add(item);
        print("puchaseHistory item " + item.toString());
      }

      purchaseHistory = items ?? [];
      update();

      print("App environment : " + env.toString());

      if (items?.length == 0) {
        // if (purchaseHistory.length > 0) {
        //   // DateTime _lastDateOfTheMonth  = DateTime();
        //   // DateTi_purchaseHistory[0].transactionDate;
        // }
        // await apiHelper.downgradeSubsciption().then((result) async {
        //   if (result != null) {
        //     if (result.errorId == 0) {
        //       if (Get.currentRoute.split("/")[1] == "MainBottomScreen") {
        //         homeController.currentCardStepForTodayOnne = 0;
        //         homeController.currentSwipePageIndexForTodayOnne = 0;
        //         homeController.update();
        //         homeController.clearLazyloadingForOnneNow();
        //         homeController.onneNow = OnneNow();
        //         await homeController.getOnneNow(homeController.currentOnneNowDate);
        //       }
        //     }
        //   }
        // });
      } else {
        if (Platform.isAndroid) {
          handleDownGradeForAndroid(items!);
        } else {
          // latestDate = items!
          //     .reduce(
          //       (a, b) => a.transactionDate!.isAfter(b.transactionDate!) ? a : b,
          //     )
          //     .transactionDate;
          // if (Platform.isIOS) {
          //   if ((env == "sandbox" && DateTime.now().difference(latestDate!).inMinutes > 5) || (env == "production" && DateTime.now().difference(latestDate!).inDays > 30)) {
          //     await apiHelper.downgradeSubsciption().then((result) async {
          //       if (result != null) {
          //         if (result.errorId == 0) {
          //           if (Get.currentRoute.split("/")[1] == "MainBottomScreen") {
          //             homeController.currentCardStepForTodayOnne = 0;
          //             homeController.currentSwipePageIndexForTodayOnne = 0;
          //             homeController.update();
          //             homeController.clearLazyloadingForOnneNow();
          //             homeController.onneNow = OnneNow();
          //             homeController.onneNowApiCallCount++;
          //             await homeController.getOnneNow(homeController.currentOnneNowDate);
          //           }
          //         }
          //       }
          //     });
          //   }
          // }
          print('receipt : ' + items![0].transactionReceipt!);
          hadleDownGradeForIos(items![0].transactionReceipt!);
        }
      }

      // if(subscriptionPeriodNumberIOS == "1" && subscriptionPeriodUnitIOS == "MONTH"){
      //   if(items![0].originalTransactionDateIOS!.difference(DateTime.now().add(Duration(days: 1))).inDays == 1){
      //     FlutterInappPurchase.instance.can
      //   }

      // }
    } catch (e) {
      print("Error in getPurchaseHistory : " + e.toString());
    }
  }

  final String _promoCodeRedemptionUrl = 'https://play.google.com/redeem';

  Future<void> openRedeemCodeSheet() async {
    try {
      if (Platform.isIOS) {
        // Invoke the method to open the redeem code sheet
        await platform2.invokeMethod('openRedeemCodeSheet');
      } else {
        if (await canLaunchUrl(Uri.parse(_promoCodeRedemptionUrl))) {
          await launchUrl(Uri.parse(_promoCodeRedemptionUrl));
        } else {
          throw 'Could not launch $_promoCodeRedemptionUrl';
        }
      }
    } on PlatformException catch (e) {
      print("Failed to open redeem code sheet: '${e.message}'.");
    }
  }

  static const platform = MethodChannel('app.environment');
  static const platform2 = MethodChannel('redeemcode.channel/redeem');
  Future<String> getEnvironment() async {
    try {
      final String environment = await platform.invokeMethod('getEnvironment');
      return environment; // It will return either 'sandbox' or 'production'
    } on PlatformException catch (e) {
      print("Failed to get environment: '${e.message}'.");
      return 'unknown';
    }
  }

  Future requestSubscription() async {
    try {
      if (this.items.isNotEmpty) {
        global.showOnlyLoaderDialog(Get.context);
        dynamic items = await FlutterInappPurchase.instance.requestSubscription(this.items[0].productId ?? "");
        print("items cought from request : " + items.toString());
      } else {
        global.showSnackBar(Text("No purchase plan found"), false);
      }
    } catch (e) {
      print("Exception - base.dart - _requestSubscription():" + e.toString());
    }
  }

  Future _getPurchases({bool? isDowngradeCheck}) async {
    List<PurchasedItem>? items = await FlutterInappPurchase.instance.getAvailablePurchases();
    print("_getPurchases ${items?.length}");
    // if (isDowngradeCheck != null && isDowngradeCheck && items?.length == 0) {
    //   if (purchaseHistory.length > 0) {
    //     // DateTime _lastDateOfTheMonth  = DateTime();
    //     // DateTi_purchaseHistory[0].transactionDate;
    //   }
    //   await apiHelper.downgradeSubsciption().then((result) {
    //     if (result != null) {
    //       if (result.errorId == 0) {}
    //     }
    //   });
    // }

    for (var item in items ?? []) {
      purchases.add(item);
      print("getPurchases item " + item.toString());
    }
    purchases = items ?? [];
    update();
  }

  Future getProduct() async {
    try {
      // List<PurchasedItem>? itemsq = await FlutterInappPurchase.instance.getAvailablePurchases();

      List<IAPItem> items = await FlutterInappPurchase.instance.getSubscriptions([global.productId]);
      print("subscription length ${items.length}");
      subscriptionPeriodNumberIOS = items[0].subscriptionPeriodNumberIOS;
      subscriptionPeriodNumberIOS = items[0].subscriptionPeriodUnitIOS;
      for (var item in items) {
        this.items.add(item);
        print("subscription item " + item.toString());
      }
      this.items = items;
      purchases = [];
    } catch (e) {
      print("Exception - _getProduct():" + e.toString());
    }
  }

  void hadleDownGradeForIos(String receiptData) async {
    await apiHelper
        .getInAppPurchaseDataForIos(env == "production" ? false : true, receiptData, global.appleSecret)
        .then(
      (value) async {
        if (value.data != null) {
          this.inappPurchaseResponse = value.data;

          // Update UI after storing subscription data
          update();

          if (this.inappPurchaseResponse!.receipt!.bundleId == "com.onne.ai" &&
              this.inappPurchaseResponse!.pendingRenewalInfo![0].autoRenewStatus == "0") {
            if (DateTime.now().isAfter(this.inappPurchaseResponse!.latestReceiptInfo![0].expiryDate!)) {
              isSubscriptionIsActivated = false;
              await apiHelper.downgradeSubsciption().then((result) async {
                if (result != null) {
                  if (result.errorId == 0) {
                    await Get.find<LoginController>().loginAfterSubscriptionChange();
                    if (Get.currentRoute.split("/")[1] == "MainBottomScreen") {
                      homeController.currentCardStepForTodayOnne = 0;
                      homeController.currentSwipePageIndexForTodayOnne = 0;
                      homeController.currentSwipePageIndex = 0;
                      homeController.currentCardStep = 0;
                      homeController.update();
                      homeController.clearLazyloadingForOnneNow();
                      homeController.clearLazyloadingForAboutMe();
                      homeController.pageNumberForOnneMe = 1;
                      homeController.onneNow = OnneNow();
                      homeController.aboutMeInsights = AboutMeInsights();
                      homeController.onneNowApiCallCount++;
                      homeController.aboutMeApiCallCount++;
                      await homeController.getOnneNow(homeController.currentOnneNowDate);
                      homeController.aboutMe();

                      // Reload Meet data after downgrade
                      Get.find<MeetController>().currentCardStep = 0;
                      Get.find<MeetController>().clearDataForLazyLoading();
                      await Get.find<MeetController>().getMeetUsersCardView(false);
                      await Get.find<MeetController>().getMeetUsersGridView(false);
                      if (Get.find<MeetController>().isGridView) {
                        Get.find<MeetController>().switchToGridView();
                      } else {
                        Get.find<MeetController>().switchToCardView();
                      }
                      Get.find<MeetController>().update();

                      // Reload Match data after downgrade
                      matchController.clearDataForLazyLoading();
                      matchController.isMatchinitcalled = false;
                      await matchController.getMatches(false);
                    }
                    global.user!.isPremiumUser = false;
                    global.user!.accountType = "FREE";
                    global.saveUser(global.user!);

                    // Reset compatibility swiper to prevent RangeError
                    if (Get.find<MatchController>().compatibility.insightsList != null) {
                      Get.find<MatchController>().currentSwipePageIndex = 0;
                      Get.find<MatchController>().update();
                    }

                    Get.find<SplashController>().update();
                  }
                }
              });
            }
          } else if (this.inappPurchaseResponse!.pendingRenewalInfo![0].autoRenewStatus == "1") {
            isSubscriptionIsActivated = true;
            // global.showSnackBar(Text("Subscription already active on this account"), true);
          }
        }
      },
    );
  }

  void handleDownGradeForAndroid(List<PurchasedItem> items) async {
    try {
      if (items.indexWhere((e) => e.productId == global.productId) != -1) {
        String accessToken = await getAccessToken();
        print("accessToken for in-app purchase : " + accessToken);

        await apiHelper
            .getInAppPurchaseDataForAndroid("com.onneai.app", global.productId,
                items.where((e) => e.productId == global.productId).first.purchaseToken!, accessToken)
            .then(
          (value) {
            if (value.data != null) {
              this.inAppPurchaseResponse = value.data;

              // Update UI after storing subscription data
              update();

              if (this.inAppPurchaseResponse!.autoRenewing == false &&
                  DateTime.now().isAfter(this.inAppPurchaseResponse!.expiryDateTime!)) {
                isSubscriptionIsActivated = false;
                apiHelper.downgradeSubsciption().then((result) async {
                  if (result != null) {
                    if (result.errorId == 0) {
                      await Get.find<LoginController>().loginAfterSubscriptionChange();
                      if (Get.currentRoute.split("/")[1] == "MainBottomScreen") {
                        homeController.currentCardStepForTodayOnne = 0;
                        homeController.currentSwipePageIndexForTodayOnne = 0;
                        homeController.currentSwipePageIndex = 0;
                        homeController.currentCardStep = 0;
                        homeController.update();
                        homeController.clearLazyloadingForOnneNow();
                        homeController.clearLazyloadingForAboutMe();
                        homeController.pageNumberForOnneMe = 1;
                        homeController.onneNow = OnneNow();
                        homeController.aboutMeInsights = AboutMeInsights();
                        homeController.onneNowApiCallCount++;
                        homeController.aboutMeApiCallCount++;
                        await homeController.getOnneNow(homeController.currentOnneNowDate);
                        homeController.aboutMe();

                        // Reload Meet data after downgrade
                        Get.find<MeetController>().currentCardStep = 0;
                        Get.find<MeetController>().clearDataForLazyLoading();
                        await Get.find<MeetController>().getMeetUsersCardView(false);
                        await Get.find<MeetController>().getMeetUsersGridView(false);
                        if (Get.find<MeetController>().isGridView) {
                          Get.find<MeetController>().switchToGridView();
                        } else {
                          Get.find<MeetController>().switchToCardView();
                        }
                        Get.find<MeetController>().update();

                        // Reload Match data after downgrade
                        matchController.clearDataForLazyLoading();
                        matchController.isMatchinitcalled = false;
                        await matchController.getMatches(false);
                      }
                      global.user!.isPremiumUser = false;
                      global.user!.accountType = "FREE";
                      global.saveUser(global.user!);

                      Get.find<SplashController>().update();
                    } else if (result.errorId == 9999 && result.errorMessage == "Account is already Free") {
                      global.user!.isPremiumUser = false;
                      global.user!.accountType = "FREE";
                      global.saveUser(global.user!);
                      Get.find<SplashController>().update();
                    }
                  }
                });
              } else {
                isSubscriptionIsActivated = true;
              }
            }
          },
        );
      }
    } catch (e) {
      print("Error in handleDownGradeForAndroid " + e.toString());
    }
  }

  Future<String> getAccessToken() async {
    try {
      String credentials = await rootBundle.loadString('assets/credentials/firebase-service-account.json');
      Map<String, dynamic> credsMap = jsonDecode(credentials);

      // Extract the fields from the JSON
      String clientEmail = credsMap['client_email'];
      String privateKey = credsMap['private_key'];

      // Define the scopes for the Google Play Developer API
      final _scopes = ['https://www.googleapis.com/auth/androidpublisher'];

      // Create Service Account credentials
      var accountCredentials = ServiceAccountCredentials(
        clientEmail,
        ClientId(credsMap['client_id'], null),
        privateKey,
      );

      // Create an HTTP client
      var client = http.Client();

      // Use the client and credentials to authenticate
      AccessCredentials credentials2 = await obtainAccessCredentialsViaServiceAccount(
        accountCredentials,
        _scopes,
        client,
      );
      return credentials2.accessToken.data;
    } catch (e) {
      print("Error in getAcessToken : " + e.toString());
      return "";
    }
  }

  void handlePurchaseListenForAndroid(String productId, String purchaseToken, String accessToken) async {
    global.showOnlyLoaderDialog(Get.context);
    await apiHelper.getInAppPurchaseDataForAndroid('com.onneai.app', productId, purchaseToken, accessToken).then(
      (value) async {
        if (value.data != null) {
          // Store the subscription response data for UI access
          this.inAppPurchaseResponse = value.data;

          // Update UI immediately after storing subscription data
          update();

          print("inAppPurchaseResponse.startDateTime : " + this.inAppPurchaseResponse!.startDateTime.toString());
          print("inAppPurchaseResponse.autoRenewing : " + this.inAppPurchaseResponse!.autoRenewing.toString());
          if (DateTime.now().difference(this.inAppPurchaseResponse!.startDateTime!).inMinutes <= 2 &&
              this.inAppPurchaseResponse!.autoRenewing!) {
            isSubscriptionIsActivated = true;
            await apiHelper.upgradeSubscription().then((result) async {
              global.hideLoader();
              if (result != null) {
                if (result.errorId == 0) {
                  await Get.find<LoginController>().loginAfterSubscriptionChange();
                  global.user!.isPremiumUser = true;
                  global.user!.accountType = "PREMIUM";
                  global.saveUser(global.user!);
                  Get.find<SplashController>().update();
                  update();

                  // Reset compatibility swiper to prevent RangeError
                  if (Get.find<MatchController>().compatibility.insightsList != null) {
                    Get.find<MatchController>().currentSwipePageIndex = 0;
                    Get.find<MatchController>().update();
                  }

                  if (Get.currentRoute.split("/")[1] == "CompatibilityScreen") {
                    matchController.currentSwipePageIndex = 0;
                    matchController.currentCardStep = 0;
                    matchController.update();
                    // matchController.clearDataForLazyLoading();
                    matchController.compatibility = Compatibility();
                    matchController.pageNumberForCompatibility = 1;
                    await matchController.getCompatibility(matchController.currentCompatibilityUserFk!);
                    // Get.back();
                  }

                  homeController.currentCardStepForTodayOnne = 0;
                  homeController.currentSwipePageIndexForTodayOnne = 0;
                  homeController.currentSwipePageIndex = 0;
                  homeController.currentCardStep = 0;
                  homeController.update();
                  homeController.clearLazyloadingForOnneNow();
                  homeController.clearLazyloadingForAboutMe();
                  homeController.pageNumberForOnneMe = 1;
                  homeController.onneNow = OnneNow();
                  homeController.aboutMeInsights = AboutMeInsights();
                  homeController.onneNowApiCallCount++;
                  homeController.aboutMeApiCallCount++;
                  homeController.getOnneNow(homeController.currentOnneNowDate);
                  homeController.aboutMe();
                  Get.find<MeetController>().currentCardStep = 0;
                  Get.find<MeetController>().clearDataForLazyLoading();

                  // await Get.find<MeetController>().getMeetUsers(false);
                  await Get.find<MeetController>().getMeetUsersCardView(false);
                  Get.find<MeetController>().switchToCardView();
                  Get.find<MeetController>().update();
                  Get.find<MeetController>().getMeetUsersGridView(false);

                  // Reload Match data after upgrade
                  matchController.clearDataForLazyLoading();
                  matchController.isMatchinitcalled = false;
                  await matchController.getMatches(false);
                  // getPurchaseHistory();

                  // if (Get.currentRoute.split("/")[1] == "MainBottomScreen") {
                  //   homeController.currentCardStepForTodayOnne = 0;
                  //   homeController.currentSwipePageIndexForTodayOnne = 0;
                  //   homeController.currentSwipePageIndex = 0;
                  //   homeController.currentCardStep = 0;
                  //   homeController.update();
                  //   homeController.clearLazyloadingForOnneNow();
                  //   homeController.clearLazyloadingForAboutMe();
                  //   homeController.pageNumberForOnneMe = 1;
                  //   homeController.onneNow = OnneNow();
                  //   homeController.aboutMeInsights = AboutMeInsights();
                  //   homeController.onneNowApiCallCount++;
                  //   homeController.aboutMeApiCallCount++;
                  //   homeController.getOnneNow(homeController.currentOnneNowDate);
                  //   homeController.aboutMe();
                  //   Get.find<MeetController>().currentCardStep = 0;
                  //   Get.find<MeetController>().clearDataForLazyLoading();

                  //   // await Get.find<MeetController>().getMeetUsers(false);
                  //   await Get.find<MeetController>().getMeetUsersCardView(false);
                  //   Get.find<MeetController>().switchToCardView();
                  //   Get.find<MeetController>().update();
                  //   await Get.find<MeetController>().getMeetUsersGridView(false);

                  //   // Reload Match data after upgrade
                  //   matchController.clearDataForLazyLoading();
                  //   matchController.isMatchinitcalled = false;
                  //   await matchController.getMatches(false);
                  //   // getPurchaseHistory();
                  // } else if (Get.currentRoute.split("/")[1] == "CompatibilityScreen") {
                  //   matchController.currentSwipePageIndex = 0;
                  //   matchController.currentCardStep = 0;
                  //   matchController.update();
                  //   // matchController.clearDataForLazyLoading();
                  //   matchController.compatibility = Compatibility();
                  //   matchController.pageNumberForCompatibility = 1;
                  //   await matchController.getCompatibility(matchController.currentCompatibilityUserFk!);
                  //   // Get.back();
                  // }
                }
              }
            });
          }
        }
      },
    );
  }

  void handlePurchaseListenForIos(productItem) async {
    await apiHelper
        .getInAppPurchaseDataForIos(
            env == "production" ? false : true, productItem!.transactionReceipt!, global.appleSecret)
        .then(
      (value) async {
        if (value.data != null) {
          // Store the subscription response data for UI access
          this.inappPurchaseResponse = value.data;

          // Update UI immediately after storing subscription data
          update();

          if (this.inappPurchaseResponse!.receipt!.bundleId == "com.onne.ai" &&
              this.inappPurchaseResponse!.pendingRenewalInfo![0].autoRenewStatus == "1") {
            isSubscriptionIsActivated = true;
            if (DateTime.now().difference(this.inappPurchaseResponse!.latestReceiptInfo![0].purchaseDate!).inMinutes <=
                2) {
              await apiHelper.upgradeSubscription().then((result) async {
                if (result != null) {
                  if (result.errorId == 0) {
                    await Get.find<LoginController>().loginAfterSubscriptionChange();
                    if (Get.currentRoute.split("/")[1] == "CompatibilityScreen") {
                      matchController.currentSwipePageIndex = 0;
                      matchController.currentCardStep = 0;
                      matchController.update();
                      // matchController.clearDataForLazyLoading();
                      matchController.compatibility = Compatibility();
                      matchController.pageNumberForCompatibility = 1;
                      await matchController.getCompatibility(matchController.currentCompatibilityUserFk!);
                      // Get.back();
                    }

                    homeController.currentCardStepForTodayOnne = 0;
                    homeController.currentSwipePageIndexForTodayOnne = 0;
                    homeController.currentSwipePageIndex = 0;
                    homeController.currentCardStep = 0;
                    homeController.update();
                    homeController.clearLazyloadingForOnneNow();
                    homeController.clearLazyloadingForAboutMe();
                    homeController.pageNumberForOnneMe = 1;
                    homeController.onneNow = OnneNow();
                    homeController.aboutMeInsights = AboutMeInsights();
                    homeController.onneNowApiCallCount++;
                    homeController.aboutMeApiCallCount++;
                    homeController.getOnneNow(homeController.currentOnneNowDate);
                    homeController.aboutMe();
                    Get.find<MeetController>().currentCardStep = 0;
                    Get.find<MeetController>().clearDataForLazyLoading();
                    // await Get.find<MeetController>().getMeetUsers(false);
                    await Get.find<MeetController>().getMeetUsersCardView(false);
                    await Get.find<MeetController>().getMeetUsersGridView(false);
                    if (Get.find<MeetController>().isGridView) {
                      Get.find<MeetController>().switchToGridView();
                    } else {
                      Get.find<MeetController>().switchToCardView();
                    }
                    Get.find<MeetController>().update();

                    // Reload Match data after upgrade
                    matchController.clearDataForLazyLoading();
                    matchController.isMatchinitcalled = false;
                    await matchController.getMatches(false);
                    // if (Get.currentRoute.split("/")[1] == "MainBottomScreen") {
                    //   homeController.currentCardStepForTodayOnne = 0;
                    //   homeController.currentSwipePageIndexForTodayOnne = 0;
                    //   homeController.currentSwipePageIndex = 0;
                    //   homeController.currentCardStep = 0;
                    //   homeController.update();
                    //   homeController.clearLazyloadingForOnneNow();
                    //   homeController.clearLazyloadingForAboutMe();
                    //   homeController.pageNumberForOnneMe = 1;
                    //   homeController.onneNow = OnneNow();
                    //   homeController.aboutMeInsights = AboutMeInsights();
                    //   homeController.onneNowApiCallCount++;
                    //   homeController.aboutMeApiCallCount++;
                    //   homeController.getOnneNow(homeController.currentOnneNowDate);
                    //   homeController.aboutMe();
                    //   Get.find<MeetController>().currentCardStep = 0;
                    //   Get.find<MeetController>().clearDataForLazyLoading();
                    //   // await Get.find<MeetController>().getMeetUsers(false);
                    //   await Get.find<MeetController>().getMeetUsersCardView(false);
                    //   await Get.find<MeetController>().getMeetUsersGridView(false);
                    //   if (Get.find<MeetController>().isGridView) {
                    //     Get.find<MeetController>().switchToGridView();
                    //   } else {
                    //     Get.find<MeetController>().switchToCardView();
                    //   }
                    //   Get.find<MeetController>().update();

                    //   // Reload Match data after upgrade
                    //   matchController.clearDataForLazyLoading();
                    //   matchController.isMatchinitcalled = false;
                    //   await matchController.getMatches(false);
                    //   // getPurchaseHistory();
                    // } else if (Get.currentRoute.split("/")[1] == "CompatibilityScreen") {
                    //   matchController.currentSwipePageIndex = 0;
                    //   matchController.currentCardStep = 0;
                    //   matchController.update();
                    //   // matchController.clearDataForLazyLoading();
                    //   matchController.compatibility = Compatibility();
                    //   matchController.pageNumberForCompatibility = 1;
                    //   await matchController.getCompatibility(matchController.currentCompatibilityUserFk!);
                    //   // Get.back();
                    // }
                    // else if (Get.currentRoute.split("/")[1] == "MeetScreen") {
                    //   Get.find<MeetController>().currentCardStep = 0;
                    //   Get.find<MeetController>().clearDataForLazyLoading();
                    //   await Get.find<MeetController>().getMeetUsers(false);
                    //   Get.find<MeetController>().update();
                    // }
                    global.user!.isPremiumUser = true;
                    global.user!.accountType = "PREMIUM";
                    global.saveUser(global.user!);
                    Get.find<SplashController>().update();
                  } else {
                    // global.showSnackBar(textContent, true);
                  }
                }
              });
            }
          }
        }
      },
    );

    // if (productItem != null && productItem.transactionStateIOS == TransactionState.purchased && (latestDate == null || ((env == "production" && DateTime.now().difference(latestDate!).inDays > 30) || (env == "sandbox" && DateTime.now().difference(latestDate!).inMinutes > 5)))) {
    //   FlutterInappPurchase.instance.finishTransaction(productItem);

    //   print("puchasedItem listener " + productItem.toString());
    //   IAPItem iapItem = items.firstWhere((e) => e.productId == productItem.productId);
    //   print("purchased Item " + iapItem.toString());
    //   await apiHelper.upgradeSubscription().then((result) async {
    //     if (result != null) {
    //       if (result.errorId == 0) {
    //         if (Get.currentRoute.split("/")[1] == "MainBottomScreen") {
    //           homeController.currentCardStepForTodayOnne = 0;
    //           homeController.currentSwipePageIndexForTodayOnne = 0;
    //           homeController.update();
    //           homeController.clearLazyloadingForOnneNow();
    //           homeController.onneNow = OnneNow();
    //           homeController.onneNowApiCallCount++;
    //           await homeController.getOnneNow(homeController.currentOnneNowDate);
    //           getPurchaseHistory();
    //         }
    //       }
    //       // if (result.errorId == 0) {
    //       // if (Get.find<HomeController>().aboutMeInsights != null && Get.find<HomeController>().aboutMeInsights?.isPremiumAccount != null && !Get.find<HomeController>().aboutMeInsights!.isPremiumAccount!) {
    //       //   Get.find<HomeController>().aboutMeInsights?.isPremiumAccount = true;
    //       //   Get.find<HomeController>().currentCardStep = 0;
    //       //   Get.find<HomeController>().update();
    //       // }
    //       // if (Get.find<HomeController>().onneNow != null && Get.find<HomeController>().onneNow?.isPremiumAccount != null && !Get.find<HomeController>().onneNow!.isPremiumAccount!) {
    //       //   Get.find<HomeController>().onneNow?.isPremiumAccount = true;
    //       //   Get.find<HomeController>().currentCardStepForTodayOnne = 0;
    //       //   Get.find<HomeController>().update();
    //       // }
    //       // if (Get.find<MeetController>().onneMeet != null && Get.find<MeetController>().onneMeet?.isLimitReached != null && !Get.find<MeetController>().onneMeet!.isLimitReached!) {
    //       //   // global.onniNow.isPremiumAccount = true;
    //       //   // Get.find<MeetController>().onneMeet.is
    //       //   Get.find<HomeController>().onneNow?.isPremiumAccount = true;
    //       //   Get.find<HomeController>().update();
    //       // }
    //       // update();
    //       // }
    //     }
    //   });
    // } else if (productItem != null && productItem.transactionStateIOS == TransactionState.purchased) {
    //   global.showSnackBar(Text("You are currently subscribed to this"), false);
    // }
  }

  initInAppPurchase({bool? isDowngradeCheck}) async {
    try {
      if (Platform.isIOS) {
        env = await getEnvironment();
      }
      print("ios mode : " + env.toString());
      var result = await FlutterInappPurchase.instance.initialize();
      // if (!mounted) return;
      // Check if the service is connected
      var result2 = await FlutterInappPurchase.instance.isReady();
      print('IAP Service is ready: $result2');

      conectionSubscription = FlutterInappPurchase.connectionUpdated.listen((connected) {
        print('connected: $connected');
      }, onError: (e) {
        print("On error " + e.toString());
      });

      purchaseUpdatedSubscription = FlutterInappPurchase.purchaseUpdated.listen(
        (productItem) async {
          try {
            global.hideLoader();
            FlutterInappPurchase.instance.finishTransaction(productItem!);
            if (Platform.isIOS) {
              handlePurchaseListenForIos(productItem);
            } else {
              String accessToken = await getAccessToken();
              print("accessToken for in-app purchase : " + accessToken);
              // handle for android
              handlePurchaseListenForAndroid(productItem!.productId!, productItem.purchaseToken!, accessToken);
            }
          } catch (err) {
            print('Error on purchaseUpdate ${err.toString()}');
          }
        },
        onDone: () {
          print("onData has been called");
        },
      );

      purchaseErrorSubscription = FlutterInappPurchase.purchaseError.listen((purchaseError) {
        global.hideLoader();
        print('purchase-error: $purchaseError');
        global.showSnackBar(Text(purchaseError?.message ?? "Something went wrong"), false);
      }, onError: (e) {
        print("FlutterInappPurchase.purchaseError - onError():" + e.toString());
      });
      String accessToken = await getAccessToken();
      print("accessToken for in-app purchase : " + accessToken);
      await getProduct();
      await getPurchaseHistory();
      await _getPurchases(isDowngradeCheck: isDowngradeCheck);
    } catch (e) {
      print("Exception - base.dart - _initInAppPurchase():" + e.toString());
    }
  }
}
