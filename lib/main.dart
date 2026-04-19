import 'dart:convert';
import 'dart:io';

import 'package:app_links/app_links.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/home_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/notification_controller.dart';
import 'package:onneai_app/firebase_options.dart';
import 'package:onneai_app/screens/add_more_data_signup_screen.dart';
import 'package:onneai_app/screens/birth_time_selecion_screen.dart';
import 'package:onneai_app/screens/chat_detail_screen.dart';
import 'package:onneai_app/screens/followers_following_screen.dart';
import 'package:onneai_app/screens/forgot_change_password_screen.dart';
import 'package:onneai_app/screens/home_screen.dart';
import 'package:onneai_app/screens/login_screen.dart';

import 'package:onneai_app/screens/main_bottom_screen.dart';

import 'package:onneai_app/screens/notification_screen.dart';
import 'package:onneai_app/utils/background_service.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/screens/sign_up_screen.dart';
import 'package:onneai_app/screens/splash_screen.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/utils/firebase_options_old.dart';
import 'package:onneai_app/utils/network_binding.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showcaseview/showcaseview.dart';

// Top-level function to handle background messages
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Handling a background message: ${message.messageId}");

  // Check if this is an add match notification
  if (message.data.isNotEmpty && message.data['notificationType'] == "4") {
    try {
      print("Background add match notification received: ${message.data}");
      // Store the notification data to be processed when app opens
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('pending_add_match_notification', json.encode(message.data));
      print("Stored pending add match notification for when app opens");
    } catch (e) {
      print("Error handling background add match notification: $e");
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // await BackgroundHelper.initializeService();
  if (Firebase.apps.isEmpty) {
    if (Platform.isAndroid) {
      await Firebase.initializeApp();
    } else {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    }
    // await Firebase.initializeApp();
  }

  // Register background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  AndroidNotificationChannel channel = const AndroidNotificationChannel(
    'high_importance_channel_for_onne',
    'High Importance Notifications For Onne App',
    importance: Importance.defaultImportance,
  );
  late AppLinks _appLinks;

  // Future<void> onSelectNotification(payload) async {
  //   global.sp = await SharedPreferences.getInstance();
  //   if (global.sp!.getString("currentUser") != null) {
  //     try {
  //       Map<String, dynamic> convetedPayLoad = json.decode(payload);
  //       Get.find<NotificationController>().previousPage = Get.currentRoute.split("/")[1];
  //       Get.to(() => const NotificationScreen());
  //       // Navigator.push(
  //       //   context,
  //       //   MaterialPageRoute(builder: (context) => NotificationScreen()),
  //       // );
  //       if (convetedPayLoad['notificationType'] != null) {}
  //     } catch (e) {
  //          Map<String, dynamic> convetedPayLoad = json.decode(payload.payload);

  //       Get.find<NotificationController>().previousPage = Get.currentRoute.split("/")[1];
  //       Get.to(() => const NotificationScreen());
  //       // Navigator.push(
  //       //   context,
  //       //   MaterialPageRoute(builder: (context) => NotificationScreen()),
  //       // );
  //     }
  //   }
  // }
  Future<void> onSelectNotification(payload) async {
    print("On Tapp called");
    global.sp = await SharedPreferences.getInstance();
    if (global.sp!.getString("currentUser") != null) {
      try {
        Map<String, dynamic> convetedPayLoad = json.decode(payload);
        print("convetedPayLoad : " + convetedPayLoad.toString());
        // convetedPayLoad['notificationType'] = "3";
        // convetedPayLoad['senderId'] = "3927";
        if (convetedPayLoad != {} && convetedPayLoad['notificationType'] != null) {
          if (convetedPayLoad['notificationType'] == "1") // suppose this for chat redictions
          {
            try {
              if (context != null) {
                global.showOnlyLoaderDialog(context);
              }
              await Get.find<ChatController>()
                  .getChatByUsers(global.user!.userId!, int.parse(convetedPayLoad['senderId']));
              if (Get.find<ChatController>().singleChatUser.chatId != null) {
                Get.to(() => ChatDetailScreen(
                      userFk: Get.find<ChatController>().singleChatUser.user2Fk != global.user!.userId
                          ? Get.find<ChatController>().singleChatUser.user2Fk
                          : Get.find<ChatController>().singleChatUser.user1Fk,
                      userName: Get.find<ChatController>().singleChatUser.firstName,
                      userProfile: Get.find<ChatController>().singleChatUser.profilePhotoUrl,
                      chatFk: Get.find<ChatController>().singleChatUser.chatId,
                      compatibilityPercentage: Get.find<ChatController>().singleChatUser.compatibilityPercentage,
                    ));
              } else {
                if (context != null) {
                  global.showOnlyLoaderDialog(context);
                }
                await Get.find<ChatController>().addChat(int.parse(convetedPayLoad['senderId']));
                if (Get.find<ChatController>().singleChatUser.chatId != null) {
                  Get.to(() => ChatDetailScreen(
                        userFk: Get.find<ChatController>().singleChatUser.user2Fk != global.user!.userId
                            ? Get.find<ChatController>().singleChatUser.user2Fk
                            : Get.find<ChatController>().singleChatUser.user1Fk,
                        userName: Get.find<ChatController>().singleChatUser.firstName,
                        userProfile: Get.find<ChatController>().singleChatUser.profilePhotoUrl,
                        chatFk: Get.find<ChatController>().singleChatUser.chatId,
                        compatibilityPercentage: Get.find<ChatController>().singleChatUser.compatibilityPercentage,
                      ));
                }
              }
            } finally {
              global.hideLoader();
            }
          } else if (convetedPayLoad['notificationType'] == "2") // While user start following to someone
          {
            Get.to(() => FollowersFollowingScreen(
                      name: global.user!.name,
                      userFK: global.user!.userId!,
                      selectedTab: 1,
                    ))!
                .then(
              (value) async {
                // global.showOnlyLoaderDialog(context);
                // await profileController.getGeneralProfileDetail(widget.userFK);
                // init(); //  this is for update about me,looking for
                // profileController.clearDataForLazyLoadingForFollwees();
                // profileController.clearDataForLazyLoadingForFollowers();
                // await profileController.getFollowers(false, widget.userFK,
                //     isRequiredAllData: true);
                // await profileController.getFollowees(false, widget.userFK,
                //     isRequiredAllData: true);
                // global.hideLoader();
              },
            );
          } else if (convetedPayLoad['notificationType'] == "3") // for schedule notification
          {
// here go to the home page
            int index = global.getPageIndex(HomeScreen);
            if (index != -1) {
              Get.find<BottomNavController>().currentIndex = index;
            }
            Get.find<HomeController>().isHomeInitLoaded = false;
            Get.find<HomeController>().update();
            // bottomNavController.currentIndex = bottomNavController.getPages().where((element) {
            //   return element.
            // });
            // HomeScreen.onTabSwitched();
            Get.find<BottomNavController>().isBottomBgBlack = false;
            Get.find<BottomNavController>().update();
            if (Get.currentRoute.split("/")[1] != "MainBottomScreen") {
              Get.offAll(() => const MainBottomScreen());
            }
          } else if (convetedPayLoad['notificationType'] == "4") // for add match notification
          {
            try {
              if (convetedPayLoad['matchUserId'] != null && convetedPayLoad['matchUserName'] != null) {
                int matchUserId = int.parse(convetedPayLoad['matchUserId']);
                String matchUserName = convetedPayLoad['matchUserName'];

                // Call add match API
                await Get.find<MatchController>().addMatch(matchUserId, matchUserName, isFreshOne: true);

                // Navigate to matches screen to show the updated list
                int index = global.getPageIndex(HomeScreen);
                if (index != -1) {
                  Get.find<BottomNavController>().currentIndex = index;
                }
                Get.find<BottomNavController>().isBottomBgBlack = false;
                Get.find<BottomNavController>().update();
                if (Get.currentRoute.split("/")[1] != "MainBottomScreen") {
                  Get.offAll(() => const MainBottomScreen());
                }
              }
            } catch (e) {
              print("Error handling add match notification: $e");
              global.hideLoader();
            }
          }
        } else {
          Get.find<NotificationController>().previousPage = Get.currentRoute.split("/")[1];
          Get.to(() => const NotificationScreen());
        }
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(builder: (context) => NotificationScreen()),
        // );
      } catch (e) {
        try {
          Map<String, dynamic> convetedPayLoad = json.decode(payload.payload);
          print("convetedPayLoad : " + convetedPayLoad.toString());
          // convetedPayLoad['notificationType'] = "1";
          // convetedPayLoad['senderId'] = "3927";
          if (convetedPayLoad != {} && convetedPayLoad['notificationType'] != null) {
            if (convetedPayLoad['notificationType'] == "1") // suppose this for chat redictions
            {
              try {
                if (context != null) {
                  global.showOnlyLoaderDialog(context);
                }
                await Get.find<ChatController>()
                    .getChatByUsers(global.user!.userId!, int.parse(convetedPayLoad['senderId']));
                if (Get.find<ChatController>().singleChatUser.chatId != null) {
                  Get.to(() => ChatDetailScreen(
                        userFk: Get.find<ChatController>().singleChatUser.user2Fk != global.user!.userId
                            ? Get.find<ChatController>().singleChatUser.user2Fk
                            : Get.find<ChatController>().singleChatUser.user1Fk,
                        userName: Get.find<ChatController>().singleChatUser.firstName,
                        userProfile: Get.find<ChatController>().singleChatUser.profilePhotoUrl,
                        chatFk: Get.find<ChatController>().singleChatUser.chatId,
                        compatibilityPercentage: Get.find<ChatController>().singleChatUser.compatibilityPercentage,
                      ));
                } else {
                  if (context != null) {
                    global.showOnlyLoaderDialog(context);
                  }
                  await Get.find<ChatController>().addChat(int.parse(convetedPayLoad['senderId']));
                  if (Get.find<ChatController>().singleChatUser.chatId != null) {
                    Get.to(() => ChatDetailScreen(
                          userFk: Get.find<ChatController>().singleChatUser.user2Fk != global.user!.userId
                              ? Get.find<ChatController>().singleChatUser.user2Fk
                              : Get.find<ChatController>().singleChatUser.user1Fk,
                          userName: Get.find<ChatController>().singleChatUser.firstName,
                          userProfile: Get.find<ChatController>().singleChatUser.profilePhotoUrl,
                          chatFk: Get.find<ChatController>().singleChatUser.chatId,
                          compatibilityPercentage: Get.find<ChatController>().singleChatUser.compatibilityPercentage,
                        ));
                  }
                }
              } finally {
                global.hideLoader();
              }
            } else if (convetedPayLoad['notificationType'] == "2") // While user start following to someone
            {
              Get.to(() => FollowersFollowingScreen(
                        name: global.user!.name,
                        userFK: global.user!.userId!,
                        selectedTab: 1,
                      ))!
                  .then(
                (value) async {
                  // global.showOnlyLoaderDialog(context);
                  // await profileController.getGeneralProfileDetail(widget.userFK);
                  // init(); //  this is for update about me,looking for
                  // profileController.clearDataForLazyLoadingForFollwees();
                  // profileController.clearDataForLazyLoadingForFollowers();
                  // await profileController.getFollowers(false, widget.userFK,
                  //     isRequiredAllData: true);
                  // await profileController.getFollowees(false, widget.userFK,
                  //     isRequiredAllData: true);
                  // global.hideLoader();
                },
              );
            } else if (convetedPayLoad['notificationType'] == "3") // for schedule notification
            {
// here go to the home page
              int index = global.getPageIndex(HomeScreen);
              if (index != -1) {
                Get.find<BottomNavController>().currentIndex = index;
              }
              Get.find<HomeController>().isHomeInitLoaded = false;
              Get.find<HomeController>().update();
              // bottomNavController.currentIndex = bottomNavController.getPages().where((element) {
              //   return element.
              // });
              // HomeScreen.onTabSwitched();
              Get.find<BottomNavController>().isBottomBgBlack = false;
              Get.find<BottomNavController>().update();
              if (Get.currentRoute.split("/")[1] != "MainBottomScreen") {
                Get.offAll(() => const MainBottomScreen());
              }
            } else if (convetedPayLoad['notificationType'] == "4") // for add match notification
            {
              try {
                if (convetedPayLoad['matchUserId'] != null && convetedPayLoad['matchUserName'] != null) {
                  int matchUserId = int.parse(convetedPayLoad['matchUserId']);
                  String matchUserName = convetedPayLoad['matchUserName'];

                  // Call add match API
                  await Get.find<MatchController>().addMatch(matchUserId, matchUserName, isFreshOne: true);

                  // Navigate to matches screen to show the updated list
                  int index = global.getPageIndex(HomeScreen);
                  if (index != -1) {
                    Get.find<BottomNavController>().currentIndex = index;
                  }
                  Get.find<BottomNavController>().isBottomBgBlack = false;
                  Get.find<BottomNavController>().update();
                  if (Get.currentRoute.split("/")[1] != "MainBottomScreen") {
                    Get.offAll(() => const MainBottomScreen());
                  }
                }
              } catch (e) {
                print("Error handling add match notification: $e");
                global.hideLoader();
              }
            }
          } else {
            Get.find<NotificationController>().previousPage = Get.currentRoute.split("/")[1];
            Get.to(() => const NotificationScreen());
          }
        } catch (innerException) {
          print("Error in notification handling: $innerException");
          // Ensure loader is hidden even if there's an error
          global.hideLoader();
        }
      }
    }
  }

  void initializeNotification() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('✅ User granted permission');
    } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
      print('ℹ️ User granted provisional permission');
    } else {
      print('❌ User declined or has not accepted permission');
    }
    // initialize android and ios settings.
    var initializationSettingsAndroid = const AndroidInitializationSettings('@drawable/ic_onne');

    final DarwinInitializationSettings initializationSettingsDarwin = DarwinInitializationSettings(
      defaultPresentBadge: true,
      requestSoundPermission: true,
      requestBadgePermission: true,
      defaultPresentSound: true,
      onDidReceiveLocalNotification: (id, title, body, payload) async {
        print("object notification call");
        return;
      },
    );
    var initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid, iOS: initializationSettingsDarwin);
    _flutterLocalNotificationsPlugin.initialize(initializationSettings,
        onDidReceiveNotificationResponse: onSelectNotification);
    // listen for the coming notifications.
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      try {
        print("Received notification onMessage.listen with message data : " + message.toString());
        global.sp = await SharedPreferences.getInstance();

        // Check if this is an add match notification and handle it immediately
        if (message.data.isNotEmpty && message.data['notificationType'] == "4") {
          try {
            if (message.data['matchUserId'] != null && message.data['matchUserName'] != null) {
              int matchUserId = int.parse(message.data['matchUserId']);
              String matchUserName = message.data['matchUserName'];

              print("Auto-adding match: $matchUserName (ID: $matchUserId)");

              // Call add match API automatically when notification is received
              await Get.find<MatchController>().addMatch(matchUserId, matchUserName, isFreshOne: true);

              print("Successfully auto-added match: $matchUserName");
            }
          } catch (e) {
            print("Error auto-adding match from notification: $e");
          }
        }

        // if (global.sp!.getString("currentUser") != null) {
        {
          final AndroidNotificationDetails androidPlatformChannelSpecifics2 = AndroidNotificationDetails(
              channel.id, channel.name,
              icon: '@drawable/ic_onne', styleInformation: BigTextStyleInformation(message.notification!.body!));
          const DarwinNotificationDetails iOSDetails = DarwinNotificationDetails();
          final NotificationDetails platformChannelSpecifics2 = NotificationDetails(
              // android: message.notification!.android!.imageUrl != null ? androidPlatformChannelSpecifics : androidPlatformChannelSpecifics2,
              android: androidPlatformChannelSpecifics2,
              iOS: iOSDetails);
          if (Get.currentRoute.split("/")[1] != "ChatDetailScreen") {
            await _flutterLocalNotificationsPlugin.show(
              0,
              message.notification!.title,
              message.notification!.body,
              platformChannelSpecifics2,
              payload: message.data.isNotEmpty ? json.encode(message.data) : null,
            );
          }
        }
        // }
      } catch (e) {
        print("Error in FirebaseMessaging.onMessage.listen " + e.toString());
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('A new onMessageOpenedApp event was published!');
      print('Message data: ${message.data}');
      // if (message.data != null) {
      onSelectNotification(json.encode(message.data));
      // }
    });

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        // RemoteNotification notification = message.notification;
        // AndroidNotification android = message.notification?.android;
        // message.data.addAll({"body": message.notification.body, "title": message.notification.title});
        // LocalNotificationModel _notificationModel = LocalNotificationModel.fromJson(message.data);
        // global.localNotificationModel = _notificationModel;
        // setState(() {});
        // if (notification != null && android != null) {
        //   _navigateToScreens(global.localNotificationModel);

        // }
        print('getInitialMessage return not null');
        print('Message Data:${message.data}');
        print('Message Notification:${message.notification!.android}');
        print('Message Notification:${message.notification}');
        print('Message Notification:${message.notification!.body}');

        global.generalPayload = json.encode(message.data);
        print(global.generalPayload.toString());
        // onSelectNotification(json.encode(message.data));
      }
    });

    FirebaseMessaging.instance.onTokenRefresh.listen((String token) {
      // Handle token refresh here
      print("Refreshed Token: $token");
      // Send the new token to your server for updating user records
      // sendTokenToServer(token);
      global.sp!.setString("fcm_token", token);
      global.sp!.setString("fcm_token_time", DateTime.now().toIso8601String());
    });
  }

  @override
  void initState() {
    // });
    super.initState();
    // Get.find<ColorController>().isDarkMode = (WidgetsBinding.instance.window.platformBrightness) == Brightness.dark;
    Get.find<ColorController>().update();
    initializeNotification();
    _initDeepLinks();
    _checkPendingAddMatchNotification();
  }

  // Check for pending add match notifications from background
  void _checkPendingAddMatchNotification() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? pendingNotification = prefs.getString('pending_add_match_notification');

      if (pendingNotification != null) {
        print("Found pending add match notification: $pendingNotification");

        Map<String, dynamic> notificationData = json.decode(pendingNotification);

        if (notificationData['matchUserId'] != null && notificationData['matchUserName'] != null) {
          // Wait a bit for controllers to be initialized
          await Future.delayed(Duration(seconds: 2));

          int matchUserId = int.parse(notificationData['matchUserId']);
          String matchUserName = notificationData['matchUserName'];

          print("Processing pending add match: $matchUserName (ID: $matchUserId)");

          // Call add match API
          await Get.find<MatchController>().addMatch(matchUserId, matchUserName, isFreshOne: true);

          print("Successfully processed pending add match: $matchUserName");
        }

        // Clear the pending notification
        await prefs.remove('pending_add_match_notification');
      }
    } catch (e) {
      print("Error processing pending add match notification: $e");
    }
  }

  // void handleLinkInKillMode2(Uri appLink, bool isFromInitialLink) async {
  //   try {
  //     final queryParams = appLink.queryParameters;
  //     if (appLink.origin == "https://security.onne.ai") {
  //       // Check if the path is 'download'
  //       String token = appLink.pathSegments[1];
  //       print("token: $token");
  //       // Get.find<LoginController>().forgotPassword(email: token);
  //       if (isFromInitialLink == false) {
  //         Get.to(() => ForgotChangePasswordScreen(token: token));
  //       } else {
  //         global.resetPasswordToken = token;
  //         // Get.to(() => ForgotChangePasswordScreen(token: token));
  //       }
  //     }
  //   } catch (e) {
  //     print('Error in handleLinkInKillMode2: $e');
  //   }
  // }
  void handleLinkInKillMode2(Uri uri, bool fromInitialLink) {
    print("Handling deep link: $uri (fromInitialLink=$fromInitialLink)");

    if (uri.pathSegments.contains("resetPassword")) {
      final token = uri.pathSegments.last;
      print("Extracted resetPassword token: $token");

      // Navigate to your reset password screen
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => ForgotChangePasswordScreen(token: token),
        ),
      );
    } else {
      print("Deep link path not recognized: ${uri.path}");
    }
  }

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  bool isFromInitialLink = false;
  Future<void> _initDeepLinks() async {
    try {
      print("_initDeepLinks called from main.dart");
      _appLinks = AppLinks(); // Initialize AppLinks

      // --- STANDARD INITIAL DEEP LINK (iOS Universal Links & Android App Links if not from referrer) ---

      // Only if not handled by a specific mechanism like referrer
      try {
        final Uri? initialUri = await _appLinks.getInitialLink();
        if (initialUri != null) {
          print('Received initial deep link (getInitialAppLink): $initialUri');
          isFromInitialLink = true;
          handleLinkInKillMode2(initialUri, true); // Your common handler
        } else {
          print('No initial deep link found via getInitialAppLink().');
        }
      } catch (e) {
        print('Error getting initial deep link: $e');
      }

      // --- LISTEN FOR INCOMING DEEP LINKS (while app is running) ---
      _appLinks.uriLinkStream.listen((uri) {
        if (isFromInitialLink == false) {
          print('Received incoming deep link (uriLinkStream): $uri');
          handleLinkInKillMode2(uri, false); // Your common handler
        } else {
          isFromInitialLink = false;
        }
      }, onError: (err) {
        print('Error on deep link stream: $err');
      });
    } catch (e) {
      print('Failed to initialize deep links overall: $e');
    }
  }

  ColorController colorController = Get.put(ColorController());
  //Warning: Don't arbitrarily adjust the position of calling the BotToastInit function
  final botToastBuilder = BotToastInit();
  final getPages = [
    GetPage(
      name: "/",
      page: () {
        return SplashScreen();
      },
    ),
    GetPage(
      name: "/login",
      page: () {
        return LoginScreen();
      },
    ),
    GetPage(
      name: "/sigup",
      page: () {
        return SignUpScreen();
      },
    ),
    GetPage(
      name: "/add-more-data",
      page: () {
        return AddMoreDataSigUpScreen();
      },
    ),
    GetPage(
      name: "/birth-time-selection",
      page: () {
        return BirthTimeSelectionScreen();
      },
    ),
  ];

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetBuilder<ColorController>(
      builder: (c) {
        return GetMaterialApp(
          navigatorKey: navigatorKey,
          // builder: BotToastInit(),
          builder: (context, child) {
            // child = myBuilder(context, child); //do something
            child = botToastBuilder(context, child);
            return child;
          },
          // initialRoute: '/',
          // routes: {
          //   '/': (_) => const HomeScreen(),
          // },
          onGenerateRoute: (settings) {
            if (settings.name != null && settings.name!.startsWith('/resetPassword/')) {
              final token = settings.name!.split('/').last;
              return MaterialPageRoute(
                builder: (_) => ForgotChangePasswordScreen(token: token),
              );
            }
            return MaterialPageRoute(builder: (_) => HomeScreen());
          },
          supportedLocales: const [
            Locale('en', 'US'),
            Locale('en', 'IN'),
            Locale('fr', 'FR'),
            // add more as needed
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          debugShowCheckedModeBanner: false,
          initialBinding: NetworkBinding(),
          // getPages: getPages,
          // initialRoute: "/",
          title: 'Onne',
          theme: nativeTheme(),
          // darkTheme: nativeDarkTheme(),
          // themeMode: ThemeMode.light,
          home: ShowCaseWidget(builder: (context) => const SplashScreen()),
        );
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'You have pushed the button this many times:',
            ),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}
