class IOSReceipt {
  String? bundleId;
  DateTime? originalPurchaseDate;

  IOSReceipt({this.bundleId, this.originalPurchaseDate});

  IOSReceipt.fromJson(Map<String, dynamic> json) {
    try {
      bundleId = json['bundle_id'];
      originalPurchaseDate = (json['original_purchase_date_ms'] != null && json['original_purchase_date_ms'] != "") ? DateTime.fromMillisecondsSinceEpoch(int.parse(json['original_purchase_date_ms']) * 1000, isUtc: true).toLocal() : null;
    } catch (e) {
      print("Exception - IOSReceiptModel.dart - IOSReceipt.fromJson():" + e.toString());
    }
  }
}
