class DateTimeModel {
  int? day;
  int? month;
  int? year;
  int? hour;
  int? minute;
  int? second;
  int? timeZone;
  DateTimeModel({this.day, this.month, this.year, this.minute, this.hour, this.second, this.timeZone});
  Map<String, dynamic> toJson() => {
        'day': day,
        'month': month,
        'year': year,
        'minute': minute,
        // 'second': second,
        'hour': hour,
        // 'timeZone': timeZone,
      };

  DateTimeModel.fromJson(Map<String, dynamic> json) {
    try {
      day = json['day'];
      month = json['month'];
      year = json['year'];
      minute = json['minute'];
      second = json['second'];
      hour = json['hour'];
      timeZone = json['timeZone'];
    } catch (e) {
      print("Exception - dateTimeModel.dart - DateTimeModel.fromJson():" + e.toString());
    }
  }
}
