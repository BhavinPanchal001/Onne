class IOSPendingRenewalInfo {
  String? autoRenewProductId;
  String? productId;
  String? autoRenewStatus;
  IOSPendingRenewalInfo({this.autoRenewProductId, this.productId, this.autoRenewStatus});

  IOSPendingRenewalInfo.fromJson(Map<String, dynamic> json) {
    try {
      autoRenewProductId = json['auto_renew_product_id'];
      productId = json['product_id'];
      autoRenewStatus = json['auto_renew_status'];
    } catch (e) {
      print("Exception - IOSPendingRenewalInfoModel.dart - IOSPendingRenewalInfo.fromJson():" + e.toString());
    }
  }
}
