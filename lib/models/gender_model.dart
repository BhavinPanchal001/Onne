class Gender {
  int? id;
  String? code;
  String? text;
  bool? isSelected = false;

  Gender({this.id, this.code, this.text, this.isSelected});

  Gender.fromJson(Map<String, dynamic> json) {
    try {
      text = json['Text'];
      code = json['Code'];
      id = json['Id'];
    } catch (e) {
      print("Exception - GenderModel.dart - Gender.fromJson():" + e.toString());
    }
  }
}
