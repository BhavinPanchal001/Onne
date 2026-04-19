import 'package:get/get.dart';

import '../controllers/color_controller.dart';

class ReprortType {
  String? reportText;
  int? reportId;
  bool? isSelected = false;
  String? iconUrl;
//IconUrlDarkMode3x IconUrlLightMode3x

  ReprortType({this.reportId, this.reportText, this.isSelected, this.iconUrl});

  Map<String, dynamic> toJson() => {
        'ReasonText': reportText,
        'Id': reportId,
      };

  ReprortType.fromJson(Map<String, dynamic> json) {
    try {
      reportId = json['Id'];
      reportText = json['ReasonText'];
      iconUrl = Get.find<ColorController>().isDarkMode == false
          ? json['IconUrlDarkMode3x']
          : json['IconUrlLightMode3x'];
    } catch (e) {
      print("Exception - ReprortTypeModel.dart - ReprortType.fromJson():$e");
    }
  }
}
