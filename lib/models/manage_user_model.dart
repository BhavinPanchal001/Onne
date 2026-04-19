// ignore_for_file: avoid_print

class ManageUserModel {
  String? subTitle;
  String? title;
  bool? isSelected = false;
  String? name;

  ManageUserModel({this.subTitle, this.title, this.isSelected = false});
  Map<String, dynamic> toJson() => {
        'subTitle': subTitle,
        'title': title,
      };

  ManageUserModel.fromJson(Map<String, dynamic> json) {
    try {
      name = json['name'];
      subTitle = json['subTitle'];
    } catch (e) {
      print('Exception - ManageUserModelModel.dart - ManageUserModel.fromJson():$e');
    }
  }
}
