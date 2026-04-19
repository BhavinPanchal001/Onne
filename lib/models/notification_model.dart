import 'package:intl/intl.dart';
import 'package:onneai_app/models/date_time_model.dart';

class NotificationModel {
  String? description;
  DateTime? createdAt;
  int? notificationId;
  String? title;
  String? image;
  String? senderName;
  bool? isRead;
  String? notificationType;
  String? senderId;

  NotificationModel(
      {this.description,
      this.createdAt,
      this.notificationId,
      this.image,
      this.notificationType,
      this.senderId,
      this.senderName,
      this.isRead});
  Map<String, dynamic> toJson() => {
        'description': description,
        'notificationId': notificationId,
        'title': title,
        'image': image,
        'isRead': isRead,
        'SenderName': senderName,
        'notificationTypeId': notificationType,
        'senderId': senderId,
      };

  NotificationModel.fromJson(Map<String, dynamic> json) {
    try {
      title = json['Detail'];
      description = json['description'];
      senderName = json['SenderName'];
      notificationId = json['NotificationId'];
      // createdAt = json['CreatedDate'] != null
      //     ? DateFormat("M/d/yyyy h:mm:ss a")
      //         .parse(json['CreatedDate'], true)
      //         .toLocal()
      //     : DateTime.now();
      createdAt = json['CreatedDate'] != null
          ? DateTime.parse(json['CreatedDate'] + "Z").toLocal()
          : DateTime.now();
      image = json['image'];
      isRead = json['IsRead'];
      notificationType = (json['NotificationTypeId'] != "" &&
              json['NotificationTypeId'] != null)
          ? json['NotificationTypeId'].toString()
          : "";
      senderId = (json['SenderId'] != "" && json['SenderId'] != null)
          ? json['SenderId'].toString()
          : "";
    } catch (e) {
      print(
          'Exception - NotificationModelModel.dart - NotificationModel.fromJson():$e');
    }
  }
}
