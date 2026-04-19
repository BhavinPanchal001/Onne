import 'package:onneai_app/models/other_user_model.dart';

class DataModel {
  int? userFk;
  bool? isLimitReached;

  bool? isPremiumAccount = false;
  List<OtherUser>? userList = [];
  bool? isCardRecordFinished = false;
  DataModel(
      {this.userFk,
      this.isLimitReached,
      this.userList,
      this.isPremiumAccount,
      this.isCardRecordFinished});

  DataModel.fromJson(Map<String, dynamic> json) {
    try {
      userFk = json['userFk'];
      isLimitReached = json['isLimitReached'];
      isPremiumAccount = json['isPremiumAccount'] ?? false;
      userList = json['matches'] != null
          ? List<OtherUser>.from(
              json['matches'].map((x) => OtherUser.fromJson(x)))
          : json['meetUsers'] != null
              ? List<OtherUser>.from(
                  json['meetUsers'].map((x) => OtherUser.fromJson(x)))
              : [];
    } catch (e) {
      print("Exception - DataModelModel.dart - DataModel.fromJson():$e");
    }
  }
}
