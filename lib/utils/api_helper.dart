import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:intl/intl.dart';
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/models/about_me_insights_model.dart';
import 'package:onneai_app/models/asset_data_model.dart';
import 'package:onneai_app/models/chat_model.dart';
import 'package:onneai_app/models/compatibility_model.dart';
import 'package:onneai_app/models/in_app_purchase_response_ios_model.dart';
import 'package:onneai_app/models/in_app_purchase_response_model.dart';
import 'package:onneai_app/models/location_model.dart';
import 'package:onneai_app/models/match_filter_model.dart';
import 'package:onneai_app/models/data_model.dart';
import 'package:onneai_app/models/meet_filter_model.dart';
import 'package:onneai_app/models/message_model.dart';
import 'package:onneai_app/models/notification_model.dart';
import 'package:onneai_app/models/onne_now_model.dart';
import 'package:onneai_app/models/other_user_model.dart';
import 'package:onneai_app/models/pending_invitation_model.dart';
import 'package:onneai_app/models/place_sugesssion_model.dart';
import 'package:onneai_app/models/report_type_model.dart';
import 'package:onneai_app/models/user_filter_model.dart';
import 'package:onneai_app/utils/firebase_options_old.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/models/current_user_model.dart';
import 'package:onneai_app/utils/api_result.dart';

class APIHelper {
  dynamic getAPIResult<T>(final response, T data) {
    try {
      dynamic result;
      result = APIResult.fromJson(response.body != "" ? json.decode(response.body) : {}, data);
      return result;
    } catch (e) {
      print("Exception - getAPIResult():$e");
    }
  }

  Future<dynamic> logIn(String userName, String password) async {
    try {
      // Do NOT log `userName` or `password`. This call previously wrote the
      // full credential pair into the device log on every login attempt.
      log("API Called => POST /api/Tokens/LoginAsync");
      var response = await http.post(
        // Uri.parse("https://onniaccountsservicestage.azurewebsites.net/api/tokens/loginAsync"),
        Uri.parse("https://onniapi.azurewebsites.net/api/Tokens/LoginAsync"),
        body: json.encode({"userName": userName, "password": password}),
        headers: await global.getApiHeaders(false),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        data = CurrentUser.fromJson(json.decode(response.body)["data"]);
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - logIn(): $e');
    }
    return null;
  }

  Future<dynamic> resetPassword(String userName, String password, String token) async {
    try {
      // Do NOT log `userName`, `password`, or the one-time reset token.
      log("API Called => POST /api/Accounts/ResetPasswordAsync");
      var response = await http.post(
        // Uri.parse("https://onniaccountsservicestage.azurewebsites.net/api/Accounts/ResetPasswordAsync"),
        Uri.parse("https://onniapi.azurewebsites.net/api/Accounts/ResetPasswordAsync"),
        body: json.encode({"userName": userName, "newPassword": password, "authorizationCode": token}),
        headers: await global.getApiHeaders(false),
      );
      dynamic data;

      if (response.statusCode == 200) {
        data = null;
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - logIn(): $e');
    }
    return null;
  }

  Future<dynamic> forgotPassword(String userName) async {
    try {
      var response = await http.post(
        Uri.parse(
            // "https://onniaccountsservicestage.azurewebsites.net/api/accounts/resetPasswordAsync"
            "https://onniapi.azurewebsites.net/api/Accounts/SendResetPasswordEmailAsync"),
        body: json.encode({"userName": userName}),
        headers: await global.getApiHeaders(false),
      );
      dynamic data;

      if (response.statusCode == 200) {
        data = null;
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - forgotPassword(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> getNowInsights(int userFk, DateTime currentDate, int pageNumber, int pageSize) async {
    try {
      String dateTime = DateFormat.yMd().add_jms().format(currentDate);
      print("Body params for getNowInsights : " +
          json.encode({
            "userFk": userFk,
            "transitUTCDateTime": dateTime,
            "pageNumber": pageNumber,
            "recordCount": pageSize,
          }));

      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/onniNow/getOnniNowAsync"),
        body: json.encode({
          "userFk": userFk,
          "transitUTCDateTime": dateTime,
          "pageNumber": pageNumber,
          "recordCount": pageSize,
        }),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        data = OnneNow.fromJson(json.decode(response.body)["data"]);
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getNowInsights(): $e');
    }
  }

  Future<dynamic> getInAppPurchaseDataForAndroid(
      String packageName, String productId, String token, String accessToken) async {
    try {
      var response = await http.get(
          Uri.parse(
              "https://androidpublisher.googleapis.com/androidpublisher/v3/applications/$packageName/purchases/subscriptions/$productId/tokens/$token"),
          headers: {"Authorization": "Bearer $accessToken"});
      dynamic data;

      if (response.statusCode == 200) {
        data = InAppPurchaseResponse.fromJson(json.decode(response.body));
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getNowInsights(): $e');
    }
  }

  Future<dynamic> getInAppPurchaseDataForIos(bool isSandBox, String receiptData, String appleSecret) async {
    try {
      // Guard against an unconfigured build. `global.appleSecret` is now fed
      // by `--dart-define=APPLE_SHARED_SECRET=...`; if the build pipeline
      // forgot to supply it, we would otherwise POST `"password": ""` to
      // Apple and get a generic rejection that looks like a legitimate
      // receipt failure. Fail loudly instead so QA notices at purchase time
      // and the caller can surface a "Configuration error" message to the
      // user instead of an opaque "Your subscription could not be verified".
      if (appleSecret.isEmpty) {
        log('getInAppPurchaseDataForIos: APPLE_SHARED_SECRET is not '
            'configured. Rebuild with '
            '--dart-define=APPLE_SHARED_SECRET=<value-from-app-store-connect> '
            'before validating iOS receipts.');
        return APIResult<InAppPurchaseResponseIOS>(
          errorId: -1,
          errorMessage: 'APPLE_SHARED_SECRET is not configured for this build.',
          data: null,
        );
      }

      var response = await http.post(
          Uri.parse(isSandBox
              ? "https://sandbox.itunes.apple.com/verifyReceipt"
              : "https://buy.itunes.apple.com/verifyReceipt"),
          body: jsonEncode({
            "receipt-data": receiptData,
            "password": appleSecret,
          }));
      dynamic data;

      if (response.statusCode == 200) {
        data = InAppPurchaseResponseIOS.fromJson(json.decode(response.body));
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getInAppPurchaseDataForIos(): $e');
    }
  }

  Future<dynamic> getMatches(MatchFilter matchFilter, int pageNumber, int pageSize) async {
    try {
      print(
          "getMatches  - json ${json.encode({"filter": matchFilter, "pageNumber": pageNumber, "pageSize": pageSize})}");
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/OnniMatch/GetMatchesAsync"),
        body: json.encode({"filter": matchFilter, "pageNumber": pageNumber, "pageSize": pageSize.toString()}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        data = DataModel.fromJson(json.decode(response.body)["data"]);
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getMatches(): $e');
    }
    return null;
  }

  Future<dynamic> addMatch(int matchFk) async {
    try {
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/OnniMatch/AddMatchAsync"),
        body: json.encode({"matchFk": matchFk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = int.parse(json.decode(response.body)["errorId"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - addMatch(): $e');
    }
    return null;
  }

  Future<dynamic> removeMatch(int matchFk) async {
    try {
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/OnniMatch/RemoveMatchAsync"),
        body: json.encode({"matchFk": matchFk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = int.parse(json.decode(response.body)["errorId"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - removeMatch(): $e');
    }
    return null;
  }

  Future<dynamic> getCompatibility(
      int user1Fk, int user2Fk, bool flgGetSynastryReport, int pageNumber, int pageSize) async {
    try {
      print("Body params for getCompatibility : " +
          json.encode({
            "user1Fk": user1Fk,
            "user2Fk": user2Fk,
            "flgGetSynastryReport": flgGetSynastryReport,
            "pageSize": pageSize,
            "pageNumber": pageNumber
          }));
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/synastry/getSynastryAsync"),
        body: json.encode({
          "user1Fk": user1Fk,
          "user2Fk": user2Fk,
          "flgGetSynastryReport": flgGetSynastryReport,
          "pageSize": pageSize,
          "pageNumber": pageNumber,
        }),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        data = Compatibility.fromJson(json.decode(response.body)["data"]);
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getCompatibility(): $e');
    }
  }

  Future<dynamic> reportUser(int reportUserId, int reportTypeId, String? reportText) async {
    try {
      var response = await http.post(
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/ReportProfile/AddReportProfileAsync"),
        body: json.encode({
          "ReportedUserId": reportUserId,
          "ReportItemTypeId": reportTypeId,
          "OtherText": reportText,
        }),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        // data = Compatibility.fromJson(json.decode(response.body)["data"]);
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getCompatibility(): $e');
    }
  }

  Future<dynamic> getUserProfile(int userFk) async {
    try {
      print("getUserProfile called");
      var response = await http.post(
        // Uri.parse("https://onnisettingsservice.azurewebsites.net/api/general/getGeneralProfileDataAsync"),
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/Profile/GetProfileDataAsync"),
        // Uri.parse("https://onnisettingsservice.azurewebsites.net/api/BasicAccount/GetBasicAccountInfoAsync"),
        body: json.encode({"userFk": userFk}),

        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        data = CurrentUser.fromJson(json.decode(response.body)["data"]);
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getUserProfile(): $e');
    }
    return null;
  }

  Future<dynamic> deleteProfilePhotoAsync() async {
    try {
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/Users/DeleteProfilePhotoAsync"),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = true;
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - deleteProfilePhotoAsync(): $e');
    }
    return null;
  }

  Future<dynamic> removeDeviceToken() async {
    try {
      var response = await http.get(
        // Uri.parse("https://onnisettingsservice.azurewebsites.net/api/general/getGeneralProfileDataAsync"),
        // Uri.parse("https://onniaccountsservicestage.azurewebsites.net/api/RegisterDevice/DeleteRegistrationAsync"),
        Uri.parse("https://onniapi.azurewebsites.net/api/RegisterDevice/DeleteRegistrationAsync"),
        // Uri.parse("https://onnisettingsservice.azurewebsites.net/api/BasicAccount/GetBasicAccountInfoAsync"),
        // body: json.encode({"userFk": userFk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;
// print("Response from removeDeviceToken : " + );
      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        // data = CurrentUser.fromJson(json.decode(response.body)["data"]);
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - removeDeviceToken(): $e');
    }
    return null;
  }

  Future<dynamic> getBasicAccountInfo() async {
    // specially for theme and app mode get
    try {
      var response = await http.get(
        // Uri.parse("https://onnisettingsservice.azurewebsites.net/api/general/getGeneralProfileDataAsync"),
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/BasicAccount/GetBasicAccountInfoAsync"),
        // Uri.parse("https://onnisettingsservice.azurewebsites.net/api/BasicAccount/GetBasicAccountInfoAsync"),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        data = CurrentUser.fromJson(json.decode(response.body)["data"]);
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getUserProfile(): $e');
    }
    return null;
  }

  Future<dynamic> getSearchUsers(UserFilter userFilter, int pageNumber, int pageSize) async {
    try {
      print("getSearchUsers called with searchText : " + userFilter.searchText.toString());
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/OnniMatch/GetOnniUsersAsync"),
        body: json.encode({"filter": userFilter, "pageNumber": pageNumber, "pageSize": pageSize.toString()}),
        headers: await global.getApiHeaders(
          true,
        ),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        data = List<OtherUser>.from(json.decode(response.body)["data"].map((x) => OtherUser.fromJson(x)));
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getUsers(): $e');
    }
    return null;
  }

  Future<dynamic> checkUserExist(String userName) async {
    try {
      log("API Called => https://onniaccountsservicestage.azurewebsites.net/api/accounts/isUserNameExistsAsync");
      var response = await http.post(
        // Uri.parse("https://onniaccountsservicestage.azurewebsites.net/api/accounts/isUserNameExistsAsync"),
        Uri.parse("https://onniapi.azurewebsites.net/api/Accounts/IsUserNameExistsAsync"),
        body: json.encode({"userName": userName}),
        headers: await global.getApiHeaders(false),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        data = json.decode(response.body)["data"];
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - checkUserExist(): $e');
    }
    return null;
  }

  Future<dynamic> getUnreadChatCount() async {
    try {
      var response = await http.get(
        Uri.parse("https://onnichatservice.azurewebsites.net/api/chat/getUnreadChatsCountAsync"),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = int.parse(json.decode(response.body)["data"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getUnreadChatCount(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> getUnreadNotificationCount() async {
    try {
      var response = await http.get(
        Uri.parse("https://onniapi.azurewebsites.net/api/Notifications/GetUnReadNotificationsCountAsync"),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = int.parse(json.decode(response.body)["data"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getUnreadChatCount(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> updateActiveChatForUser(int chatFk) async {
    try {
      var response = await http.post(
        Uri.parse("https://onnichatservice.azurewebsites.net/api/chat/updateActiveChatForUserAsync"),
        headers: await global.getApiHeaders(true),
        body: json.encode({"chatFk": chatFk}),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        data = List<Message>.from(json.decode(response.body)["data"].map((x) => Message.fromJson(x)));
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - updateActiveChatForUser(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> removeChat(int chatFk) async {
    try {
      var response = await http.post(
        Uri.parse("https://onnichatservice.azurewebsites.net/api/Chat/RemoveChatAsync"),
        body: json.encode({"chatFk": chatFk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = int.parse(json.decode(response.body)["errorId"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - removeChat(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> markAllMessageAsRead(int chatFk) async {
    try {
      var response = await http.post(
        Uri.parse("https://onnichatservice.azurewebsites.net/api/Chat/MarkAllMessagesAsReadAsync"),
        body: json.encode({"chatFk": chatFk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = int.parse(json.decode(response.body)["errorId"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - markAllMessageAsRead(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> getMessages(int chatId, {int? pageNumber, int? pageSize}) async {
    try {
      print("getMessages body params : " +
          json.encode({
            "chatId": chatId,
            "pageNumber": pageNumber ?? 1,
            "pageSize": pageSize ?? 10,
          }));
      var response = await http.post(
        Uri.parse("https://onnichatservice.azurewebsites.net/api/chat/getMessagesAsync"),
        body: json.encode({
          "chatId": chatId,
          "pageNumber": pageNumber ?? 1,
          "pageSize": pageSize ?? 10,
        }),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        data = List<Message>.from(json.decode(response.body)["data"].map((x) => Message.fromJson(x)));
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getMessages(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> getChatList() async {
    try {
      print("API call getChatList()");
      var response = await http.get(
        Uri.parse("https://onnichatservice.azurewebsites.net/api/chat/getChatsAsync"),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        data = List<Chat>.from(json.decode(response.body)["data"].map((x) => Chat.fromJson(x)));
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getChatList(): $e');
    }
  }

  Future<dynamic> getChatByUsers(
    int user1Fk,
    int user2Fk,
  ) async {
    try {
      var response = await http.post(
        Uri.parse("https://onnichatservice.azurewebsites.net/api/Chat/GetChatByUsersAsync"),
        body: json.encode({"user1Fk": user1Fk, "user2Fk": user2Fk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        // data = List<Chat>.from(json.decode(response.body)["data"].map((x) => Chat.fromJson(x)));
        data = Chat.fromJson(json.decode(response.body)["data"]);
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getChatByUsers(): $e');
    }
  }

  Future<dynamic> addChat(int user2Fk) async {
    try {
      var response = await http.post(
        Uri.parse("https://onnichatservice.azurewebsites.net/api/Chat/AddChatAsync"),
        body: json.encode({"user2Fk": user2Fk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = int.parse(json.decode(response.body)["data"]["chatFk"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - addChat(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> sendMessage(int chatFk, String message, int receipentFk) async {
    try {
      var response = await http.post(
        Uri.parse("https://onnichatservice.azurewebsites.net/api/Chat/SendMessageAsync"),
        body: json.encode({"chatId": chatFk, "Text": message, "RecipientFk": receipentFk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;
      print("Got response from sendMessage with code : " + response.statusCode.toString());
      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        // data = int.parse(json.decode(response.body)["data"]["chatFk"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - sendMessage(): ' + e.toString());
    }
    return null;
  }

  Future<List<Suggestion>?> getPlaceSuggestions(String input, String apiKey) async {
    try {
      var response = await http.get(
        Uri.parse("https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$input&key=$apiKey"),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        // print(result['error_message']);
        if (result['status'] == 'OK') {
          // compose suggestions in a list
          // print("Predictions : " + result['predictions']);
          return result['predictions'].map<Suggestion>((p) => Suggestion(p['place_id'], p['description'])).toList();
        }
        if (result['status'] == 'ZERO_RESULTS') {
          return [];
        }
        throw Exception(result['error_message']);
      } else {
        // throw Exception('Failed to fetch suggestion');
        return [];
      }
    } catch (e) {
      print('Exception - getPlaceSuggestions(): $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> getPlaceDetail(String placeId, String apiKey) async {
    try {
      var response = await http.get(
        Uri.parse("https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$apiKey"),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        // print(result['error_message']);
        // log(result['error_message']);
        if (result['status'] == 'OK') {
          // compose suggestions in a list
          // print("Predictions : " + result['predictions']);
          return {
            "placeName": result['result']['formatted_address'],
            "placeLatitude": result['result']['geometry']['location']['lat'],
            "placeLongitude": result['result']['geometry']['location']['lng']
          };
        }
        throw Exception(result['error_message']);
      } else {
        // throw Exception('Failed to fetch suggestion');
        return {};
      }
    } catch (e) {
      print('Exception - getPlaceDetail(): $e');
      return {};
    }
  }

  Future<Map<String, dynamic>> getPlaceDetailFromlatLng(double lat, double lng, String apiKey) async {
    try {
      var response = await http.get(
        Uri.parse("https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$apiKey"),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['status'] == 'OK' && result['results'].length > 0) {
          return {"placeName": result['results'][0]['formatted_address'], "placeLatitude": lat, "placeLongitude": lng};
        }
        throw Exception(result['error_message']);
      } else {
        return {};
      }
    } catch (e) {
      print('Exception - getPlaceDetail(): $e');
      return {};
    }
  }

  Future<dynamic> getAboutMeInsights(int userFk, int pageNumber, int pageSize) async {
    try {
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/insights/getOnniMeInsightsAsync"),
        body: json.encode({
          "userFk": userFk,
          "pageSize": pageSize,
          "pageNumber": pageNumber,
        }),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        data = AboutMeInsights.fromJson(json.decode(response.body)["data"]);
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getAboutMeInsights(): $e');
    }
  }

  Future<dynamic> updateAccountInfo(CurrentUser user) async {
    try {
      print("Data for updateAccountInfo : " + json.encode(user));
      var response = await http.post(
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/BasicAccount/UpdateBasicAccountInfoAsync"),
        body: json.encode(user),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;
      print("updateBasicAccountInfoAsync body params : " + json.encode(user));
      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = true;
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - updateAccountInfo(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> changePassword(String currentPassword, String newPassword) async {
    try {
      var response = await http.post(
        // Uri.parse("https://onniaccountsservicestage.azurewebsites.net/api/accounts/changePasswordAsync"),
        Uri.parse("https://onniapi.azurewebsites.net/api/Accounts/ChangePasswordAsync"),
        body: json.encode({
          "currentPassword": currentPassword,
          "newPassword": newPassword,
        }),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200) {
        data = null;
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - changePassword(): ' + e.toString());
    }
    return null;
  }

  // Future<dynamic> signup(CurrentUser user) async {
  //   try {
  //     log("API Called => https://onniaccountsservicestage.azurewebsites.net/api/accounts/registerAsync");
  //     log("body params for signup : " + json.encode(user.toJson()));

  //     var response = await http.post(
  //       Uri.parse("https://onniaccountsservicestage.azurewebsites.net/api/accounts/registerAsync"),
  //       body: json.encode(user.toJson()),
  //       headers: await global.getApiHeaders(false),
  //     );
  //     print("Request Body for sigup api : ${json.encode(user.toJson())}");
  //     dynamic data;

  //     if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
  //       // data = CurrentUser.fromJson(json.decode(response.body)["data"]);
  //     } else if (response.statusCode == 401) {
  //       Get.find<LoginController>().logout();
  //     } else {
  //       data = null;
  //     }
  //     return getAPIResult(response, data);
  //   } catch (e) {
  //     print('Exception - logIn(): $e');
  //   }
  //   return null;
  // }
  // here it's actullay createUser method which has been changed by api developer
  Future<dynamic> signup(CurrentUser user) async {
    try {
      // log("API Called => https://onniaccountsservicestage.azurewebsites.net/api/accounts/registerAsync");
      log("API Called => https://onniapi.azurewebsites.net/api/Users/CreateUserAsync");
      log("body params for signup : " + json.encode(user.toJson()));

      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/Users/CreateUserAsync"),
        body: json.encode(user.toJson()),
        headers: await global.getApiHeaders(true),
      );
      print("Request Body for sigup api : ${json.encode(user.toJson())}");
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        // data = CurrentUser.fromJson(json.decode(response.body)["data"]);
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - logIn(): $e');
    }
    return null;
  }

  Future<dynamic> createAccount(String userName, String password) async {
    try {
      log("API Called => https://onniaccountsservicestage.azurewebsites.net/api/accounts/createAccountAsync");

      var response = await http.post(
        // Uri.parse("https://onniaccountsservicestage.azurewebsites.net/api/accounts/createAccountAsync"),
        Uri.parse("https://onniapi.azurewebsites.net/api/Accounts/CreateAccountAsync"),
        body: json.encode({"userName": userName, "password": password}),
        headers: await global.getApiHeaders(false),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        // data = CurrentUser.fromJson(json.decode(response.body)["data"]);
        data = json.decode(response.body)["data"];
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - createAccount(): $e');
    }
    return null;
  }

  Future<dynamic> addNewMatch(CurrentUser user) async {
    try {
      log("API Called => https://onniaccountsservicestage.azurewebsites.net/api/accounts/registerAsync");
      var response = await http.post(
        // Uri.parse("https://onniaccountsservicestage.azurewebsites.net/api/accounts/registerAsync"),
        Uri.parse("https://onniapi.azurewebsites.net/api/RegisterDevice/RegisterAsync"),
        body: json.encode(user.toJson()),
        headers: await global.getApiHeaders(false),
      );
      print("Request Body: ${json.encode(user.toJson())}");
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        // data = CurrentUser.fromJson(json.decode(response.body)["data"]);
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - addNewMatch(): $e');
    }
    return null;
  }

  Future<dynamic> autoCompleteLocation(String search, {String? searchText}) async {
    try {
      var response = await http.post(
        Uri.parse(
            "https://onnimiscellaneousservicestage.azurewebsites.net/api/miscellaneous/getPlaceAutocompleteAsync"),
        body: json.encode({"searchText": searchText}),
      );
      dynamic data;

      if (response.statusCode == 200) {
        //please ch

        data = List<Location>.from(json.decode(response.body)["data"].map((x) => Location.fromJson(x)));
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - autoPopulateLocation(): $e');
    }
    return null;
  }

  // Parallel API call using Future.wait
  Future<List<dynamic>> getMeetUsersParallel(
      MeetFilter gridFilter, MeetFilter cardFilter, int pageSize, int pageNumber) async {
    try {
      final stopwatch = Stopwatch()..start();
      print("🚀 Starting FUTURE.WAIT parallel calls at: ${DateTime.now()}");

      // Execute both API calls in parallel using Future.wait
      final results = await Future.wait([
        getMeetUsers(gridFilter, pageSize, pageNumber),
        getMeetUsers(cardFilter, pageSize, pageNumber),
      ]);

      stopwatch.stop();
      print(
          "✅ FUTURE.WAIT calls completed at: ${DateTime.now()} - Total: ${(stopwatch.elapsedMilliseconds / 1000).toStringAsFixed(2)}s");

      // Process results
      List<dynamic> processedResults = [null, null];

      // Process grid result
      if (results[0] != null && results[0].errorId == 0 && results[0].data != null) {
        processedResults[0] = results[0].data;
      }

      // Process card result
      if (results[1] != null && results[1].errorId == 0 && results[1].data != null) {
        processedResults[1] = results[1].data;
      }

      return processedResults;
    } catch (e) {
      print('Exception - getMeetUsersParallel(): $e');
      return [null, null];
    }
  }

  Future<dynamic> getMeetUsers(MeetFilter meetFilter, int pageSize, int pageNumber) async {
    try {
      // Generate unique ID for this API call to track parallel execution
      final callId = DateTime.now().millisecondsSinceEpoch.toString().substring(8);
      final stopwatch = Stopwatch()..start();
      final insideMeetFilter = meetFilter;

      // Use dynamic radius from MeetFilter, default to 50 if null
      final int radiusToUse = meetFilter.getEffectiveRadius();

      print("🔥 API STARTED [ID:$callId] at ${DateTime.now()}: ${meetFilter.toString()}");
      print("📍 Using radius [ID:$callId]: ${radiusToUse} miles");
      print("📋 Request [ID:$callId]: ${json.encode({
            "filter": meetFilter,
            "pageSize": pageSize,
            "pageNumber": pageNumber,
            "radius": radiusToUse
          })}");

      final headersStopwatch = Stopwatch()..start();
      final headers = await global.getApiHeaders(true);
      headersStopwatch.stop();
      print("⏱️ Headers [ID:$callId] took: ${(headersStopwatch.elapsedMilliseconds / 1000).toStringAsFixed(2)}s");

      // Create separate HTTP client for each request to avoid connection pooling issues
      // final client = http.Client();
      final ioClient = IOClient(
        HttpClient()
          ..idleTimeout = Duration.zero
          ..maxConnectionsPerHost = 5
          ..connectionTimeout = const Duration(seconds: 10),
      );
      print(
          "🌐 Making HTTP POST [ID:$callId] to: https://onnimeetservicestage.azurewebsites.net/api/onniMeet/getOnniMeetAsync");
      final apiStopwatch = Stopwatch()..start();
      var response = await ioClient.post(
        Uri.parse("https://onnimeetservicestage.azurewebsites.net/api/onniMeet/getOnniMeetAsync"),
        body:
            json.encode({"filter": meetFilter, "pageSize": pageSize, "pageNumber": pageNumber, "radius": radiusToUse}),
        headers: headers,
      );
      apiStopwatch.stop();
      print("⚡ HTTP call [ID:$callId] took: ${(apiStopwatch.elapsedMilliseconds / 1000).toStringAsFixed(2)}s");

      final parsingStopwatch = Stopwatch()..start();
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        data = DataModel.fromJson(json.decode(response.body)["data"]);
        print("✅ Response [ID:$callId] parsed successfully");
      } else if (response.statusCode == 401) {
        print("❌ Unauthorized [ID:$callId] - logging out");
        Get.find<LoginController>().logout();
      } else {
        print("❌ Error [ID:$callId] - Status: ${response.statusCode}");
        data = null;
      }
      parsingStopwatch.stop();
      stopwatch.stop();

      print("📊 Parsing [ID:$callId] took: ${(parsingStopwatch.elapsedMilliseconds / 1000).toStringAsFixed(2)}s");
      print(
          "🏁 API COMPLETED [ID:$callId] at ${DateTime.now()}: Total ${(stopwatch.elapsedMilliseconds / 1000).toStringAsFixed(2)}s");
      print(
          "🔍 PROOF [ID:$callId]: This call took ${(stopwatch.elapsedMilliseconds / 1000).toStringAsFixed(2)}s but parallel execution still ~9s total");

      ioClient.close(); // Clean up the client
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getMeetUsers(): $e');
    }
  }

  Future<dynamic> addInterest(String interest) async {
    try {
      var response = await http.post(
        // Uri.parse("https://onnisettingsservice.azurewebsites.net/api/general/addInterestAsync"),
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/Interests/AddInterestAsync"),
        body: json.encode({"interest": interest}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = true;
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - addInterest(): $e');
    }
    return null;
  }

  Future<dynamic> sendPasswordReset(List<String> userNames) async {
    try {
      var response = await http.post(
        // Uri.parse("https://onniaccountsservicestage.azurewebsites.net/api/accounts/resetPasswordsAsync"),
        Uri.parse("https://onniapi.azurewebsites.net/api/Accounts/ResetPasswordsAsync"),
        body: json.encode({"userNames": userNames}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = true;
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - sendPasswordReset(): $e');
    }
    return null;
  }

  Future<dynamic> deleteManageUser(List<int> userFKs) async {
    try {
      print("userFKs : " + userFKs.map((e) => e.toString()).toList().toString());
      var response = await http.post(
        // Uri.parse("https://onniaccountsservicestage.azurewebsites.net/api/accounts/DeleteAccountsAsync"),
        Uri.parse("https://onniapi.azurewebsites.net/api/Accounts/DeleteAccountsAsync"),
        body: json.encode({"userFks": userFKs}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = true;
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - deleteManageUser(): $e');
    }
    return null;
  }

  Future<dynamic> deleteManageUserBulk(List<int> userFKs) async {
    try {
      var response = await http.post(
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/accounts/DeleteAccountsAsync"),
        body: json.encode({"userFKs": userFKs}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = true;
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - deleteManageUserBulk(): $e');
    }
    return null;
  }

  // Future<dynamic> notifyUser(List<int> userFKs, String notification) async {
  //   try {
  //     var response = await http.post(
  //       Uri.parse(
  //           "https://notificationserviceonni.azurewebsites.net/api/notifications/pushNotificationToMultipleUsers"),
  //       body: json.encode({
  //         "pushMessage": notification,
  //         "senderFk": global.user!.userId,
  //         "recipientFks": userFKs
  //       }),
  //       headers: await global.getApiHeaders(true),
  //     );
  //     dynamic data;

  //     if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
  //       data = true;
  //     } else if (response.statusCode == 401) {
  //       Get.find<LoginController>().logout();
  //     } else {
  //       data = null;
  //     }
  //     return getAPIResult(response, data);
  //   } catch (e) {
  //     print('Exception - notifyUser(): $e');
  //   }
  //   return null;
  // }

  Future<dynamic> notifyUser(List<int> userFKs, String notification) async {
    try {
      List<Map<String, dynamic>> body = [];
      for (var i = 0; i < userFKs.length; i++) {
        body.add({"PushNotificationText": notification, "RecipientId": userFKs[i]});
      }
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/Users/SendPushNotificationsToUsersAsync"),
        body: json.encode(body),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = true;
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - notifyUser(): $e');
    }
    return null;
  }

  Future<dynamic> updateAccountPrivacy(String profilePrivacyType) async {
    try {
      var response = await http.post(
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/privacySettings/updatePrivacySettingsAsync"),
        body: json.encode({
          "privacySettings": {"profilePrivacyType": profilePrivacyType}
        }),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = true;
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - updateAccountPrivacy(): $e');
    }
    return null;
  }

  Future<dynamic> deleteInterest(String interest) async {
    try {
      var response = await http.post(
        // Uri.parse("https://onnisettingsservice.azurewebsites.net/api/general/deleteInterestAsync"),
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/Interests/DeleteInterestAsync"),
        body: json.encode({"interest": interest}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200) {
        data = null;
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - deleteInterest(): $e');
    }
    return null;
  }

  Future<dynamic> deletePhoto(String photoId) async {
    try {
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/Photos/DeletePhotoAsync"),
        body: json.encode({"photoId": photoId}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - deletePhoto(): ' + e.toString());
    }
  }

  Future<dynamic> addPhoto(String base64BlobData, String fileExtension, bool isBackgroundPhoto, bool isProfile) async {
    try {
      log("Base64 image" + base64BlobData.toString());
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/Photos/AddPhotoAsync"),
        body: (isProfile != null && isProfile)
            ? json.encode({
                "photo": {"base64BlobData": base64BlobData, "fileExtension": fileExtension, "isProfilePhoto": isProfile}
              })
            : json.encode({
                "photo": {
                  "base64BlobData": base64BlobData,
                  "fileExtension": fileExtension,
                  "isBackgroundPhoto": isBackgroundPhoto
                }
              }),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        data = json.decode(response.body)["data"].toString();
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - addPhoto(): ' + e.toString());
    }
  }

  Future<dynamic> updateAboutMe(String aboutMe) async {
    try {
      var response = await http.post(
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/general/UpdateAboutMeAsync"),
        body: json.encode({"aboutMe": aboutMe}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = true;
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - addInterest(): $e');
    }
    return null;
  }

  Future<dynamic> updateCurrentLocation(double latitude, double longitude) async {
    try {
      print("updateCurrentLocation called with latitude: $latitude and longitude: $longitude");
      // Ensure Firebase is initialized
      if (Firebase.apps.isEmpty) {
        print("Firebase is initalize again");
        if (Platform.isIOS) {
          // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
        }
      }
      var response = await http.post(
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/currentLocation/updateCurrentLocationAsync"),
        // 18.979922183078273, 72.82880176503984
        body: json.encode({"latitude": latitude, "longitude": longitude}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = true;
      } else if (response.statusCode == 401) {
        // Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - updateCurrentLocation(): $e');
    }
    return null;
  }

  Future<dynamic> getFollowees(int followerFk, int pageNumber, int pageSize, {String? searchText}) async {
    try {
      print("getFollowees json " +
          json.encode({"followerFk": followerFk, "pageNumber": pageNumber, "pageSize": pageSize}));
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/followees/getFolloweesAsync"),
        body: json.encode({
          "followerFk": followerFk,
          "pageNumber": pageNumber,
          "pageSize": pageSize,
          "searchText": searchText != "" ? searchText : null,
        }),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 &&
          json.decode(response.body)["data"] != null &&
          json.decode(response.body)["data"] != []) {
        data = List<OtherUser>.from(json.decode(response.body)["data"].map((x) => OtherUser.fromJson(x)));
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getFollowees(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> registerDevice(String handle, List<String> tags) async {
    try {
      print("registerDevice called");
      print("registerDevice json " +
          json.encode({
            "userId": global.user!.userId,
            "accountId": global.user!.accountId,
            "userName": global.user!.email,
            "platform": "gcm",
            "handle": handle,
            "tags": tags
          }));
      var response = await http.post(
        // Uri.parse("https://onniaccountsservicestage.azurewebsites.net/api/RegisterDevice/RegisterAsync"),
        Uri.parse("https://onniapi.azurewebsites.net/api/RegisterDevice/RegisterAsync"),
        body: json.encode({
          "userId": global.user!.userId,
          "accountId": global.user!.accountId,
          "userName": global.user!.email,
          "platform": Platform.isIOS ? "IOS" : "ANDROID",
          "handle": handle,
          "tags": tags,
        }),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 &&
          json.decode(response.body)["data"] != null &&
          json.decode(response.body)["data"] != []) {
        data = List<OtherUser>.from(json.decode(response.body)["data"].map((x) => OtherUser.fromJson(x)));
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - registerDevice(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> getFavorites(int userFk, int pageNumber, int pageSize, {String? searchText}) async {
    try {
      var response = await http.post(
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/Favourites/GetFavouritesAsync"),
        body: json.encode({"userFk": userFk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 &&
          json.decode(response.body)["data"] != null &&
          json.decode(response.body)["data"] != []) {
        data = List<OtherUser>.from(json.decode(response.body)["data"].map((x) => OtherUser.fromJson(x)));
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getFavorites(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> upgradeSubscription() async {
    try {
      print("upgradeSubscription called ");
      var response = await http.get(
        // Uri.parse("https://onniaccountsservicestage.azurewebsites.net/api/accounts/UpgradeAccountAsync"),
        Uri.parse("https://onniapi.azurewebsites.net/api/Accounts/UpgradeAccountAsync"),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = true;
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - upgradeSubscription(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> downgradeSubsciption() async {
    try {
      if (global.sp!.getString('currentUser') != null) {
        print("downgradeSubsciption called ");
        var response = await http.get(
          // Uri.parse("https://onniaccountsservicestage.azurewebsites.net/api/accounts/DowngradeAccountAsync"),
          Uri.parse("https://onniapi.azurewebsites.net/api/Accounts/DowngradeAccountAsync"),
          headers: await global.getApiHeaders(true),
        );
        dynamic data;

        if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
          data = true;

          // Call login API after successful downgrade
        } else if (response.statusCode == 401) {
          Get.find<LoginController>().logout();
        } else {
          data = null;
        }
        return getAPIResult(response, data);
      }
    } catch (e) {
      print('Exception - downgradeSubsciption(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> getNotifications(int pageNumber, int pageSize) async {
    try {
      print("getNotifications json " + json.encode({"pageNumber": pageNumber, "pageSize": pageSize}));
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/Notifications/GetNotificationsAsync"),
        body: json.encode({
          "pageNumber": pageNumber,
          "pageSize": pageSize,
        }),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 &&
          json.decode(response.body)["data"] != null &&
          json.decode(response.body)["data"] != []) {
        data =
            List<NotificationModel>.from(json.decode(response.body)["data"].map((x) => NotificationModel.fromJson(x)));
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getNotifications(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> getManageUsers(MeetFilter filter, int pageNumber, int pageSize, {String? searchText}) async {
    try {
      print("getManageUsers json " +
          json.encode({
            "pageNumber": pageNumber,
            "pageSize": pageSize,
            "filter": filter,
          }));
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/Users/GetUsersAsync"),
        // Uri.parse("https://onniusersservicestage.azurewebsites.net/api/users/getUsersAsync"),
        body: json.encode({
          // "followerFk": followerFk,
          "filter": {"searchText": filter.searchText},
          "pageNumber": pageNumber,
          "pageSize": pageSize,
          // "searchText": searchText != "" ? searchText : null,
        }),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 &&
          json.decode(response.body)["data"] != null &&
          json.decode(response.body)["data"] != []) {
        data = List<OtherUser>.from(json.decode(response.body)["data"].map((x) => OtherUser.fromJson(x)));
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getManageUsers(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> getBlockedUsers(int followerFk, int pageNumber, int pageSize, {String? searchText}) async {
    try {
      print("getBlockedUsers json " +
          json.encode({
            // "followerFk": followerFk,
            "pageNumber": pageNumber,
            "pageSize": pageSize,
            "searchText": searchText != "" ? searchText : null
          }));
      var response = await http.post(
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/BlockedContacts/GetBlockedContactsAsync"),
        body: json.encode({
          // "followerFk": followerFk,
          "pageNumber": pageNumber,
          "pageSize": pageSize,
          "searchText": searchText != "" ? searchText : null,
        }),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 &&
          json.decode(response.body)["data"] != null &&
          json.decode(response.body)["data"] != []) {
        data = List<OtherUser>.from(json.decode(response.body)["data"].map((x) => OtherUser.fromJson(x)));
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getBlockedUsers(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> getFollowers(int followeeFk, int pageNumber, int pageSize, {String? searchText}) async {
    try {
      print("getFollowers json " +
          json.encode({"followeeFk": followeeFk, "pageNumber": pageNumber, "pageSize": pageSize}));
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/followers/getFollowersAsync"),
        body: json.encode({
          "followeeFk": followeeFk,
          "pageNumber": pageNumber,
          "pageSize": pageSize,
          "searchText": searchText != "" ? searchText : null,
        }),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 &&
          json.decode(response.body)["data"] != null &&
          json.decode(response.body)["data"] != []) {
        data = List<OtherUser>.from(json.decode(response.body)["data"].map((x) => OtherUser.fromJson(x)));
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getFollowers(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> addFollower(int followeeFk) async {
    try {
      print("followeeFK:" + followeeFk.toString());
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/followers/addFollowerAsync"),
        body: json.encode({"followeeFk": followeeFk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = int.parse(json.decode(response.body)["errorId"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - addFollower(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> deleteAccount() async {
    try {
      var response = await http.get(
        Uri.parse("https://onniapi.azurewebsites.net/api/Accounts/DeleteAccountAsync"),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = int.parse(json.decode(response.body)["errorId"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - deleteAccount(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> deleteNotification(int notificationId) async {
    try {
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/Notifications/DeleteNotificationAsync"),
        headers: await global.getApiHeaders(true),
        body: json.encode({
          "notificationId": notificationId,
        }),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = int.parse(json.decode(response.body)["errorId"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - deleteAccount(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> markNotificationAsRead(List<int> notificationIds) async {
    try {
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/Notifications/MarkNotificationAsReadAsync"),
        headers: await global.getApiHeaders(true),
        body: json.encode({
          "notificationIds": notificationIds,
        }),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = int.parse(json.decode(response.body)["errorId"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - markNotificationAsRead(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> getReportTypes() async {
    try {
      var response = await http.get(
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/ReportProfile/GetReportItemTypesAsync"),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = List<ReprortType>.from(json.decode(response.body)["data"].map((x) => ReprortType.fromJson(x)));
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getReportTypes(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> getAssetData() async {
    try {
      var response =
          await http.get(Uri.parse("https://onniapi.azurewebsites.net/api/Miscellaneous/GetDefaultAssetsAsync"));
      dynamic data;

      if (response.statusCode == 200) {
        data = AssetData.fromJson(json.decode(response.body)["data"]);
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getAssetData(): ' + e.toString());
    }
  }

  Future<dynamic> markAsFavourite(int favouriteFk) async {
    try {
      var response = await http.post(
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/favourites/addFavouriteAsync"),
        body: json.encode({"favouriteFk": favouriteFk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = int.parse(json.decode(response.body)["errorId"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - markAsFavourite(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> blockUser(int blockedContactFk) async {
    try {
      var response = await http.post(
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/BlockedContacts/AddBlockedContactAsync"),
        body: json.encode({"blockedContactFk": blockedContactFk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = int.parse(json.decode(response.body)["errorId"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - blockUser(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> unBlockUser(int blockedContactFk) async {
    try {
      var response = await http.post(
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/blockedContacts/RemoveBlockedContactAsync"),
        body: json.encode({"blockedContactFk": blockedContactFk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = int.parse(json.decode(response.body)["errorId"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - unBlockUser(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> removeAsFavourite(int favouriteFk) async {
    try {
      var response = await http.post(
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/favourites/removeFavouriteAsync"),
        body: json.encode({"favouriteFk": favouriteFk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = int.parse(json.decode(response.body)["errorId"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - removeAsFavourite(): ' + e.toString());
    }
    return null;
  }

  Future<dynamic> unfollowUser(int followeeFk) async {
    try {
      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/followers/unFollowAsync"),
        body: json.encode({"followeeFk": followeeFk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;

      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = int.parse(json.decode(response.body)["errorId"].toString());
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - unfollowUser(): ' + e.toString());
    }
    return null;
  }

  // Pending Invitations API Methods
  Future<dynamic> getPendingInvitations(int pageNumber, int pageSize, int requestorId) async {
    try {
      print("Body params for getPendingInvitations: " +
          json.encode({"pageNumber": pageNumber, "pageSize": pageSize, "requestorId": requestorId}));

      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/Requests/GetPendingRequestsToJoinAsync"),
        body: json.encode({"pageNumber": pageNumber, "pageSize": pageSize, "requestorId": requestorId}),
        headers: await global.getApiHeaders(true),
      );

      dynamic data;
      if (response.statusCode == 200 && json.decode(response.body)["data"] != null) {
        data = List<OtherUser>.from(json.decode(response.body)["data"].map((x) => OtherUser.fromJson(x)));
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - getPendingInvitations(): $e');
    }
    return null;
  }

  Future<dynamic> resendInvitation(
      int requestorId, String requesteeName, String requesteeEmail, int requestSentCount) async {
    try {
      PendingInvitation invitation = PendingInvitation(
          requestId: 0,
          requestorId: requestorId,
          requesteeName: requesteeName,
          requesteeEmail: requesteeEmail,
          requestSentCount: requestSentCount + 1,
          sendEmailToRequestee: true);
      return await addPendingInvitation([invitation]);
    } catch (e) {
      print('Exception - resendInvitation(): $e');
    }
    return null;
  }

  Future<dynamic> deleteInvitation(List<int> requestIds) async {
    try {
      print("Body params for deleteInvitation: " +
          json.encode({
            "RequestIds": requestIds,
          }));

      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/Requests/DeleteRequestToJoinAsync"),
        body: json.encode({
          "RequestIds": requestIds,
        }),
        headers: await global.getApiHeaders(true),
      );

      dynamic data;
      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = json.decode(response.body)["data"];
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - deleteInvitation(): $e');
    }
    return null;
  }

  Future<dynamic> addPendingInvitation(List<PendingInvitation> invitees) async {
    try {
      List<Map<String, dynamic>> body = invitees.map((invitation) => invitation.toJson()).toList();
      print("Body params for addPendingInvitation: " + json.encode(body));

      var response = await http.post(
        Uri.parse("https://onniapi.azurewebsites.net/api/Requests/AddRequestsToJoinAsync"),
        body: json.encode(body),
        headers: await global.getApiHeaders(true),
      );

      dynamic data;
      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = json.decode(response.body)["data"];
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - addPendingInvitation(): $e');
    }
    return null;
  }

  Future<dynamic> likeProfile(int userFk) async {
    try {
      print("API Called => https://onnisettingsservice.azurewebsites.net/api/Profile/AddLikedProfileAsync");
      var response = await http.post(
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/Profile/AddLikedProfileAsync"),
        body: json.encode({"userId": global.user!.userId!, "profileLikedUserId": userFk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;
      print("API Response: ${response.body}");
      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = json.decode(response.body)["data"];
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - likeProfile(): $e');
    }
    return null;
  }

  Future<dynamic> dislikeProfile(int userFk) async {
    try {
      print("API Called => https://onnisettingsservice.azurewebsites.net/api/Profile/AddDislikedProfileAsync");
      var response = await http.post(
        Uri.parse("https://onnisettingsservice.azurewebsites.net/api/Profile/AddDislikedProfileAsync"),
        body: json.encode({"userId": global.user!.userId!, "dislikedProfileUserId": userFk}),
        headers: await global.getApiHeaders(true),
      );
      dynamic data;
      if (response.statusCode == 200 && json.decode(response.body)["errorId"] == 0) {
        data = json.decode(response.body)["data"];
      } else if (response.statusCode == 401) {
        Get.find<LoginController>().logout();
      } else {
        data = null;
      }
      return getAPIResult(response, data);
    } catch (e) {
      print('Exception - dislikeProfile(): $e');
    }
    return null;
  }

  /// Helper function to store user password in SharedPreferences
  Future<void> storeUserPassword(String password) async {
    try {
      if (global.sp != null) {
        await global.sp!.setString('userPassword', password);
        print("User password stored successfully");
      }
    } catch (e) {
      print('Exception - storeUserPassword(): $e');
    }
  }
}
