import 'package:onneai_app/models/gender_model.dart';

class AssetData {
  String? loginBackgroundImage;
  String? signUpBackgroundImage;
  String? madeForYouBackgroundImage;
  String? forgotPasswordBackgroundImage;
  String? defaultProfileImage;
  String? loaderImage;

  String? text;
  String? title;
  String? logoUrl;
  List<String> statusBar = [];
  List<String> userProfile = [];
  List<String> settings = [];
  List<String> onniNow = [];
  List<Gender> genderTypes = [];

  AssetData();

  AssetData.fromJson(Map<String, dynamic> json) {
    try {
      loginBackgroundImage = json['loginBackgroundImage'];
      signUpBackgroundImage = json['signUpBackgroundImage'];
      madeForYouBackgroundImage = json['madeForYouBackgroundImage'];
      forgotPasswordBackgroundImage = json['forgotPasswordBackgroundImage'];

      defaultProfileImage = json['defaultProfileImage'];
      loaderImage = json['loaderImage'];

      text = json['text'];
      title = json['title'];
      logoUrl = json['logoUrl'];
      genderTypes = json['GenderTypes'] != null
          ? List<Gender>.from(
              json['GenderTypes'].map((x) => Gender.fromJson(x)))
          : [];
      statusBar = json["activeModules"] != null
          ? json["activeModules"]["statusBar"] != null
              ? List<String>.from(json["activeModules"]["statusBar"])
              : statusBar
          : statusBar;
      userProfile = json["activeModules"] != null
          ? json["activeModules"]["userProfile"] != null
              ? List<String>.from(json["activeModules"]["userProfile"])
              : userProfile
          : userProfile;

      settings = json["activeModules"] != null
          ? json["activeModules"]["settings"] != null
              ? List<String>.from(json["activeModules"]["settings"])
              : settings
          : settings;

      onniNow = json["activeModules"] != null
          ? json["activeModules"]["onniNow"] != null
              ? List<String>.from(json["activeModules"]["onniNow"])
              : onniNow
          : onniNow;
    } catch (e) {
      print("Exception - AssetDataModel.dart - AssetData.fromJson():" +
          e.toString());
    }
  }
}
