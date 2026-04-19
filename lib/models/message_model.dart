import 'package:intl/intl.dart';

class Message {
  int? chatFk;
  int? senderFk;
  int? recipientFk;
  String? text;
  bool? isLatest;
  DateTime? sentDateTimeUTC;
  String? id;
  int? numberId;
  int? transactionId;
  String? status;
  DateTime? createdAt;
  String? documentType;
  bool? isReadCompleted;
  int? messageSentTimeStamp;
  bool? isNewlyArrived = false;
  bool? isShowTime = false;
  Message({
    this.text,
    this.chatFk,
    this.messageSentTimeStamp,
    this.recipientFk,
    this.isReadCompleted,
    this.senderFk,
    this.createdAt,
    this.isNewlyArrived,
    this.sentDateTimeUTC,
  });

  Message.fromJson(Map<String, dynamic> json) {
    final DateFormat dateFormat = DateFormat('M/d/yyyy h:mm:ss a');
    try {
      chatFk = json['category_id'];
      senderFk = json['senderFk'];
      recipientFk = json['recipientFk'];
      text = json['text'];
      messageSentTimeStamp = json['messageSentTimeStamp'];
      id = json['id'];
      numberId = json['numberId'];
      isReadCompleted = json['isReadCompleted'];
      transactionId = json['transactionId'];
      status = json['status'];
//  json['sentDateTimeUTC'] = "1678874400";
      // sentDateTimeUTC = (json['sentDateTimeUTC'] != null && json['sentDateTimeUTC'] != "") ? dateFormat.parse(json['sentDateTimeUTC']).toLocal() : null;
      // sentDateTimeUTC = (json['sentDateTimeUTC'] != null && json['sentDateTimeUTC'] != "") ? DateFormat("M/d/yyyy h:mm:ss a").parse(json['sentDateTimeUTC'], true).toLocal() : null;
      if (json['sentDateTimeUTC'] != null && json['sentDateTimeUTC'] != "") {
        String dateStr = json['sentDateTimeUTC'].toString();
        // Try parsing as ISO 8601 first, then as a numeric Unix timestamp
        DateTime? parsed = DateTime.tryParse(dateStr);
        if (parsed != null) {
          sentDateTimeUTC = parsed.toLocal();
        } else {
          sentDateTimeUTC = DateTime.fromMillisecondsSinceEpoch(int.parse(dateStr) * 1000, isUtc: true).toLocal();
        }
      } else if (messageSentTimeStamp != null) {
        sentDateTimeUTC = DateTime.fromMillisecondsSinceEpoch(messageSentTimeStamp!, isUtc: true).toLocal();
      } else {
        sentDateTimeUTC = DateTime.now();
      }
      documentType = json['documentType'];
    } catch (e) {
      print("Exception - messageModel.dart - Message.fromJson():" + e.toString());
    }
  }
}
