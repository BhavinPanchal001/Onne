//flutter
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/models/current_user_model.dart';
import 'package:onneai_app/models/notification_model.dart';
import 'package:onneai_app/screens/home_screen.dart';
import 'package:onneai_app/screens/login_screen.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:shared_preferences/shared_preferences.dart';

class NotificationController extends GetxController {
  @override
  void onInit() async {
    super.onInit();
  }

  APIHelper apiHelper = APIHelper();
  int pageNumber = 1;
  int pageSize = 20;
  List<NotificationModel> notifications = [];
  bool? isMoreDataAvailable = false;
  bool? isAllDataLoaded = false;

  bool? isNotificationLoaded = false;
  bool? isDataActuallyLoadingForFirstTime = false;
  clearDataForLazyLoading() {
    isAllDataLoaded = false;
    isDataActuallyLoadingForFirstTime = false;
    isMoreDataAvailable = false;
    pageNumber = 1;
    notifications.clear();
    update();
  }

  int? notificationCount;
  String? previousPage;

  Future<void> getUnReadNotificationCount() async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.getUnreadNotificationCount().then((result) async {
            if (result.errorId == 0) {
              notificationCount = result.data;
              // notificationCount = 5;
              update();
            } else {
              notificationCount = 0;
              update();
              // global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - notification_controller.dart - getUnReadNotificationCount():$e");
    }
  }

  Future<void> deleteNotification(int notificationId) async {
    try {
      // Check if it's a local notification
      NotificationModel? target;
      try {
        target = notifications.firstWhere((element) => element.notificationId == notificationId);
      } catch (e) {
        target = null;
      }

      // if (target != null && target.notificationType == "local_location") {
      //   final prefs = await SharedPreferences.getInstance();
      //   List<String> localNotifs = prefs.getStringList('local_notifications') ?? [];

      //   localNotifs.removeWhere((s) {
      //     try {
      //       var jsonMap = json.decode(s);
      //       return jsonMap['NotificationId'] == notificationId;
      //     } catch (e) {
      //       return false;
      //     }
      //   });
      //   await prefs.setStringList('local_notifications', localNotifs);

      //   notifications.removeWhere((element) => element.notificationId == notificationId);
      //   update();
      //   global.showSnackBar(const Text("Success! Notificaton has been deleted."), true);
      //   return;
      // }

      global.showOnlyLoaderDialog(Get.context);
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.deleteNotification(notificationId).then((result) async {
            global.hideLoader();
            // if (result.errorId == 0) {
            if (result.errorId == 0) {
              global.showSnackBar(const Text("Success! Notificaton has been deleted."), true);
              notifications.removeWhere(
                (element) => element.notificationId == notificationId,
              );
              update();
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        } else {
          global.hideLoader();
        }
      });
    } catch (e) {
      print("Exception - notification_controller.dart - deleteNotification():$e");
    }
  }

  Future<void> addLocalNotification(String title, String description) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> localNotifs = prefs.getStringList('local_notifications') ?? [];

      String dateStr = DateTime.now().toUtc().toIso8601String();
      if (dateStr.endsWith('Z')) {
        dateStr = dateStr.substring(0, dateStr.length - 1);
      }

      Map<String, dynamic> notifMap = {
        'Detail': title,
        'description': description,
        'CreatedDate': dateStr,
        'NotificationId': DateTime.now().millisecondsSinceEpoch,
        'IsRead': false,
        'NotificationTypeId': "local_location",
        'SenderName': "System",
      };

      localNotifs.add(json.encode(notifMap));
      await prefs.setStringList('local_notifications', localNotifs);
    } catch (e) {
      print("Error adding local notification: $e");
    }
  }

  Future<void> getNotifications(bool isForLazyloading, int userFK, {bool? isRequiredAllData}) async {
    try {
      if (isForLazyloading == false) {
        isNotificationLoaded = false;
        update();
      }
      await global.checkBody().then((result) async {
        if (result) {
          // pageNumberForFollowees = 1;
          // if (followees.isNotEmpty) {
          //   pageNumberForFollowees = followees.length + 1;
          // }
          await apiHelper.getNotifications(pageNumber, pageSize).then((result) async {
            if (result.errorId == 0) {
              if (result.data != null) {
                // OnneMeet = result.data;
                notifications.addAll(result.data);
              } else {
                notifications.addAll([]);
                isMoreDataAvailable = false;
                isAllDataLoaded = true;
                update();
              }

              // // Load local notifications if on first page
              // if (pageNumber == 1) {
              //   final prefs = await SharedPreferences.getInstance();
              //   List<String> localNotifs = prefs.getStringList('local_notifications') ?? [];
              //   List<NotificationModel> localModels = [];
              //   for (String s in localNotifs) {
              //     try {
              //       localModels.add(NotificationModel.fromJson(json.decode(s)));
              //     } catch (e) {
              //       print("Error parsing local notification: $e");
              //     }
              //   }
              //   // Sort local models by date desc
              //   localModels.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));

              //   // Merge or insert?
              //   // Let's insert them at the top for now, or merge and sort everything?
              //   // API notifications might be sorted by server.
              //   // Let's just add them to the top.
              //   notifications.insertAll(0, localModels);

              //   // Optional: Re-sort entire list if needed, but usually API returns sorted.
              //   notifications.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
              // }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
            if (isForLazyloading == false) {
              isNotificationLoaded = true;
              update();
            }
            // for (var i = 0; i < notifications.length; i++) {
            //   await apiHelper
            //       .markNotificationAsRead(notifications[i].notificationId!);
            // }
            await apiHelper.markNotificationAsRead(notifications.map((e) => e.notificationId!).toList());
            getUnReadNotificationCount();
          });
        }
      });
    } catch (e) {
      print("Exception - notification_controller.dart - getNotifications():$e");
    }
  }

  Future<void> markAllAsRead() async {
    try {
      global.showOnlyLoaderDialog(Get.context);
      var result = await apiHelper.getNotifications(1, 10000);
      if (result.errorId == 0) {
        if (result.data != null) {
          List<NotificationModel> allNotifications = result.data;
          List<int> allIds = allNotifications.map((e) => e.notificationId!).toList();
          if (allIds.isNotEmpty) {
            await apiHelper.markNotificationAsRead(allIds).then((result) {
              global.hideLoader();
              if (result.errorId == 0) {
                for (var element in notifications) {
                  element.isRead = true;
                }
                update();
                getUnReadNotificationCount();
                global.showSnackBar(const Text("All notifications marked as read"), true);
              } else {
                global.hideLoader();
                global.showSnackBar(Text("${result.errorMessage}"), false);
              }
            });
          } else {
            global.hideLoader();
          }
        } else {
          global.hideLoader();
        }
      } else {
        global.hideLoader();
        global.showSnackBar(Text("${result.errorMessage}"), false);
      }
    } catch (e) {
      print("Exception - notification_controller.dart - markAllAsRead():$e");
      global.hideLoader();
    }
  }
}
