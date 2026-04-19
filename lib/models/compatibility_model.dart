import 'package:onneai_app/models/insights_model.dart';

class Compatibility {
  int? user1Fk;
  int? user2Fk;
  double? compatibilityPercentage;
  List<Insights>? insightsList = [];
  bool? isMatch = false;
  bool? isPremiumAccount;
  bool? isOnline = false;
  bool? isLimitReached;
  bool? isCompatibilityRecordFinished = false;
  Compatibility(
      {this.compatibilityPercentage,
      this.insightsList,
      this.isPremiumAccount,
      this.user1Fk,
      this.user2Fk,
      this.isMatch,
      this.isOnline,
      this.isLimitReached,
      this.isCompatibilityRecordFinished = false});

  Compatibility.fromJson(Map<String, dynamic> json) {
    try {
      user1Fk = json['user1Fk'];
      user2Fk = json['user2Fk'];
      isMatch = json['isMatch'] ?? false;
      compatibilityPercentage = json['compatibilityPercentage'] != null
          ? double.parse(json['compatibilityPercentage'].toString())
          : null;
      isPremiumAccount = json['isPremiumAccount'];
      isOnline = json['isOnline'] ?? false;
      insightsList = json['insights'] != null
          ? new List<Insights>.from(
              json['insights'].map((x) => Insights.fromJson(x)))
          : null;
      isLimitReached = json['isLimitReached'] ?? false;
    } catch (e) {
      print(
          "Exception - competibilityModel.dart - Compatibility.fromJson():$e");
    }
  }
}
