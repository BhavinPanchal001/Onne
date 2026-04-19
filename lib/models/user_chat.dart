//UserChat class for bind date DATA

import 'package:onneai_app/models/current_user_model.dart';

class UserChat {
  String? chatId;
  String? senderId;
  String? receiverId;
  String? message;
  DateTime? createdAt;
  CurrentUser? receiverUser;
  String? lastMessage;
  DateTime? lastMessageDateTime;
  int? unreadMessageCount;
  bool? isReadCompleted;
  String? image;
  bool? isAnotherUserOnline = false;
  String? lastMessageSenderId;
  List<String>? shopUserFcmTokens = [];
  bool? isLastMessageRead;
  String? senderFcmToken;
  String? receiverFcmToken;
  UserChat({
    this.chatId,
    this.senderId,
    this.isLastMessageRead,
    this.receiverId,
    this.message,
    this.isReadCompleted,
    this.createdAt,
    this.receiverUser,
    this.lastMessage,
    this.unreadMessageCount,
    this.lastMessageDateTime,
    this.isAnotherUserOnline,
    this.shopUserFcmTokens,
    this.senderFcmToken,
    this.receiverFcmToken,
    this.image,
    this.lastMessageSenderId,
  });

  factory UserChat.fromJson(Map<String, dynamic> json) => UserChat(
        chatId: json['chatId'],
        senderId: json['sender'] != null ? json['sender']['objectId'] : json['senderId'],
        receiverId: json['receiver'] != null ? json['receiver']['objectId'] : json['receiverId'],
        message: json['message'],
        createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']).toLocal() : null,
        receiverUser: json['receiverUser'] != null ? CurrentUser.fromJson(json['receiverUser']) : null,
        lastMessage: json['lastMessage'],
        unreadMessageCount: json['unreadMessageCount'] ?? 0,
        lastMessageDateTime: json['lastMessageDateTime'] != null ? DateTime.parse(json['lastMessageDateTime']['iso']).toLocal() : null,
        isReadCompleted: json['isReadCompleted'] ?? false,
        isAnotherUserOnline: json['isAnotherUserOnline'] ?? false,
        image: json['image'] != null ? json['image']['url'] : null,
        lastMessageSenderId: json['lastMessageSenderId'],
        isLastMessageRead: json['isLastMessageRead'] ?? false,
        senderFcmToken: json['sender'] != null ? json['sender']['fcmToken'] : null,
        receiverFcmToken: json['receiver'] != null ? json['receiver']['fcmToken'] : null,
        shopUserFcmTokens: (json['shopUserFcmTokens'] != null && json['shopUserFcmTokens'] != []) ? List<String>.from(json['shopUserFcmTokens']).toList() : [],
      );
  Map<String, dynamic> toJson() => {
        "chatId": chatId,
        "senderId": senderId,
        "receiverId": receiverId,
        "message": message,
        "createdAt": createdAt != null ? createdAt!.toIso8601String() : null,
        "lastMessage": lastMessage,
        "unreadMessageCount": unreadMessageCount,
        "lastMessageDateTime": lastMessageDateTime,
        "isReadCompleted": isReadCompleted,
        "isAnotherUserOnline": isAnotherUserOnline,
      };
}
