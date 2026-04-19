import 'package:onneai_app/models/insights_model.dart';

class OnneNow {
  int? day;
  int? month;
  int? year;
  int? hour;
  int? minute;
  int? second;
  int? userFk;
  double? compatibilityPercentage;
  double? compatibilityScore;
  List<Insights>? insightsList = [];
  bool? isLimitReached;
  bool? isPremiumAccount;
  String? id;
  int? numberId;
  int? transactionId;
  String? status;
  String? documentType;
  bool? isTodayOnneRecordFinished = false;
  OnneNow({this.insightsList, this.isTodayOnneRecordFinished = false});

  OnneNow.fromJson(Map<String, dynamic> json) {
    try {
      day = json['day'];
      month = json['month'];
      year = json['year'];
      hour = json['hour'];
      minute = json['minute'];
      second = json['second'];
      userFk = json['userFk'];
      compatibilityPercentage = json['compatibilityPercentage'] != null
          ? double.parse(json['compatibilityPercentage'].toString())
          : null;
      compatibilityScore = json['compatibilityScore'] != null
          ? double.parse(json['compatibilityScore'].toString())
          : null;
      insightsList = json['insights'] != null
          ? new List<Insights>.from(
              json['insights'].map((x) => Insights.fromJson(x)))
          : null;
      isLimitReached = json['isLimitReached'];
      isPremiumAccount = json['isPremiumAccount'];
      id = json['id'];
      numberId = json['numberId'];
      transactionId = json['transactionId'];
      status = json['status'];
      documentType = json['documentType'];
    } catch (e) {
      print("Exception - onniNowModel.dart - OnniNow.fromJson():$e");
    }
  }
}
