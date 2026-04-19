class IOSLatestReceiptInfo {
  String? productId;
  DateTime? purchaseDate;
  DateTime? expiryDate;
  IOSLatestReceiptInfo({
    this.productId,
  });

  IOSLatestReceiptInfo.fromJson(Map<String, dynamic> json) {
    try {
      productId = json['product_id'];
      purchaseDate = (json['purchase_date_ms'] != null && json['purchase_date_ms'] != "") ? DateTime.fromMillisecondsSinceEpoch(int.parse(json['purchase_date_ms']), isUtc: true).toLocal() : null;
      expiryDate = (json['expires_date_ms'] != null && json['expires_date_ms'] != "") ? DateTime.fromMillisecondsSinceEpoch(int.parse(json['expires_date_ms']), isUtc: true).toLocal() : null;
    } catch (e) {
      print("Exception - IOSLatestReceiptInfoModel.dart - IOSLatestReceiptInfo.fromJson():" + e.toString());
    }
  }
}
