import 'package:onneai_app/models/ios_latest_receipt_info_model.dart';
import 'package:onneai_app/models/ios_pending_renewal_info_model.dart';
import 'package:onneai_app/models/ios_receipt_model.dart';

class InAppPurchaseResponseIOS {
  String? environment;
  IOSReceipt? receipt;
  List<IOSLatestReceiptInfo>? latestReceiptInfo = [];
  String? latestReceipt;
  List<IOSPendingRenewalInfo>? pendingRenewalInfo = [];

  InAppPurchaseResponseIOS({this.environment, this.receipt, this.latestReceipt, this.latestReceiptInfo, this.pendingRenewalInfo});

  InAppPurchaseResponseIOS.fromJson(Map<String, dynamic> json) {
    try {
      environment = json['environment'];
      receipt = json['receipt'] != null ? IOSReceipt.fromJson(json['receipt']) : null;
      latestReceiptInfo = (json['latest_receipt_info'] != null && json['latest_receipt_info'] != []) ? List<IOSLatestReceiptInfo>.from(json['latest_receipt_info'].map((e) => IOSLatestReceiptInfo.fromJson(e))).toList() : [];
      pendingRenewalInfo = (json['pending_renewal_info'] != null && json['pending_renewal_info'] != []) ? List<IOSPendingRenewalInfo>.from(json['pending_renewal_info'].map((e) => IOSPendingRenewalInfo.fromJson(e))).toList() : [];
    } catch (e) {
      print("Exception - InAppPurchaseResponseIOSModel.dart - InAppPurchaseResponseIOS.fromJson():" + e.toString());
    }
  }
}
