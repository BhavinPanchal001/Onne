import 'package:screenshot/screenshot.dart';

class Insights {
  String? text;
  double? scrore;
  String? tag;
  String? icon;
  String? icon1x;
  String? icon2x;
  String? icon3x;
  Insights({
    this.icon,
    this.icon1x,
    this.icon2x,
    this.icon3x,
    this.scrore,
    this.tag,
    this.text,
  });

  Map<String, dynamic> toJson() => {
        'icon': icon,
        'icon1x': icon1x,
        'icon2x': icon2x,
        'icon3x': icon3x,
        'scrore': scrore,
        'tag': tag,
        'text': text,
      };

  Insights.fromJson(Map<String, dynamic> json) {
    try {
      icon = json['icon'];
      icon1x = json['icon1x'];
      icon2x = json['icon2x'];
      icon3x = json['icon3x'];
      scrore = json['scrore'];
      tag = json['tag'];
      text = json['text'];
    } catch (e) {
      print("Exception - insightsModel.dart - Insights.fromJson():" + e.toString());
    }
  }
}
