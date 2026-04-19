//flutter
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_wrappers.dart';
import 'package:get/get.dart';
import 'package:onneai_app/screens/login_screen.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:in_app_purchase/in_app_purchase.dart';

class InAppPurchaseController2 extends GetxController {
  final InAppPurchase _iap = InAppPurchase.instance;
  bool _isAvailable = false;
  bool _isSubscribed = false;
  final String _subscriptionId = 'premium_1';
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  Future<void> initConnection() async {
    _isAvailable = await _iap.isAvailable();
    if (_isAvailable) {
      // await _iap.restorePurchases();

      _subscription = _iap.purchaseStream.listen((purchaseDetailsList) {
        _handlePurchaseUpdates(purchaseDetailsList);
      }, onDone: () {
        _subscription?.cancel();
      }, onError: (error) {
        // Handle error here
      });
    }
    // Future<void> initStoreInfo() async {
    // if (!global.isAndroidPlatfrom!) {
    // if (Platform.isIOS) {
    //   var iosPlatformAddition = InAppPurchase.instance.getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>();
    //   await iosPlatformAddition.setDelegate(ExamplePaymentQueueDelegate());
    //   // }

    //   // }
    // }
  }

  Future<void> purchaseSubscription() async {
    if (!_isAvailable) return;

    final ProductDetailsResponse response = await _iap.queryProductDetails({_subscriptionId}.toSet());
    if (response.notFoundIDs.isNotEmpty) {
      // Handle the error that the product was not found
      return;
    }

    final ProductDetails productDetails = response.productDetails.first;
    final PurchaseParam purchaseParam = PurchaseParam(productDetails: productDetails);
    bool isdone = await _iap.buyNonConsumable(purchaseParam: purchaseParam);

    print("isdone : " + isdone.toString());
  }

  Future<void> _verifyPurchase(PurchaseDetails purchaseDetails) async {
    // Implement server-side verification or Apple receipt validation here
    _isSubscribed = true; // Set true after successful verification
    // Update your server with the subscription status if necessary
  }

  // Future _getPurchases({bool? isDowngradeCheck}) async {
  //  final QueryPurchaseDetailsResponse response = await _iap.
  //   print("_getPurchases ${items?.length}");
  //   // if (isDowngradeCheck != null && isDowngradeCheck && items?.length == 0) {
  //   //   if (purchaseHistory.length > 0) {
  //   //     // DateTime _lastDateOfTheMonth  = DateTime();
  //   //     // DateTi_purchaseHistory[0].transactionDate;
  //   //   }
  //   //   await apiHelper.downgradeSubsciption().then((result) {
  //   //     if (result != null) {
  //   //       if (result.errorId == 0) {}
  //   //     }
  //   //   });
  //   // }

  //   for (var item in items ?? []) {
  //     purchases.add(item);
  //     print("getPurchases item " + item.toString());
  //   }
  //   purchases = items ?? [];
  //   update();
  // }

  void _handlePurchaseUpdates(List<PurchaseDetails> purchaseDetailsList) {
    for (var purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        // Handle pending purchases
      } else if (purchaseDetails.status == PurchaseStatus.purchased) {
        _iap.completePurchase(purchaseDetails);
        // Verify purchase here (server-side or with Apple receipt validation)
        _verifyPurchase(purchaseDetails);
      } else if (purchaseDetails.status == PurchaseStatus.restored) {
        // Handle restored purchases
        _verifyPurchase(purchaseDetails);
      } else if (purchaseDetails.status == PurchaseStatus.error) {
        // Handle error in purchase
      }

      if (purchaseDetails.pendingCompletePurchase) {
        _iap.completePurchase(purchaseDetails);
      }
    }
  }

  // List<Map<String, dynamic>> availableColors = [
  //   {"colorName": "Green", "colorCode": Color(0xFF2CB9B0)},
  //   {"colorName": "Orange", "colorCode": Color(0xFFFE5E33)}
  // ];

  // Color secondaryBlueColor = Color(0xFF0C0D34);
  // Color secondaryLightBlackColor = Color(0xFF242548);
  // Color commonGreyColor = Color(0xFFD0D1D3);
  // Color primaryLightColor = Color(0xFFC9E9E7).withOpacity(0.5);

  // Color getCommonGreyBGColor() {
  //   return isDarkMode == true ? Color(0xFF35365B) : Color(0xFFF3F3F5);
  // }

  // Color getAppinioFirstBGColor() {
  //   return selectedColor == "Green" ? const Color(0xFFC9E9E7) : const Color(0xFFDEE8F7);
  // }

  // Color getAppinioSeconBGColor() {
  //   return selectedColor == "Green" ? const Color(0xFFA0D5D2) : const Color(0xFFC4D5EA);
  // }

  // Color getAppinioThirdBGColor() {
  //   return selectedColor == "Green" ? const Color(0xFF74BCB8) : const Color(0xFFB3C3DA);
  // }

  // Color getCommonPrimaryLightColor() {
  //   return isDarkMode == true ? Color(0xFFFAFAFA).withOpacity(0.08) : getCurrentAppColor().withOpacity(0.2);
  // }

  // Color getCurrentAppColor() {
  //   return availableColors.where((c) => c['colorName'] == selectedColor).first['colorCode'];
  // }

  bool? isDarkMode = true;

  String selectedColor = "Orange";
  @override
  void onInit() async {
    super.onInit();
  }
}

class ExamplePaymentQueueDelegate implements SKPaymentQueueDelegateWrapper {
  @override
  bool shouldContinueTransaction(SKPaymentTransactionWrapper transaction, SKStorefrontWrapper storefront) {
    return true;
  }

  @override
  bool shouldShowPriceConsent() {
    return false;
  }
}
