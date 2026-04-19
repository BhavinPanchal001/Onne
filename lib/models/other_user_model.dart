import 'package:onneai_app/models/date_time_model.dart';
import 'package:onneai_app/models/location_model.dart';

import 'zodiac_signs_model.dart';

class OtherUser {
  int? accountFk;
  String? name;
  String? firstName;
  String? lowercaseName;
  String? email;
  String? aboutMe;
  String? gender;
  String? lowercaseGender;
  int? followingsCount;
  int? followeesCount;
  int? postsCount;
  bool? profileIsLiked;
  DateTimeModel? dateOfBirth;
  DateTimeModel? utcDateOfBirth;
  int? requestId;
  List<ZodiacSigns>? zodiacSigns = [];
  String? profilePhotoUrl;
  String? backgroundPhotoUrl;
  String? profilePrivacyType;
  bool? meetUserLikesMe;
  Location? placeOfBirth;
  String? chatServerConnectionId;
  int? blockedContactFk;
  bool? isSelected = false;
  String? requesteeName;
  int? totalCount;
  double? distanceInKm;
  double? latitude;
  double? longitude;

  String? addedToChatDate;
  bool? isMatch;
  bool? isOnline;
  bool? isFavourite;
  bool? isFollowee;
  bool? isChatUser;
  bool? isPrivate;
  bool? isBlockedUser;
  bool? isRequestToFollowSent;
  String? synastry;
  Location? currentLocation;
  List<String>? interests = [];
  DateTimeModel? createdUTCDate;
  String? id;
  int? numberId;
  String? transactionId;
  String? status;
  String? documentType;
  double? compatibilityPercentage;
  int? matchFk;
  int? userFk;
  int? followeeFk;
  int? followerFk;
  int? favouriteFk;
  String? requesteeEmail;
  int? requestSentCount;
  bool? sendEmailToRequestee;

  OtherUser(
      {this.email,
      this.gender,
      this.blockedContactFk,
      this.name,
      this.distanceInKm,
      this.latitude,
      this.longitude,
      this.favouriteFk,
      this.profileIsLiked,
      this.aboutMe,
      this.isSelected,
      this.accountFk,
      this.addedToChatDate,
      this.backgroundPhotoUrl,
      this.chatServerConnectionId,
      this.createdUTCDate,
      this.zodiacSigns,
      this.currentLocation,
      this.requestId,
      this.compatibilityPercentage,
      this.matchFk,
      this.followerFk,
      this.dateOfBirth,
      this.documentType,
      this.followeesCount,
      this.followingsCount,
      this.id,
      this.interests,
      this.isBlockedUser,
      this.isChatUser,
      this.isFavourite,
      this.isFollowee,
      this.isMatch,
      this.isOnline,
      this.isRequestToFollowSent,
      this.lowercaseGender,
      this.lowercaseName,
      this.numberId,
      this.placeOfBirth,
      this.postsCount,
      this.profilePhotoUrl,
      this.profilePrivacyType,
      this.status,
      this.synastry,
      this.transactionId,
      this.utcDateOfBirth,
      this.userFk,
      this.firstName,
      this.requesteeEmail,
      this.requestSentCount,
      this.sendEmailToRequestee,
      this.followeeFk,
      this.totalCount,
      this.requesteeName,
      this.meetUserLikesMe});

  Map<String, dynamic> toJson() => {
        'accountFk': accountFk,
        'name': name,
        'lowercaseName': lowercaseName,
        'email': email,
        'ProfileIsLiked': profileIsLiked ?? false,
        'aboutMe': aboutMe,
        'Gender': gender,
        'lowercaseGender': lowercaseGender,
        'followingsCount': followingsCount,
        'followeesCount': followeesCount,
        'postsCount': postsCount,
        'DateOfBirth': dateOfBirth,
        'utcDateOfBirth': utcDateOfBirth,
        "firstName": firstName,
        'profilePhotoUrl': profilePhotoUrl,
        'RequestId': requestId,
        'backgroundPhotoUrl': backgroundPhotoUrl,
        'profilePrivacyType': profilePrivacyType,
        'placeOfBirth': placeOfBirth,
        'chatServerConnectionId': chatServerConnectionId,
        'addedToChatDate': addedToChatDate,
        'isMatch': isMatch ?? false,
        'isOnline': isOnline ?? false,
        'blockedContactFk': blockedContactFk,
        'isFavourite': isFavourite ?? false,
        'isFollowee': isFollowee ?? false,
        'isChatUser': isChatUser ?? false,
        'isBlockedUser': isBlockedUser ?? false,
        'isRequestToFollowSent': isRequestToFollowSent ?? false,
        'synastry': synastry,
        'currentLocation': currentLocation,
        'interests': interests,
        'createdUTCDate': createdUTCDate,
        'id': id,
        'numberId': numberId,
        'transactionId': transactionId,
        'status': status,
        'documentType': documentType,
        'favouriteFk': favouriteFk,
        'MeetUserLikesMe': meetUserLikesMe,
      };

  OtherUser.fromJson(Map<String, dynamic> json) {
    try {
      accountFk = json['accountFk'];
      followeeFk = json['followeeFk'];
      followerFk = json['followerFk'];
      name = json['name'];
      firstName = json['firstName'];
      lowercaseName = json['lowercaseName'];
      profileIsLiked = json['ProfileIsLiked'] ?? false;
      blockedContactFk = json['blockedContactFk'];
      email = json['email'];
      aboutMe = json['aboutMe'];
      gender = json['Gender'] ?? json['gender'];
      requestId = json['RequestId'];
      lowercaseGender = json['lowercaseGender'];
      followingsCount = json['followingsCount'];
      followeesCount = json['followeesCount'];
      postsCount = json['postsCount'];
      zodiacSigns = json['ZodiacSigns'] != null
          ? List<ZodiacSigns>.from(
              json['ZodiacSigns'].map((x) => ZodiacSigns.fromJson(x)))
          : [];
      dateOfBirth = json['DateOfBirth'] != null
          ? DateTimeModel.fromJson(json['DateOfBirth'])
          : null;
      utcDateOfBirth = json['utcDateOfBirth'] != null
          ? DateTimeModel.fromJson(json['utcDateOfBirth'])
          : null;
      profilePhotoUrl = json['profilePhotoUrl'];
      backgroundPhotoUrl = json['backgroundPhotoUrl'];
      profilePrivacyType = json['profilePrivacyType'];
      placeOfBirth = json['placeOfBirth'] != null
          ? Location.fromJson(json['placeOfBirth'])
          : null;
      chatServerConnectionId = json['chatServerConnectionId'];
      addedToChatDate = json['addedToChatDate'];
      isMatch = json['isMatch'];
      // latitude = json['Latitude'];

      if (json['Latitude'] is num) {
        // Direct decimal value
        latitude = json['Latitude'].toDouble();
      } else if (json['Latitude'] is Map<String, dynamic>) {
        // Nested object → use "Decimal"
        latitude = (json['Latitude']['Decimal'] as num?)?.toDouble();
      }
      if (json['Longitude'] is num) {
        // Direct decimal value
        longitude = json['Longitude'].toDouble();
      } else if (json['Longitude'] is Map<String, dynamic>) {
        // Nested object → use "Decimal"
        longitude = (json['Longitude']['Decimal'] as num?)?.toDouble();
      } else {
        longitude = null;
      }

      // longitude = json['Longitude'];
      isOnline = json['isOnline'];
      isFavourite = json['isFavourite'];
      isFollowee = json['isFollowee'];
      isChatUser = json['isChatUser'];
      isPrivate = json['isPrivate'] ?? false;
      meetUserLikesMe = json['MeetUserLikesMe'];
      isBlockedUser = json['isBlockedUser'];
      isRequestToFollowSent = json['isRequestToFollowSent'] ?? false;
      synastry = json['synastry'];
      currentLocation = json['currentLocation'] != null
          ? Location.fromJson(json['currentLocation'])
          : null;
      createdUTCDate = json['createdUTCDate'] != null
          ? DateTimeModel.fromJson(json['createdUTCDate'])
          : null;
      id = json['id'];
      numberId = json['numberId'];
      transactionId = json['transactionId'];
      status = json['status'];
      documentType = json['documentType'];
      userFk = json['userFk'];
      matchFk = json['matchFk'];
      favouriteFk = json['favouriteFk'];
      requesteeEmail = json['RequesteeEmail'];
      requestSentCount = json['RequestSentCount'];
      sendEmailToRequestee = json['SendEmailToRequestee'];
      requesteeName = json['RequesteeName'] ?? "";
      totalCount = json['TotalCount'] ?? 0;
      compatibilityPercentage = json['compatibilityPercentage'] != null
          ? double.parse(json['compatibilityPercentage'].toString())
          : 0.0;
      interests = json['interests'] != null
          ? List<String>.from(json['interests'])
          : null;
    } catch (e) {
      print("Exception - otherUserModel.dart - OtherUser.fromJson():" +
          e.toString());
    }
  }
}
