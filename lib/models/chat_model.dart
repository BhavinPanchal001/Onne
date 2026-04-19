import 'package:onneai_app/models/message_model.dart';

class Chat {
  int? chatId;
  int? user1Fk;
  int? user2Fk;
  String? name;
  String? profilePhotoUrl;
  bool? isOnline;
  bool? isFavourite;
  String? firstName;
  bool? isBlockedUser;
  double? compatibilityPercentage;
  int? unreadMessagesCount;
  String? latestMessageText;
  int? latestMessageSentTimeStamp;
  List<Message>? messages = [];
  bool? isMatch = false;

  Chat({
    this.profilePhotoUrl,
    this.name,
    this.user2Fk,
    this.isMatch,
    this.user1Fk,
    this.firstName,
    this.compatibilityPercentage,
    this.chatId,
    this.isBlockedUser,
    this.isFavourite,
    this.isOnline,
    this.latestMessageSentTimeStamp,
    this.latestMessageText,
    this.messages,
    this.unreadMessagesCount,
  });

  Chat.fromJson(Map<String, dynamic> json) {
    try {
      profilePhotoUrl = json['ProfilePhotoUrl'];
      name = json['Name'];
      isMatch = json['IsMatch'] ?? false;
      user2Fk = json['User2Fk'];
      user1Fk = json['User1Fk'];
      compatibilityPercentage =
          json['CompatibilityPercentage'] != null ? double.parse(json['CompatibilityPercentage'].toString()) : null;
      chatId = int.tryParse(json['ChatId']?.toString() ?? '');
      isBlockedUser = json['IsBlockedUser'];
      isFavourite = json['IsFavourite'];
      firstName = json['FirstName'];
      isOnline = json['IsOnline'];
      latestMessageSentTimeStamp = json['LatestMessageSentDateTs'];
      latestMessageText = json['LatestMessageText'];
      var messagesJson = json['Messages'] ?? json['messages'];
      messages = messagesJson != null ? List<Message>.from(messagesJson.map((e) => Message.fromJson(e))) : null;
      unreadMessagesCount = json['UnreadMessageCount'];
    } catch (e) {
      print("Exception - chatModel.dart - Chat.fromJson():" + e.toString());
    }
  }
}
