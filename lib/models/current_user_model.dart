import 'package:onneai_app/models/date_time_model.dart';
import 'package:onneai_app/models/other_user_model.dart';
import 'package:onneai_app/models/photos_model.dart';
import 'package:onneai_app/models/zodiac_signs_model.dart';

class CurrentUser {
  String? accessToken;
  int? accountId;
  int? userId;
  String? userName;
  String? firstName;
  String? name;
  String? gender;
  String? role;
  String? appMode;
  bool? isOnline;
  String? appTheme;
  List<ZodiacSigns>? zodiacSigns = [];
  String? profilePictureUrl;
  String? placeOfBirthPlaceId;
  String? placeOfBirthPlaceName;
  Map<String, dynamic>? placeOfBirthPlaceLatLng;
  DateTimeModel? dateOfBirth;
  String? password;
  String? email;
  DateTime? lastPasswordUpdatedDateTime;
  bool? isMatch;
  bool? isPremiumUser;
  Photos? photos;
  String? accountType;
  List<OtherUser>? followers = [];
  List<OtherUser>? followees = [];
  List<OtherUser>? favorites = [];

  double? compatibilityPercentage;
  int? followingsCount;
  int? followeesCount;
  int? postsCount;
  int? followersCount;
  int? requestsToFollowCount;
  String? requestToFollowSentId;
  bool? isFavourite;
  bool? isFollowee;
  bool? isPrivate;
  double? latitude;
  double? longitude;

  String? backgroundPhotoUrl;
  String? aboutMe;
  List<String>? interests = [];
  int? day;
  int? month;
  int? year;
  int? hour;
  int? minute;
  int? second;
  int timeZone = 0;

  CurrentUser(
      {this.hour,
      this.firstName,
      this.role,
      this.placeOfBirthPlaceLatLng,
      this.photos,
      this.zodiacSigns,
      this.accountType,
      this.lastPasswordUpdatedDateTime,
      this.isOnline,
      this.isMatch,
      this.isPremiumUser,
      this.followers,
      this.followees,
      this.favorites});
  Map<String, dynamic>? toJson() {
    try {
      return {
        'accessToken': accessToken,
        'accountFk': accountId,
        'userId': userId,
        'name': name,
        'password': password,
        'userName': userName,
        'isMatch': isMatch ?? false,
        'aboutMe': aboutMe,
        'appMode': appMode,
        'appTheme': appTheme,
        'email': email,
        'profilePhotoUrl': profilePictureUrl,
        'placeOfBirthPlaceId': placeOfBirthPlaceId,
        'placeId': placeOfBirthPlaceId,
        'role': role,
        'isOnline': isOnline,
        'placeOfBirthPlaceName': placeOfBirthPlaceName,
        'Gender': gender,
        // 'dateOfBirth': day != null && month != null && year != null && hour != null && minute != null ? DateTimeModel(day: day, month: month, year: year, second: second, timeZone: timeZone, hour: hour, minute: minute) : null,
        'DateOfBirth': dateOfBirth,
        'latitude': latitude,
        'LastPasswordUpdatedDateTime':
            lastPasswordUpdatedDateTime != null ? lastPasswordUpdatedDateTime!.toIso8601String() : null,
        'longitude': longitude,
        'firstName': firstName,
        // 'isPremiumUser': accountType == "PREMIUM" ? true : false,
        'photos': photos,
        'AccountType': accountType,
        // 'isPremiumUser': isPremiumUser,
      };
    } catch (e) {
      print("Exception - userModel.dart - toJson():$e");
      return null;
    }
  }

  CurrentUser.fromJson(Map<String, dynamic> json) {
    try {
      accessToken = json['accessToken'];
      print("accessToken from login response: $accessToken");
      accountId = json['accountId'];
      userId = json['userId'];
      userName = json['userName'];
      name = json['name'];
      isMatch = json['isMatch'] ?? false;
      email = json['email'];
      isOnline = json['isOnline'];
      appMode = json['appMode'];
      appTheme = json['appTheme'];
      role = json['role'];
      profilePictureUrl = json['profilePhotoUrl'];
      placeOfBirthPlaceId = json['placeId'];
      gender = json['Gender'] ?? json['gender'];
      compatibilityPercentage =
          json['compatibilityPercentage'] != null ? double.parse(json['compatibilityPercentage'].toString()) : 0.0;
      followersCount = json['followersCount'] ?? 0;
      followingsCount = json['followingsCount'] ?? 0;
      zodiacSigns = json['zodiacSigns'] != null
          ? List<ZodiacSigns>.from(json['zodiacSigns'].map((x) => ZodiacSigns.fromJson(x)))
          : [];
      followers =
          json['Followers'] != null ? List<OtherUser>.from(json['Followers'].map((x) => OtherUser.fromJson(x))) : [];
      followees =
          json['Followees'] != null ? List<OtherUser>.from(json['Followees'].map((x) => OtherUser.fromJson(x))) : [];
      favorites =
          json['Favourites'] != null ? List<OtherUser>.from(json['Favourites'].map((x) => OtherUser.fromJson(x))) : [];
      followeesCount = json['followeesCount'];
      postsCount = json['postsCount'];
      requestsToFollowCount = json['requestsToFollowCount'];
      requestToFollowSentId = json['requestToFollowSentId'];
      isFavourite = json['isFavourite'] ?? false;
      isFollowee = json['isFollowee'] ?? false;
      isPrivate = json['isPrivate'] ?? false;
      backgroundPhotoUrl = json['backgroundPhotoUrl'];
      aboutMe = json['aboutMe'];
      firstName = json['firstName'];
      placeOfBirthPlaceName = json['placeOfBirthPlaceName'];
      interests = json['interests'] != null ? List<String>.from(json['interests']) : interests;
      // Handle both DateOfBirth and dateOfBirth keys
      var dateOfBirthJson = json['DateOfBirth'] ?? json['dateOfBirth'];
      dateOfBirth = dateOfBirthJson != null
          ? DateTimeModel.fromJson(dateOfBirthJson)
          : DateTimeModel(month: 01, year: 2000, day: 01);
      latitude = json['Latitude'] != null ? double.parse(json['Latitude'].toString()) : null;
      longitude = json['Longitude'] != null ? double.parse(json['Longitude'].toString()) : null;
      isPremiumUser = (json['AccountType'] != null && json['AccountType'] != "")
          ? json['AccountType'].toLowerCase() == "premium"
              ? true
              : false
          : json['isPremiumUser'] ?? false;
      photos = json['photos'] != null ? Photos.fromJson(json['photos']) : null;
      // lastPasswordUpdatedDateTime = (json['LastPasswordUpdatedDateTime'] != null && json['LastPasswordUpdatedDateTime'] != "") ? DateFormat("M/d/yyyy h:mm:ss a").parse(json['LastPasswordUpdatedDateTime'], true).toLocal() : null;
      lastPasswordUpdatedDateTime =
          (json['LastPasswordUpdatedDateTime'] != null && json['LastPasswordUpdatedDateTime'] != "")
              ? DateTime.parse(json['LastPasswordUpdatedDateTime']).toLocal()
              : null;
      accountType = json['AccountType'];
    } catch (e) {
      print("Exception - userModel.dart - User.fromJson():$e");
    }
  }
}
