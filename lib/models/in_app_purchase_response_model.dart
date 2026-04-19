class InAppPurchaseResponse {
  DateTime? startDateTime;
  DateTime? expiryDateTime;
  bool? autoRenewing;
  String? priceCurrencyCode;
  String? priceAmountMicros;
  String? countryCode;

  InAppPurchaseResponse({this.startDateTime, this.expiryDateTime, this.autoRenewing, this.priceAmountMicros, this.priceCurrencyCode, this.countryCode});

  InAppPurchaseResponse.fromJson(Map<String, dynamic> json) {
    try {
      autoRenewing = json['autoRenewing'] ?? false;
      priceCurrencyCode = json['priceCurrencyCode'];
      priceAmountMicros = json['priceAmountMicros'];
      countryCode = json['countryCode'];
      startDateTime = (json['startTimeMillis'] != null && json['startTimeMillis'] != "") ? DateTime.fromMillisecondsSinceEpoch(int.parse(json['startTimeMillis']), isUtc: true).toLocal() : null;
      expiryDateTime = (json['expiryTimeMillis'] != null && json['expiryTimeMillis'] != "") ? DateTime.fromMillisecondsSinceEpoch(int.parse(json['expiryTimeMillis']), isUtc: true).toLocal() : null;
    } catch (e) {
      print("Exception - InAppPurchaseResponseModel.dart - InAppPurchaseResponse.fromJson():" + e.toString());
    }
  }
}
