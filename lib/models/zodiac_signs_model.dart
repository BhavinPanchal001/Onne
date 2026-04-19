class ZodiacSigns {
  String? name;
  String? code;
  String? description;
  String? zodiacSignType;
  String? icon1xName;
  String? icon2xName;
  String? icon3xName;
  String? icon1xWhiteName;
  String? icon2xWhiteName;
  String? icon3xWhiteName;
  String? icon1xURL;
  String? icon2xURL;
  String? icon3xURL;
  ZodiacSigns();

  ZodiacSigns.fromJson(Map<String, dynamic> json) {
    try {
      name = json['name'];
      code = json['code'];
      description = json['description'];
      zodiacSignType = json['zodiacSignType'];
      icon1xName = json['icon1xName'];
      icon2xName = json['icon2xName'];
      icon3xName = json['icon3xName'];
      icon1xWhiteName = json['icon1xWhiteName'];
      icon2xWhiteName = json['icon2xWhiteName'];
      icon3xWhiteName = json['icon3xWhiteName'];

      icon1xURL = json['icon1xURL'];
      icon2xURL = json['icon2xURL'];
      icon3xURL = json['icon3xURL'];
    } catch (e) {
      print("Exception - zodiacSignsModel.dart - ZodiacSigns.fromJson():" + e.toString());
    }
  }
}
