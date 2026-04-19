import 'package:onneai_app/models/insights_model.dart';

class AboutMeInsights {
  bool? isPremiumAccount;
  List<Insights>? insightsList = [];
  bool? isLimitReached;
  bool? isAboutMeOnneRecordFinished = false;
  AboutMeInsights(
      {this.insightsList,
      this.isPremiumAccount,
      this.isLimitReached,
      this.isAboutMeOnneRecordFinished = false});

  AboutMeInsights.fromJson(Map<String, dynamic> json) {
    try {
      isPremiumAccount = json['isPremiumAccount'];
      isLimitReached = json['isLimitReached'] ?? false;
      insightsList = json['insights'] != null
          ? new List<Insights>.from(
              json['insights'].map((x) => Insights.fromJson(x)))
          : null;
    } catch (e) {
      print(
          "Exception - aboutMeInsightsModel.dart - AboutMeInsights.fromJson():$e");
    }
  }
}
