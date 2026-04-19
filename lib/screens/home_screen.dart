import 'dart:ui' as ui;

import 'package:appinio_swiper/appinio_swiper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/screens/product_detail_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/home_controller.dart';
import 'package:onneai_app/controllers/inapp_purchase_controller.dart';
import 'package:onneai_app/models/about_me_insights_model.dart';
import 'package:onneai_app/models/onne_now_model.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/notification_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/models/date_time_model.dart';
import 'package:onneai_app/screens/notification_screen.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/subscription_button.dart';
import 'package:badges/badges.dart' as badges;
import 'package:screenshot/screenshot.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

// ignore: must_be_immutable
class HomeScreen extends StatefulWidget {
  // HomeScreen({super.key, a, o}) : super(a: a, o: o, r: 'HomeScreen');
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  ColorController colorController = Get.find<ColorController>();
  SplashController splashController = Get.put(SplashController());

  HomeController homeController = Get.find<HomeController>();
  // SearchUserController searchUserController = Get.find<SearchUserController>();
  TabController? tabController;
  final AppinioSwiperController controller = AppinioSwiperController();
  List<ScreenshotController> aboutMeScreenshotController = [];
  List<ScreenshotController> todaysFortuneScreenShotController = [];
  final AppinioSwiperController controllerForTodayOnne = AppinioSwiperController();
  LifeCycleController lifeCycleController = Get.put(LifeCycleController());
  NotificationController notificationController = Get.find<NotificationController>();
  int initialIndexForTodayOnne = 0;

  @override
  void initState() {
    super.initState();
    // startCurrentLocationFetcingAndUpdating();

    tabController = TabController(length: 2, vsync: this);
    // homeController.isHomeInitLoaded = true;
    // homeController.update();
    if (homeController.isHomeInitLoaded == false) {
      homeController.isHomeInitLoaded = true;

      init();
      // animation();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // homeController.update();

        // if (global.generalPayload != null) {
        //   Map<String, dynamic> convetedPayLoad = json.decode(global.generalPayload);
        //   Get.to(() => const NotificationScreen());
        // }

        Get.find<BottomNavController>().isBottomBgBlack = false;

        tabController!.addListener(
          () {
            print("Tab changed");
            homeController.currentTabIndex = tabController!.index;
            homeController.update();
            homeController.currentSwipePageIndex = 0;
            homeController.currentCardStep = 0;
            homeController.currentSwipePageIndexForTodayOnne = 0;
            homeController.currentCardStepForTodayOnne = 0;
            // if (controller.isBlank == false) {
            //   controller.swipeDefault();
            //   WidgetsBinding.instance.addPostFrameCallback((_) {
            //     controller.setCardIndex(0);
            //   });
            // }
            setState(() {});
          },
        );
        homeController.currentSwipePageIndex = 0;
        homeController.currentCardStep = 0;
        homeController.currentSwipePageIndexForTodayOnne = 0;
        homeController.currentCardStepForTodayOnne = 0;
        homeController.currentTabIndex = 0;

        // Timer(Duration(seconds: 3), () {
        //   Get.to(() => HomeScreen());
        // });
        if (splashController.assetData.settings.isEmpty) {
          splashController.getAssetData();
        }
      });
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    controller.dispose();
    controllerForTodayOnne.dispose();
    tabController!.dispose();
  }

  ui.Image? image;

  void _launchAppStoreSubscriptions() async {
    const url = 'https://apps.apple.com/account/subscriptions';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  init() async {
    // Always load the background image if not already loaded
    if (image == null) {
      const keyName = 'assets/images/Pattern.png';
      final data = (await rootBundle.load(keyName));
      final bytes = data.buffer.asUint8List();
      image = await decodeImageFromList(bytes);
      setState(() {});
    }

    // Only load data if not already loaded (first time only)
    bool hasOnneNowData = homeController.onneNow != null &&
        homeController.onneNow!.insightsList != null &&
        homeController.onneNow!.insightsList!.isNotEmpty;
    bool hasAboutMeData = homeController.aboutMeInsights != null &&
        homeController.aboutMeInsights!.insightsList != null &&
        homeController.aboutMeInsights!.insightsList!.isNotEmpty;
    // Check if it's the same day
    bool isSameDay = homeController.currentOnneNowDate.year == DateTime.now().year &&
        homeController.currentOnneNowDate.month == DateTime.now().month &&
        homeController.currentOnneNowDate.day == DateTime.now().day;

    // Load OnneNow if data doesn't exist or date changed
    if (!hasOnneNowData || !isSameDay) {
      homeController.isOnneNowLoaded = false;
      homeController.onneNowApiCallCount++;
      homeController.selectedDate = null;
      homeController.onneNow = OnneNow();
      homeController.clearLazyloadingForOnneNow();
      homeController.currentOnneNowDate = DateTime.now();
      await homeController.getOnneNow(homeController.currentOnneNowDate);
    }

    // Load AboutMe independently if data doesn't exist
    if (!hasAboutMeData) {
      homeController.isAboutMeLoaded = false;
      homeController.aboutMeApiCallCount++;
      homeController.aboutMeInsights = AboutMeInsights();
      homeController.clearLazyloadingForAboutMe();
      await homeController.aboutMe();
    }
    homeController.isOnneNowLoaded = true;
    homeController.isAboutMeLoaded = true;
    homeController.update();

    // Initialize screenshot controllers after data is loaded
    _initializeScreenshotControllers();

    homeController.isHomeInitLoaded = false;
  }

  /// Initialize screenshot controllers based on loaded data
  void _initializeScreenshotControllers() {
    // Initialize screenshot controllers for onneNow
    todaysFortuneScreenShotController.clear();
    if (homeController.onneNow != null && homeController.onneNow!.insightsList != null) {
      for (int i = 0; i < homeController.onneNow!.insightsList!.length; i++) {
        todaysFortuneScreenShotController.add(ScreenshotController());
      }
    }

    // Initialize screenshot controllers for aboutMe
    aboutMeScreenshotController.clear();
    if (homeController.aboutMeInsights != null && homeController.aboutMeInsights!.insightsList != null) {
      for (int i = 0; i < homeController.aboutMeInsights!.insightsList!.length; i++) {
        aboutMeScreenshotController.add(ScreenshotController());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        global.exitAppConfirmationDialog();
      },
      child: Scaffold(
        backgroundColor: theme.secondaryBlueColor,
        appBar: AppBar(
          // toolbarHeight: 100,

          backgroundColor: colorController.isDarkMode! ? theme.secondaryBlueColor.withOpacity(1) : null,
          // backgroundColor: Colors.red,
          elevation: 0,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.transparent,
          title: Padding(
            padding: const EdgeInsets.only(top: 20),
            child: const Text("ONNE NOW"),
          ),
          centerTitle: true,
          leadingWidth: 70,
          toolbarHeight: 70,
          leading: Padding(
            padding: EdgeInsets.only(left: 25, top: 20),
            child: GestureDetector(
              onTap: () {
                // Get.to(() => MatchScreen());
                // showPopover(
                //   context: context,
                //   bodyBuilder: (context) {
                //     return Container(
                //       // height: 250,
                //       color: Colors.white,
                //       width: Get.width,
                //       // color: Colors.white,
                //       child: CalendarCarousel<Event>(
                //         onDayPressed: (date, events) {
                //           setState(() {
                //             _currentDate = date;
                //           });
                //         },
                //         thisMonthDayBorderColor: Colors.grey,
                //         selectedDateTime: _currentDate,
                //         daysHaveCircularBorder: false,
                //         showOnlyCurrentMonthDate: false,
                //         weekendTextStyle: TextStyle(
                //           color: Colors.red,
                //         ),
                //         selectedDayTextStyle: TextStyle(
                //           color: Colors.yellow,
                //         ),
                //         todayButtonColor: Colors.transparent,
                //         todayTextStyle: TextStyle(
                //           color: Colors.blue,
                //         ),
                //         selectedDayButtonColor: Colors.blue,
                //         selectedDayBorderColor: Colors.yellow,
                //         iconColor: Colors.blue,
                //         headerTextStyle: TextStyle(
                //           color: Colors.blue,
                //           fontSize: 20,
                //         ),
                //         weekdayTextStyle: TextStyle(
                //           color: Colors.blue,
                //           fontWeight: FontWeight.bold,
                //         ),
                //         locale: 'en',
                //         // width: 150,
                //         height: 300,
                //       ),
                //     );
                //   },
                //   onPop: () => print('Popover was popped!'),
                //   direction: PopoverDirection.bottom,
                //   width: 200,
                //   height: 400,
                //   arrowHeight: 15,
                //   arrowWidth: 30,
                // );

                showDialog(
                  context: context,
                  barrierColor: Colors.transparent,
                  builder: (context) {
                    return AlertDialog(
                      alignment: Alignment.topCenter,
                      backgroundColor: Colors.white,
                      shadowColor: Colors.black,
                      insetPadding: EdgeInsets.only(top: 60, left: 20, right: 20),
                      content: Container(
                        // margin: EdgeInsets.only(top: 50),
                        // height: 250,
                        height: 300,
                        width: Get.width,
                        // color: Colors.white,
                        child: GetBuilder<HomeController>(builder: (c) {
                          return SfDateRangePicker(
                            headerHeight: 60,
                            initialSelectedDate: homeController.selectedDate,
                            selectionShape: DateRangePickerSelectionShape.rectangle,
                            rangeTextStyle: TextStyle(color: Theme.of(context).primaryColor),
                            onSelectionChanged: (dateRangePickerSelectionChangedArgs) async {
                              Get.back();
                              print("dateRangePickerSelectionChangedArgs " +
                                  dateRangePickerSelectionChangedArgs.value.toString());
                              dateRangePickerSelectionChangedArgs.value;
                              homeController.selectedDate = dateRangePickerSelectionChangedArgs.value;
                              homeController.onneNow = OnneNow();
                              homeController.currentOnneNowDate = dateRangePickerSelectionChangedArgs.value;
                              homeController.onneNowApiCallCount++;
                              homeController.currentTabIndex = 0;
                              tabController!.animateTo(0);
                              homeController.currentSwipePageIndexForTodayOnne = 0;
                              homeController.currentCardStepForTodayOnne = 0;
                              homeController.update();
                              initialIndexForTodayOnne = 0;
                              setState(() {});
                              homeController.pageNumberForOnneNow = 1;
                              await homeController.getOnneNow(homeController.currentOnneNowDate);
                              await Future.delayed(Duration(milliseconds: 500));
                              controllerForTodayOnne.setCardIndex(0);
                              homeController.update();
                              todaysFortuneScreenShotController.clear();
                              if (homeController.onneNow != null && homeController.onneNow!.insightsList != null) {
                                for (int i = 0; i < homeController.onneNow!.insightsList!.length; i++) {
                                  var i = new ScreenshotController();
                                  todaysFortuneScreenShotController.add(i);
                                }
                              }
                            },
                            selectionColor: Theme.of(context).primaryColor,
                            selectionTextStyle:
                                TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 17),
                            monthCellStyle: DateRangePickerMonthCellStyle(
                              textStyle: TextStyle(color: Color(0xFF45454A), fontSize: 17),
                            ),
                            yearCellStyle: DateRangePickerYearCellStyle(
                                cellDecoration: BoxDecoration(
                                  color: Colors.white,
                                ),
                                todayCellDecoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor, borderRadius: BorderRadius.circular(10)),
                                todayTextStyle:
                                    TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 17)),
                            selectionMode: DateRangePickerSelectionMode.single,
                            // monthViewSettings:DateRangePickerMonthViewSettings() ,
                            showNavigationArrow: true,
                            backgroundColor: Colors.white,
                            headerStyle:
                                DateRangePickerHeaderStyle(backgroundColor: Colors.white, textAlign: TextAlign.center),
                            // view: DateRangePickerView.,
                            // cellBuilder: (context, cellDetails) {
                            //   return Text("Jd");
                            // },
                          );
                        }),
                        // child: CalendarCarousel<Event>(

                        //   onDayPressed: (date, events) {
                        //     setState(() {
                        //       _currentDate = date;
                        //     });
                        //   },
                        //   thisMonthDayBorderColor: Colors.transparent,

                        //   selectedDateTime: _currentDate,
                        //   daysHaveCircularBorder: false,
                        //   showOnlyCurrentMonthDate: false,
                        //   weekendTextStyle: TextStyle(color: Color(0xFF797B86), fontWeight: FontWeight.bold, fontSize: 12.5),
                        //   selectedDayTextStyle: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                        //   todayButtonColor: Colors.transparent,
                        //   todayTextStyle: TextStyle(
                        //     color: Colors.blue,
                        //   ),
                        //   selectedDayButtonColor: Theme.of(context).primaryColor,
                        //   markedDateCustomShapeBorder: CircleBorder(side: BorderSide(color: Colors.yellow)),
                        //   // markedDateCustomTextStyle: TextStyle(
                        //   //   fontSize: 18,
                        //   //   color: Colors.blue,
                        //   // ),
                        //   selectedDayBorderColor: Colors.transparent,
                        //   // markedDateCustomShapeBorder: ,
                        //   iconColor: Color(0xFF797B86),
                        //   todayBorderColor: Colors.green,
                        //   headerTextStyle: TextStyle(color: Color(0xFF0E0E0F), fontSize: 16, fontWeight: FontWeight.w600),
                        //   weekdayTextStyle: TextStyle(color: Color(0xFF797B86), fontWeight: FontWeight.bold, fontSize: 12.5),
                        //   locale: 'en',
                        //   // width: 150,
                        //   height: 320,
                        // ),
                      ),
                    );
                  },
                );
              },
              child: CircleAvatar(
                backgroundColor: colorController.isDarkMode! ? const Color(0xFF242548) : const Color(0xFFFAFAFA),
                // backgroundColor: Colors.red,
                // radius: 50,
                radius: 15,
                child: Center(
                  child: GetBuilder<HomeController>(builder: (c) {
                    return Image.asset(
                      // colorController.isDarkMode! ? "assets/images/menu-line-horizontal-white.png" : "assets/images/menu-line-horizontal.png",
                      homeController.selectedDate != null
                          ? "assets/images/calendar 01.png"
                          : "assets/images/calendar-black.png",
                      // color: Theme.of(context).primaryColor,
                      height: colorController.isDarkMode! ? 22 : 22,
                      color: homeController.selectedDate != null
                          ? Theme.of(context).primaryColor
                          : colorController.isDarkMode!
                              ? Colors.white
                              : null,
                    );
                  }),
                ),
              ),
            ),
          ),
          actions: [
            GestureDetector(
              onTap: () {
                if (colorController.isDarkMode!) {
                  Get.find<BottomNavController>().isBottomBgBlack = false;
                  Get.find<BottomNavController>().update();
                } else {
                  Get.find<BottomNavController>().isBottomBgBlack = true;
                  Get.find<BottomNavController>().update();
                }
                Get.to(() => NotificationScreen())!.then(
                  (value) {
                    Get.find<BottomNavController>().isBottomBgBlack = false;
                    // Get.find<BottomNavController>().currentIndex = 0;
                    Get.find<BottomNavController>().update();
                  },
                );
              },
              child: GetBuilder<NotificationController>(builder: (c) {
                return Container(
                  // color: Colors.red,
                  margin: EdgeInsets.only(right: 23, top: 20),
                  child: badges.Badge(
                    showBadge: ((notificationController.notificationCount != 0 &&
                                notificationController.notificationCount != null) &&
                            notificationController.notificationCount != null)
                        ? true
                        : false,
                    position: badges.BadgePosition.topEnd(top: -08, end: -4),
                    badgeStyle:
                        badges.BadgeStyle(padding: EdgeInsets.all(06), badgeColor: Theme.of(context).primaryColor),
                    badgeContent: GetBuilder<NotificationController>(builder: (c) {
                      return Padding(
                        padding: const EdgeInsets.all(1.0),
                        child: Text(
                          "${notificationController.notificationCount}",
                          style: TextStyle(fontSize: 08, color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      );
                    }),
                    child: CircleAvatar(
                      radius: 22.5,
                      backgroundColor: colorController.isDarkMode! ? const Color(0xFF242548) : const Color(0xFFFAFAFA),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 0),
                        child: Center(
                          child: Image.asset(
                            colorController.isDarkMode!
                                ? "assets/images/notification-white.png"
                                : "assets/images/notification.png",
                            height: 23,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
        // backgroundColor: Colors.red,
        body: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Positioned(
              bottom: 0,
              child: Container(
                height: Get.height / 2,
                width: Get.width,
                color: theme.secondaryBlueColor,
              ),
            ),
            Container(
              // color: Colors.yellow,
              child: Column(
                children: [
                  Container(
                    color: colorController.isDarkMode! ? theme.secondaryBlueColor : Colors.white,
                    height: Get.height * 0.28,
                  ),
                  Stack(
                    // alignment: Alignment.center,
                    children: [
                      Container(
                        height: Get.height * 0.4,
                        child: Column(
                          children: [
                            Expanded(
                              child: Container(
                                // height: 500,
                                color: colorController.isDarkMode! ? theme.secondaryBlueColor : Colors.white,
                                margin: EdgeInsets.only(bottom: 0),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                // height: 500,
                                color: theme.secondaryBlueColor,
                                width: Get.width,
                                margin: EdgeInsets.only(bottom: 0),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        // color: Colors.yellow,
                        // height: 350,
                        height: Get.height * 0.4,
                        width: Get.width,
                        child: CustomPaint(
                          painter: RPSCustomPainter2(image: image),
                          // child: Image.asset("assets/images/Pattern.png"),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Container(
                      // color: Colors.red,
                      color: theme.secondaryBlueColor,
                    ),
                  ),
                ],
              ),
            ),
            colorController.isDarkMode!
                ? Container(
                    height: Get.height,
                    width: Get.width,
                    color: theme.secondaryBlueColor.withOpacity(0.3),
                  )
                : const SizedBox(),
            Column(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GetBuilder<HomeController>(
                  builder: (c) {
                    return Container(
                      height: 45, // Set a fixed height for the tab bar container
                      margin:
                          EdgeInsets.only(top: 25, left: global.commonPadding + 20, right: global.commonPadding + 20),
                      decoration: BoxDecoration(
                        // Changed color to match the dark navy blue in the match screen
                        color: const Color(0xFF242548),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: TabBar(
                        controller: tabController,
                        // The indicator is what colors the selected tab's background
                        indicator: BoxDecoration(
                            borderRadius: BorderRadius.circular(25),
                            color: Theme.of(context).primaryColor,
                            // Using gradient instead of solid color
                            gradient: global.getCommonGradient()),
                        dividerColor: Colors.transparent,
                        indicatorPadding: EdgeInsets.zero,
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.white, // Unselected label is plain white
                        labelStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        unselectedLabelStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        onTap: (index) {
                          if (index == 0) {
                            homeController.currentTabIndex = 0;
                            homeController.update();
                            homeController.currentSwipePageIndexForTodayOnne = 0;
                            homeController.currentCardStepForTodayOnne = 0;
                            setState(() {});
                          } else if (index == 1) {
                            homeController.currentTabIndex = 1;
                            homeController.currentCardStep = 0;
                            homeController.update();
                            homeController.currentSwipePageIndex = 0;
                            setState(() {});
                          }
                        },
                        tabs: [
                          const Tab(text: "Today's Onne"),
                          const Tab(text: "My Birth Onne"),
                        ],
                      ),
                    );
                  },
                ),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                        // color: Colors.red,
                        borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(70),
                    )),
                    margin: const EdgeInsets.only(
                      top: 0,
                    ),
                    // height: Get.height * 0.60,
                    child: TabBarView(
                      physics: const NeverScrollableScrollPhysics(),
                      controller: tabController,
                      children: [
                        // first tab
                        Container(
                          // color: Colors.green,
                          child: Column(
                            // mainAxisAlignment: MainAxisAlignment.center,
                            // crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GetBuilder<HomeController>(builder: (c) {
                                return homeController.currentCardStepForTodayOnne == 0
                                    ? Container(
                                        // color: Colors.red,
                                        height: Get.height * 0.52,
                                        width: Get.width,
                                        margin: EdgeInsets.only(
                                            left: global.commonPadding + 10, right: global.commonPadding + 10, top: 80),
                                        clipBehavior: Clip.none,
                                        // decoration: BoxDecoration(color: Color(0xFFC9E9E7)),
                                        child: GetBuilder<HomeController>(builder: (c) {
                                          return homeController.isOnneNowLoaded
                                              ? (homeController.onneNow!.insightsList?.isNotEmpty ?? false)
                                                  ? Stack(
                                                      clipBehavior: Clip.none,
                                                      children: [
                                                        AppinioSwiper(
                                                          onEnd: () {
                                                            print("OnEnd Called");
                                                            homeController.currentCardStepForTodayOnne = 1;
                                                            homeController.update();
                                                          },
                                                          backgroundCardOffset: const Offset(0, -35),
                                                          backgroundCardCount: 2,
                                                          allowUnSwipe: true,
                                                          controller: controllerForTodayOnne,
                                                          allowUnlimitedUnSwipe: true,
                                                          initialIndex: initialIndexForTodayOnne,
                                                          swipeOptions: SwipeOptions.only(
                                                            up: false,
                                                            right: (homeController.onneNow?.isTodayOnneRecordFinished ==
                                                                        true &&
                                                                    (homeController.currentSwipePageIndexForTodayOnne ==
                                                                        (homeController.onneNow?.insightsList?.length ??
                                                                                0) -
                                                                            1))
                                                                ? false
                                                                : true,
                                                            down: false,
                                                            left: (homeController.onneNow?.isTodayOnneRecordFinished ==
                                                                        true &&
                                                                    (homeController.currentSwipePageIndexForTodayOnne ==
                                                                        (homeController.onneNow?.insightsList?.length ??
                                                                                0) -
                                                                            1))
                                                                ? false
                                                                : true,
                                                          ),
                                                          invertAngleOnBottomDrag: true,
                                                          onSwipeEnd: (previousIndex, targetIndex, activity) async {
                                                            homeController.currentSwipePageIndexForTodayOnne =
                                                                targetIndex;
                                                            setState(() {});
                                                            // Lazy loading: Load more data when user is near the end
                                                            if (targetIndex >=
                                                                    homeController.onneNow!.insightsList!.length / 2 &&
                                                                !homeController.isLoadingMoreOnneNow &&
                                                                global.user!.isPremiumUser!) {
                                                              homeController.isLoadingMoreOnneNow = true;
                                                              homeController.pageNumberForOnneNow++;
                                                              homeController.onneNowApiCallCount++;
                                                              await homeController.getOnneNow(
                                                                  homeController.currentOnneNowDate,
                                                                  isHideLoader: true);
                                                              homeController.isLoadingMoreOnneNow = false;
                                                              todaysFortuneScreenShotController.clear();
                                                              if (homeController.onneNow != null &&
                                                                  homeController.onneNow!.insightsList != null) {
                                                                for (int i = 0;
                                                                    i < homeController.onneNow!.insightsList!.length;
                                                                    i++) {
                                                                  var i = new ScreenshotController();
                                                                  todaysFortuneScreenShotController.add(i);
                                                                }
                                                              }
                                                            }
                                                          },
                                                          cardBuilder: (BuildContext context, int index) {
                                                            return Stack(
                                                              alignment: Alignment.center,
                                                              clipBehavior: Clip.none,
                                                              children: [
                                                                Screenshot(
                                                                  key: UniqueKey(),
                                                                  controller: todaysFortuneScreenShotController
                                                                          .asMap()
                                                                          .containsKey(index)
                                                                      ? todaysFortuneScreenShotController[index]
                                                                      : ScreenshotController(),
                                                                  child: CustomPaint(
                                                                    painter: RPSCustomPainter(
                                                                        color: homeController
                                                                                    .currentSwipePageIndexForTodayOnne ==
                                                                                index
                                                                            ? theme.getAppinioFirstBGColor()
                                                                            : index ==
                                                                                    homeController
                                                                                            .currentSwipePageIndexForTodayOnne +
                                                                                        1
                                                                                ? theme.getAppinioSeconBGColor()
                                                                                : theme.getAppinioThirdBGColor()),
                                                                    child: Container(
                                                                      width: Get.width,
                                                                      padding: const EdgeInsets.all(20),
                                                                      decoration: const BoxDecoration(),
                                                                      child: Column(
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                                        children: [
                                                                          Padding(
                                                                            padding: const EdgeInsets.only(),
                                                                            child: Stack(
                                                                              alignment: Alignment.centerRight,
                                                                              children: [
                                                                                Row(
                                                                                  crossAxisAlignment:
                                                                                      CrossAxisAlignment.start,
                                                                                  children: [
                                                                                    Container(
                                                                                        padding:
                                                                                            const EdgeInsets.all(0.7),
                                                                                        decoration: BoxDecoration(
                                                                                            border: Border.all(
                                                                                                color: colorController
                                                                                                            .selectedColor ==
                                                                                                        "Green"
                                                                                                    ? const Color(
                                                                                                        0xFF6692AF)
                                                                                                    : const Color(
                                                                                                        0xFF6692AF)),
                                                                                            shape: BoxShape.circle),
                                                                                        height: 50,
                                                                                        width: 50,
                                                                                        child: Center(
                                                                                            child: (Get.find<ProfileController>()
                                                                                                            .myUserProfileDetail
                                                                                                            .profilePictureUrl !=
                                                                                                        "" &&
                                                                                                    Get.find<ProfileController>()
                                                                                                            .myUserProfileDetail
                                                                                                            .profilePictureUrl !=
                                                                                                        null)
                                                                                                ? ClipRRect(
                                                                                                    borderRadius:
                                                                                                        BorderRadius
                                                                                                            .circular(
                                                                                                                50),
                                                                                                    child:
                                                                                                        CachedNetworkImage(
                                                                                                      height: null,
                                                                                                      imageUrl: Get.find<
                                                                                                              ProfileController>()
                                                                                                          .myUserProfileDetail
                                                                                                          .profilePictureUrl!,
                                                                                                      progressIndicatorBuilder:
                                                                                                          (context, url,
                                                                                                                  downloadProgress) =>
                                                                                                              Padding(
                                                                                                        padding:
                                                                                                            const EdgeInsets
                                                                                                                .all(
                                                                                                                8.0),
                                                                                                        child: Center(
                                                                                                            child: CircularProgressIndicator(
                                                                                                                value: downloadProgress
                                                                                                                    .progress)),
                                                                                                      ),
                                                                                                      errorWidget: (context,
                                                                                                              url,
                                                                                                              error) =>
                                                                                                          const Icon(Icons
                                                                                                              .error),
                                                                                                    ),
                                                                                                  )
                                                                                                // : Icon(
                                                                                                //     Icons.person,
                                                                                                //     size: 30,
                                                                                                //     color: Theme.of(context).primaryColor,
                                                                                                //   ),
                                                                                                : global
                                                                                                    .getDefaultUserImage())),
                                                                                    Padding(
                                                                                      padding: const EdgeInsets.only(
                                                                                          left: 15),
                                                                                      child: Column(
                                                                                        crossAxisAlignment:
                                                                                            CrossAxisAlignment.start,
                                                                                        children: [
                                                                                          Text(
                                                                                            "${global.user!.name}",
                                                                                            style: Theme.of(context)
                                                                                                .primaryTextTheme
                                                                                                .titleMedium!
                                                                                                .copyWith(
                                                                                                    color: theme
                                                                                                        .secondaryBlueColor),
                                                                                          ),
                                                                                          Padding(
                                                                                            padding:
                                                                                                const EdgeInsets.only(
                                                                                                    top: 0),
                                                                                            child: Text(
                                                                                              global.getDateFormat(
                                                                                                DateTimeModel(
                                                                                                    day: homeController
                                                                                                        .currentOnneNowDate
                                                                                                        .day,
                                                                                                    month: homeController
                                                                                                        .currentOnneNowDate
                                                                                                        .month,
                                                                                                    year: homeController
                                                                                                        .currentOnneNowDate
                                                                                                        .year),
                                                                                              ),
                                                                                              style: Theme.of(context)
                                                                                                  .primaryTextTheme
                                                                                                  .displaySmall,
                                                                                            ),
                                                                                          )
                                                                                        ],
                                                                                      ),
                                                                                    )
                                                                                  ],
                                                                                ),
                                                                                GestureDetector(
                                                                                  onTap: () {
                                                                                    final RenderBox? box =
                                                                                        context.findRenderObject()
                                                                                            as RenderBox?;
                                                                                    final Rect? position = box
                                                                                                ?.localToGlobal(
                                                                                                    Offset.zero) !=
                                                                                            null
                                                                                        ? Rect.fromPoints(
                                                                                            box!.localToGlobal(
                                                                                                Offset.zero),
                                                                                            box.localToGlobal(box.size
                                                                                                .bottomRight(
                                                                                                    Offset.zero)),
                                                                                          )
                                                                                        : null;
                                                                                    // homeController.shareHomeOnne(homeController.onneNow!.insightsList![index].screenshotController!);
                                                                                    homeController.shareHomeOnne(
                                                                                        todaysFortuneScreenShotController[
                                                                                            index],
                                                                                        sharePositionOrigin: position);
                                                                                  },
                                                                                  child: CircleAvatar(
                                                                                    radius: 20,
                                                                                    backgroundColor:
                                                                                        Colors.white.withOpacity(0.2),
                                                                                    child: Center(
                                                                                      child: Image.asset(
                                                                                        "assets/images/upload.png",
                                                                                        height: 20,
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                )
                                                                              ],
                                                                            ),
                                                                          ),
                                                                          Container(
                                                                            constraints: BoxConstraints(
                                                                                maxHeight: Get.height * 0.32),
                                                                            padding: EdgeInsets.only(
                                                                                top: 0,
                                                                                left: global.commonPadding + 15,
                                                                                right: global.commonPadding + 15,
                                                                                bottom: 30),
                                                                            child: Text(
                                                                              "${homeController.onneNow!.insightsList![index].text}",
                                                                              textAlign: TextAlign.center,
                                                                              style: Theme.of(context)
                                                                                  .primaryTextTheme
                                                                                  .bodyMedium,
                                                                            ),
                                                                          ),
                                                                          GestureDetector(
                                                                            onTap: () {
                                                                              // _launchAppStoreSubscriptions();
                                                                            },
                                                                            child: Padding(
                                                                              padding:
                                                                                  const EdgeInsets.only(bottom: 15),
                                                                              child: RichText(
                                                                                text: TextSpan(
                                                                                  text: "Prepared with ",
                                                                                  style: Theme.of(context)
                                                                                      .primaryTextTheme
                                                                                      .displaySmall!
                                                                                      .copyWith(
                                                                                        color: const Color(0xFF201913)
                                                                                            .withOpacity(0.5),
                                                                                        fontSize: 10.8,
                                                                                      ),
                                                                                  children: [
                                                                                    TextSpan(
                                                                                      text: "🖤",
                                                                                      style: Theme.of(context)
                                                                                          .primaryTextTheme
                                                                                          .displaySmall!
                                                                                          .copyWith(
                                                                                              color: const Color(
                                                                                                  0xFF201913),
                                                                                              fontSize: 10.8),
                                                                                    ),
                                                                                    TextSpan(
                                                                                      text: " by Onne",
                                                                                      style: Theme.of(context)
                                                                                          .primaryTextTheme
                                                                                          .displaySmall!
                                                                                          .copyWith(
                                                                                              color: const Color(
                                                                                                      0xFF201913)
                                                                                                  .withOpacity(0.5),
                                                                                              fontSize: 10.8),
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          )
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            );
                                                          },
                                                          cardCount: global.user!.isPremiumUser! == false
                                                              ? homeController.onneNow!.insightsList!.length >= 10
                                                                  ? 10
                                                                  : homeController.onneNow!.insightsList!.length
                                                              : homeController.onneNow!.insightsList!.length,
                                                        ),

                                                        // Fixed position left button (half outside card)
                                                        (homeController.currentSwipePageIndexForTodayOnne != 0)
                                                            ? Positioned(
                                                                left: -20,
                                                                top: 0,
                                                                bottom: 0,
                                                                child: Center(
                                                                  child: InkWell(
                                                                    onTap: () async {
                                                                      controllerForTodayOnne.unswipe();
                                                                    },
                                                                    child: Container(
                                                                      decoration: BoxDecoration(
                                                                        shape: BoxShape.circle,
                                                                        boxShadow: [
                                                                          BoxShadow(
                                                                            color: Colors.black.withOpacity(0.12),
                                                                            spreadRadius: 3.5,
                                                                            blurRadius: 5,
                                                                          ),
                                                                        ],
                                                                      ),
                                                                      child: CircleAvatar(
                                                                        backgroundColor: Colors.white,
                                                                        radius: 25,
                                                                        child: Center(
                                                                          child: Icon(
                                                                            Icons.arrow_back_rounded,
                                                                            color: theme.secondaryBlueColor,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              )
                                                            : const SizedBox(),

                                                        // Fixed position right button (half outside card)
                                                        // Show right arrow button if either:
                                                        // 1. User is on last card AND either:
                                                        //    - There are more insights to load OR
                                                        //    - The record is not finished OR
                                                        //    - User is not premium
                                                        // 2. User is not on last card
                                                        ((homeController.currentSwipePageIndexForTodayOnne ==
                                                                        (homeController.onneNow?.insightsList?.length ??
                                                                                0) -
                                                                            1) &&
                                                                    (((homeController.onneNow?.insightsList?.length !=
                                                                                homeController
                                                                                        .currentSwipePageIndexForTodayOnne +
                                                                                    1) ||
                                                                            (homeController.onneNow
                                                                                    ?.isTodayOnneRecordFinished ==
                                                                                false)) ||
                                                                        (global.user!.isPremiumUser! == false))) ||
                                                                (homeController.currentSwipePageIndexForTodayOnne <
                                                                    (homeController.onneNow?.insightsList?.length ??
                                                                            0) -
                                                                        1)
                                                            ? Positioned(
                                                                right: -20,
                                                                top: 0,
                                                                bottom: 0,
                                                                child: Center(
                                                                  child: InkWell(
                                                                    onTap: () async {
                                                                      controllerForTodayOnne.swipeLeft();
                                                                    },
                                                                    child: Container(
                                                                      decoration: BoxDecoration(
                                                                        shape: BoxShape.circle,
                                                                        boxShadow: [
                                                                          BoxShadow(
                                                                            color: Colors.black.withOpacity(0.12),
                                                                            spreadRadius: 3.5,
                                                                            blurRadius: 5,
                                                                          ),
                                                                        ],
                                                                      ),
                                                                      child: CircleAvatar(
                                                                        backgroundColor: Colors.white,
                                                                        radius: 25,
                                                                        child: Center(
                                                                          child: Icon(
                                                                            Icons.arrow_forward_sharp,
                                                                            color: theme.secondaryBlueColor,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              )
                                                            : const SizedBox(),
                                                      ],
                                                    )
                                                  : AppinioSwiper(
                                                      backgroundCardOffset: const Offset(0, -35),
                                                      backgroundCardCount: 2,
                                                      allowUnSwipe: true,
                                                      initialIndex: 0,
                                                      swipeOptions: const SwipeOptions.only(
                                                          up: false, right: false, down: false, left: false),
                                                      cardBuilder: (BuildContext context, int index) {
                                                        return CustomPaint(
                                                          painter: RPSCustomPainter(
                                                              color: homeController.currentSwipePageIndexForTodayOnne ==
                                                                      index
                                                                  ? theme.getAppinioFirstBGColor()
                                                                  : index ==
                                                                          homeController
                                                                                  .currentSwipePageIndexForTodayOnne +
                                                                              1
                                                                      ? theme.getAppinioSeconBGColor()
                                                                      : theme.getAppinioThirdBGColor()),
                                                          child: Container(
                                                              width: Get.width,
                                                              padding: const EdgeInsets.all(20),
                                                              decoration: const BoxDecoration(),
                                                              child: Column(
                                                                mainAxisAlignment: MainAxisAlignment.center,
                                                                children: [
                                                                  Image.asset(
                                                                    colorController.isDarkMode!
                                                                        ? "assets/images/homeWhite.png"
                                                                        : "assets/images/homeBlack.png",
                                                                    height: 70,
                                                                    color: Colors.black54,
                                                                  ),
                                                                  const SizedBox(height: 10),
                                                                  Text(
                                                                    "No data found.",
                                                                    style: TextStyle(color: Colors.black),
                                                                  ),
                                                                ],
                                                              )),
                                                        );
                                                      },
                                                      cardCount: 5,
                                                    )
                                              : AppinioSwiper(
                                                  backgroundCardOffset: const Offset(0, -35),
                                                  backgroundCardCount: 2,
                                                  allowUnSwipe: true,
                                                  initialIndex: 0,
                                                  swipeOptions: const SwipeOptions.only(
                                                      up: false, right: false, down: false, left: false),
                                                  cardBuilder: (BuildContext context, int index) {
                                                    return CustomPaint(
                                                      painter: RPSCustomPainter(
                                                          color: homeController.currentSwipePageIndexForTodayOnne ==
                                                                  index
                                                              ? theme.getAppinioFirstBGColor()
                                                              : index ==
                                                                      homeController.currentSwipePageIndexForTodayOnne +
                                                                          1
                                                                  ? theme.getAppinioSeconBGColor()
                                                                  : theme.getAppinioThirdBGColor()),
                                                      child: Container(
                                                          width: Get.width,
                                                          padding: const EdgeInsets.all(20),
                                                          decoration: const BoxDecoration(),
                                                          child: Center(child: CircularProgressIndicator())),
                                                    );
                                                  },
                                                  cardCount: 5,
                                                );
                                        }),
                                      )
                                    : homeController.currentCardStepForTodayOnne == 1
                                        ? Stack(
                                            children: [
                                              Container(
                                                margin: const EdgeInsets.only(left: 20, right: 20, top: 30),
                                                height: Get.height * 0.6,
                                                width: Get.width,
                                                padding: EdgeInsets.only(left: 50, right: 50),
                                                decoration: BoxDecoration(
                                                    image: DecorationImage(
                                                        image: AssetImage(colorController.selectedColor == "Green"
                                                            ? 'assets/images/gradientGreenBG.png'
                                                            : "assets/images/gredientOrangeBG.png"),
                                                        fit: BoxFit.fill),
                                                    borderRadius: BorderRadius.circular(25)),
                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      "We have lots more astrology insights for you.",
                                                      style: Theme.of(context).primaryTextTheme.bodyLarge,
                                                      textAlign: TextAlign.center,
                                                    ),
                                                    PrimaryButton(
                                                      voidCallback: () async {
                                                        // if (homeController.onneNow?.isPremiumAccount == true) {
                                                        if (global.user!.isPremiumUser!) {
                                                          // global
                                                          //     .showOnlyLoaderDialog(
                                                          //         context);
                                                          int tempIndex =
                                                              homeController.onneNow?.insightsList?.length ?? 0;
                                                          homeController.currentCardStepForTodayOnne = 0;
                                                          homeController.update();
                                                          // Future.delayed(Duration(seconds: 2)).then(
                                                          //   (value) async {
                                                          //   },
                                                          // );
                                                          homeController.pageNumberForOnneNow++;
                                                          homeController.onneNowApiCallCount++;
                                                          await homeController
                                                              .getOnneNow(homeController.currentOnneNowDate);
                                                          if ((homeController.onneNow?.isTodayOnneRecordFinished ??
                                                                  false) &&
                                                              tempIndex ==
                                                                  homeController.onneNow?.insightsList?.length) {
                                                            homeController.currentSwipePageIndexForTodayOnne =
                                                                tempIndex - 1;
                                                            Future.delayed(Duration(seconds: 1)).then(
                                                              (value) async {
                                                                for (var i = 0; i < tempIndex - 1; i++) {
                                                                  await controllerForTodayOnne.swipeLeft();
                                                                }
                                                                // global.hideLoader();
                                                                homeController.update();
                                                              },
                                                            );
                                                            global.showSnackBar(Text("No more data available"), false);
                                                          } else {
                                                            homeController.currentSwipePageIndexForTodayOnne =
                                                                tempIndex;

                                                            Future.delayed(Duration(seconds: 1)).then(
                                                              (value) async {
                                                                for (var i = 0; i < tempIndex; i++) {
                                                                  await controllerForTodayOnne.swipeLeft();
                                                                }
                                                                // controllerForTodayOnne.setCardIndex(tempIndex);
                                                                // global.hideLoader();
                                                                homeController.update();
                                                              },
                                                            );
                                                          }

                                                          // controllerForTodayOnne.swipeDefault();
                                                          homeController.update();
                                                          todaysFortuneScreenShotController.clear();
                                                          for (int i = 0;
                                                              i < homeController.onneNow!.insightsList!.length;
                                                              i++) {
                                                            var i = new ScreenshotController();
                                                            todaysFortuneScreenShotController.add(i);
                                                          }
                                                        } else {
                                                          homeController.currentCardStepForTodayOnne = 2;
                                                          homeController.update();
                                                        }
                                                      },
                                                      width: Get.width - 190,
                                                      margine: EdgeInsets.only(top: 15),
                                                      text: "Load more cards",
                                                    )
                                                  ],
                                                ),
                                              ),
                                              Positioned(
                                                top: 18,
                                                right: 13,
                                                child: InkWell(
                                                  // The child that doesn't get rebuilt
                                                  onTap: () {
                                                    // homeController
                                                    //     .currentSwipePageIndex = 0;
                                                    // homeController
                                                    //     .currentCardStep = 0;
                                                    homeController.currentSwipePageIndexForTodayOnne = 0;
                                                    homeController.currentCardStepForTodayOnne = 0;
                                                    homeController.update();
                                                  },
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Container(
                                                      width: 34,
                                                      height: 34,
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        gradient: global.getCommonGradient(),
                                                        color: global.getCommonGradient() == null
                                                            ? Theme.of(context).primaryColor
                                                            : null,
                                                      ),
                                                      child: Center(
                                                        child: Icon(
                                                          Icons.close,
                                                          color: Colors.white,
                                                          size: 20,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        : Stack(
                                            children: [
                                              Container(
                                                margin: const EdgeInsets.only(left: 20, right: 20, top: 30),
                                                height: Get.height * 0.6,
                                                width: Get.width,
                                                padding: EdgeInsets.only(left: 25, right: 25, top: 0, bottom: 0),
                                                decoration: BoxDecoration(
                                                    image: DecorationImage(
                                                        image: AssetImage(colorController.selectedColor == "Green"
                                                            ? 'assets/images/gradientGreenBG.png'
                                                            : "assets/images/gredientOrangeBG.png"),
                                                        fit: BoxFit.fill),
                                                    borderRadius: BorderRadius.circular(25)),
                                                child: Center(
                                                  child: SingleChildScrollView(
                                                    child: Column(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                      children: [
                                                        Padding(
                                                          padding: const EdgeInsets.only(),
                                                          child: Stack(
                                                            alignment: Alignment.centerRight,
                                                            children: [
                                                              Padding(
                                                                padding: const EdgeInsets.only(left: 15),
                                                                child: Column(
                                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                                  children: [
                                                                    Text(
                                                                      "Upgrade to premium",
                                                                      style:
                                                                          Theme.of(context).primaryTextTheme.bodyLarge,
                                                                    ),
                                                                    Padding(
                                                                      padding: const EdgeInsets.only(top: 0),
                                                                      child: Text(
                                                                        "Discover deeper connections and cosmic insights, without limits.",
                                                                        style: Theme.of(context)
                                                                            .primaryTextTheme
                                                                            .displaySmall!
                                                                            .copyWith(
                                                                                fontSize: 14,
                                                                                color: theme.secondaryBlueColor
                                                                                    .withOpacity(0.5)),
                                                                        textAlign: ui.TextAlign.center,
                                                                      ),
                                                                    )
                                                                  ],
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        Padding(
                                                          padding: const EdgeInsets.only(bottom: 20, top: 50),
                                                          child: Column(
                                                            children: [
                                                              Padding(
                                                                  padding: EdgeInsets.only(left: 25, right: 25),
                                                                  child: Row(
                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                    children: [
                                                                      Column(
                                                                        children: [
                                                                          CircleAvatar(
                                                                            radius: 30,
                                                                            backgroundColor: Colors.white,
                                                                            child: Center(
                                                                              child: Image.asset(
                                                                                "assets/images/cards.png",
                                                                                height: 27,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                          Padding(
                                                                            padding: EdgeInsets.only(top: 10),
                                                                            child: Text(
                                                                              "Unlimited Cards",
                                                                              style: Theme.of(context)
                                                                                  .textTheme
                                                                                  .labelSmall,
                                                                            ),
                                                                          )
                                                                        ],
                                                                      ),
                                                                      Column(
                                                                        children: [
                                                                          CircleAvatar(
                                                                            radius: 30,
                                                                            backgroundColor: Colors.white,
                                                                            child: Center(
                                                                              child: Image.asset(
                                                                                "assets/images/userGroup.png",
                                                                                height: 27,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                          Padding(
                                                                            padding: EdgeInsets.only(top: 10),
                                                                            child: Text(
                                                                              "Unlimited Meets",
                                                                              style: Theme.of(context)
                                                                                  .textTheme
                                                                                  .labelSmall,
                                                                            ),
                                                                          )
                                                                        ],
                                                                      ),
                                                                    ],
                                                                  )),
                                                              Padding(
                                                                  padding:
                                                                      EdgeInsets.only(left: 25, right: 25, top: 20),
                                                                  child: Row(
                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                    children: [
                                                                      Column(
                                                                        children: [
                                                                          Padding(
                                                                            padding: const EdgeInsets.only(right: 15),
                                                                            child: CircleAvatar(
                                                                              radius: 30,
                                                                              backgroundColor: Colors.white,
                                                                              child: Center(
                                                                                child: Image.asset(
                                                                                  "assets/images/community.png",
                                                                                  height: 27,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ),
                                                                          Padding(
                                                                            padding: EdgeInsets.only(top: 10),
                                                                            child: Text(
                                                                              "Unlimited Matches",
                                                                              style: Theme.of(context)
                                                                                  .textTheme
                                                                                  .labelSmall,
                                                                            ),
                                                                          )
                                                                        ],
                                                                      ),
                                                                      Column(
                                                                        children: [
                                                                          CircleAvatar(
                                                                            radius: 30,
                                                                            backgroundColor: Colors.white,
                                                                            child: Center(
                                                                              child: Image.asset(
                                                                                "assets/images/chatImage.png",
                                                                                height: 27,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                          Padding(
                                                                            padding: EdgeInsets.only(top: 10),
                                                                            child: Text(
                                                                              "Unlimited Chats",
                                                                              style: Theme.of(context)
                                                                                  .textTheme
                                                                                  .labelSmall,
                                                                            ),
                                                                          )
                                                                        ],
                                                                      ),
                                                                    ],
                                                                  )),
                                                            ],
                                                          ),
                                                        ),
                                                        Padding(
                                                            padding: const EdgeInsets.only(bottom: 10),
                                                            child: Column(
                                                              children: [
                                                                SubscriptionButton(
                                                                  width: Get.width - 80,
                                                                  onUpgradePressed: () {
                                                                    Get.find<InAppPurchaseController>()
                                                                        .requestSubscription();
                                                                  },
                                                                ),
                                                                Padding(
                                                                  padding: EdgeInsets.only(top: 08),
                                                                  child: GestureDetector(
                                                                    onTap: () {
                                                                      Get.find<InAppPurchaseController>()
                                                                          .openRedeemCodeSheet();
                                                                    },
                                                                    child: Text(
                                                                      "I have a promo code that I’d like to use",
                                                                      style: Theme.of(context).textTheme.bodySmall,
                                                                    ),
                                                                  ),
                                                                )
                                                              ],
                                                            ))
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Positioned(
                                                top: 18,
                                                right: 13,
                                                child: InkWell(
                                                  onTap: () {
                                                    homeController.currentSwipePageIndexForTodayOnne = 0;
                                                    homeController.currentCardStepForTodayOnne = 0;
                                                    homeController.update();
                                                  },
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Container(
                                                      width: 34,
                                                      height: 34,
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        gradient: global.getCommonGradient(),
                                                        color: global.getCommonGradient() == null
                                                            ? Theme.of(context).primaryColor
                                                            : null,
                                                      ),
                                                      child: Center(
                                                        child: Icon(
                                                          Icons.close,
                                                          color: Colors.white,
                                                          size: 20,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          );
                              }),
                              Expanded(
                                // padding: EdgeInsets.only(top: 0),
                                child: GetBuilder<HomeController>(builder: (c) {
                                  return Container(
                                    // color: Colors.green,
                                    child: Center(
                                      child: Text(
                                        homeController.onneNow?.insightsList?.isNotEmpty ?? false
                                            ? ((homeController.isOnneNowLoaded &&
                                                        homeController.currentSwipePageIndexForTodayOnne <
                                                            (homeController.onneNow?.insightsList!.length)!.toInt()) &&
                                                    homeController.currentCardStepForTodayOnne == 0)
                                                ? "${homeController.currentSwipePageIndexForTodayOnne + 1} of ${homeController.onneNow?.insightsList!.length} cards"
                                                : ""
                                            : "",
                                        style: TextStyle(color: const Color(0xFFC9E9E7).withOpacity(0.7), fontSize: 13),
                                      ),
                                    ),
                                  );
                                }),
                              )
                            ],
                          ),
                        ),

                        Column(
                          //
                          // mainAxisAlignment: MainAxisAlignment.center,
                          // crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GetBuilder<HomeController>(builder: (c) {
                              return homeController.currentCardStep == 0
                                  ? Container(
                                      height: Get.height * 0.52,
                                      width: Get.width,
                                      margin: EdgeInsets.only(
                                          left: global.commonPadding + 10, right: global.commonPadding + 10, top: 80),
                                      clipBehavior: Clip.none,
                                      // decoration: BoxDecoration(color: Color(0xFFC9E9E7)),
                                      child: GetBuilder<HomeController>(builder: (c) {
                                        return homeController.isAboutMeLoaded
                                            ? homeController.aboutMeInsights!.insightsList?.isNotEmpty ?? false
                                                ? Stack(
                                                    clipBehavior: Clip.none,
                                                    children: [
                                                      AppinioSwiper(
                                                        onEnd: () {
                                                          print("OnEnd Called");
                                                          homeController.currentCardStep = 1;
                                                          homeController.update();
                                                        },
                                                        backgroundCardOffset: const Offset(0, -35),
                                                        backgroundCardCount: 2,
                                                        allowUnSwipe: true,
                                                        controller: controller,
                                                        allowUnlimitedUnSwipe: true,
                                                        initialIndex: 0,
                                                        // swipeOptions:
                                                        //     const SwipeOptions
                                                        //         .only(
                                                        //         up: false,
                                                        //         right: true,
                                                        //         down: false,
                                                        //         left: true),
                                                        swipeOptions: SwipeOptions.only(
                                                          up: false,
                                                          right: (homeController.aboutMeInsights
                                                                          ?.isAboutMeOnneRecordFinished ==
                                                                      true &&
                                                                  (homeController.currentSwipePageIndex ==
                                                                      (homeController.aboutMeInsights?.insightsList
                                                                                  ?.length ??
                                                                              0) -
                                                                          1))
                                                              ? false
                                                              : true,
                                                          down: false,
                                                          left: (homeController.aboutMeInsights
                                                                          ?.isAboutMeOnneRecordFinished ==
                                                                      true &&
                                                                  (homeController.currentSwipePageIndex ==
                                                                      (homeController.aboutMeInsights?.insightsList
                                                                                  ?.length ??
                                                                              0) -
                                                                          1))
                                                              ? false
                                                              : true,
                                                        ),
                                                        invertAngleOnBottomDrag: true,
                                                        onSwipeEnd: (previousIndex, targetIndex, activity) async {
                                                          homeController.currentSwipePageIndex = targetIndex;
                                                          setState(() {});
                                                          if (targetIndex >=
                                                                  homeController.aboutMeInsights!.insightsList!.length /
                                                                      2 &&
                                                              !homeController.isLoadingMoreAboutMe &&
                                                              global.user!.isPremiumUser!) {
                                                            homeController.isLoadingMoreAboutMe = true;
                                                            homeController.pageNumberForOnneMe++;
                                                            await homeController.aboutMe(isHideLoader: true);
                                                            homeController.isLoadingMoreAboutMe = false;
                                                            aboutMeScreenshotController.clear();
                                                            if (homeController.aboutMeInsights != null &&
                                                                homeController.aboutMeInsights!.insightsList != null) {
                                                              for (int i = 0;
                                                                  i <
                                                                      homeController
                                                                          .aboutMeInsights!.insightsList!.length;
                                                                  i++) {
                                                                var i = new ScreenshotController();
                                                                aboutMeScreenshotController.add(i);
                                                              }
                                                            }
                                                          }
                                                        },
                                                        cardBuilder: (BuildContext context, int index) {
                                                          return Stack(
                                                            alignment: Alignment.centerRight,
                                                            clipBehavior: Clip.none,
                                                            children: [
                                                              Screenshot(
                                                                key: UniqueKey(),
                                                                controller: aboutMeScreenshotController
                                                                        .asMap()
                                                                        .containsKey(index)
                                                                    ? aboutMeScreenshotController[index]
                                                                    : ScreenshotController(),
                                                                child: CustomPaint(
                                                                  painter: RPSCustomPainter(
                                                                    color: homeController.currentSwipePageIndex == index
                                                                        ? theme.getAppinioFirstBGColor()
                                                                        : index ==
                                                                                homeController.currentSwipePageIndex + 1
                                                                            ? theme.getAppinioSeconBGColor()
                                                                            : theme.getAppinioThirdBGColor(),
                                                                  ),
                                                                  child: Container(
                                                                    width: Get.width,
                                                                    padding: const EdgeInsets.all(20),
                                                                    child: Column(
                                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                                      children: [
                                                                        Padding(
                                                                          padding: const EdgeInsets.only(),
                                                                          child: Stack(
                                                                            alignment: Alignment.centerRight,
                                                                            children: [
                                                                              Row(
                                                                                crossAxisAlignment:
                                                                                    CrossAxisAlignment.start,
                                                                                children: [
                                                                                  Container(
                                                                                      padding:
                                                                                          const EdgeInsets.all(0.7),
                                                                                      decoration: BoxDecoration(
                                                                                          border: Border.all(
                                                                                              color: colorController
                                                                                                          .selectedColor ==
                                                                                                      "Green"
                                                                                                  ? const Color(
                                                                                                      0xFF6692AF)
                                                                                                  : const Color(
                                                                                                      0xFF6692AF)),
                                                                                          shape: BoxShape.circle),
                                                                                      height: 50,
                                                                                      width: 50,
                                                                                      child: Center(
                                                                                        child: (Get.find<ProfileController>()
                                                                                                        .myUserProfileDetail
                                                                                                        .profilePictureUrl !=
                                                                                                    "" &&
                                                                                                Get.find<ProfileController>()
                                                                                                        .myUserProfileDetail
                                                                                                        .profilePictureUrl !=
                                                                                                    null)
                                                                                            ? ClipRRect(
                                                                                                borderRadius:
                                                                                                    BorderRadius
                                                                                                        .circular(50),
                                                                                                child:
                                                                                                    CachedNetworkImage(
                                                                                                  height: null,
                                                                                                  imageUrl: Get.find<
                                                                                                          ProfileController>()
                                                                                                      .myUserProfileDetail
                                                                                                      .profilePictureUrl!,
                                                                                                  progressIndicatorBuilder:
                                                                                                      (context, url,
                                                                                                              downloadProgress) =>
                                                                                                          Padding(
                                                                                                    padding:
                                                                                                        const EdgeInsets
                                                                                                            .all(8.0),
                                                                                                    child: Center(
                                                                                                        child: CircularProgressIndicator(
                                                                                                            value: downloadProgress
                                                                                                                .progress)),
                                                                                                  ),
                                                                                                  errorWidget: (context,
                                                                                                          url, error) =>
                                                                                                      const Icon(
                                                                                                          Icons.error),
                                                                                                ),
                                                                                              )
                                                                                            : global
                                                                                                .getDefaultUserImage(),
                                                                                      )),
                                                                                  Padding(
                                                                                    padding:
                                                                                        const EdgeInsets.only(left: 15),
                                                                                    child: Column(
                                                                                      crossAxisAlignment:
                                                                                          CrossAxisAlignment.start,
                                                                                      children: [
                                                                                        Text("${global.user!.name}",
                                                                                            style: Theme.of(context)
                                                                                                .primaryTextTheme
                                                                                                .titleMedium!
                                                                                                .copyWith(
                                                                                                    color: theme
                                                                                                        .secondaryBlueColor)),
                                                                                        Padding(
                                                                                          padding:
                                                                                              const EdgeInsets.only(
                                                                                                  top: 0),
                                                                                          child: Text(
                                                                                            global.getDateFormat(global
                                                                                                .user!.dateOfBirth!),
                                                                                            style: Theme.of(context)
                                                                                                .primaryTextTheme
                                                                                                .displaySmall,
                                                                                          ),
                                                                                        )
                                                                                      ],
                                                                                    ),
                                                                                  )
                                                                                ],
                                                                              ),
                                                                              GestureDetector(
                                                                                onTap: () {
                                                                                  final RenderBox? box = context
                                                                                      .findRenderObject() as RenderBox?;
                                                                                  final Rect? position =
                                                                                      box?.localToGlobal(Offset.zero) !=
                                                                                              null
                                                                                          ? Rect.fromPoints(
                                                                                              box!.localToGlobal(
                                                                                                  Offset.zero),
                                                                                              box.localToGlobal(box.size
                                                                                                  .bottomRight(
                                                                                                      Offset.zero)),
                                                                                            )
                                                                                          : null;
                                                                                  // homeController.shareHomeOnne(homeController.aboutMeInsights!.insightsList![index].screenshotController!);
                                                                                  homeController.shareHomeOnne(
                                                                                      aboutMeScreenshotController[
                                                                                          index],
                                                                                      sharePositionOrigin: position);
                                                                                },
                                                                                child: CircleAvatar(
                                                                                  radius: 20,
                                                                                  backgroundColor:
                                                                                      Colors.white.withOpacity(0.2),
                                                                                  child: Center(
                                                                                    child: Image.asset(
                                                                                      "assets/images/upload.png",
                                                                                      height: 20,
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              )
                                                                            ],
                                                                          ),
                                                                        ),
                                                                        Container(
                                                                          // color: Colors.red,
                                                                          constraints: BoxConstraints(
                                                                              maxHeight: Get.height * 0.32),
                                                                          margin: EdgeInsets.only(
                                                                              top: 0,
                                                                              left: global.commonPadding + 15,
                                                                              right: global.commonPadding + 15,
                                                                              bottom: 30),
                                                                          child: Text(
                                                                            "${homeController.aboutMeInsights!.insightsList![index].text}",
                                                                            textAlign: TextAlign.center,
                                                                            style: Theme.of(context)
                                                                                .primaryTextTheme
                                                                                .bodyMedium,
                                                                            // overflow: TextOverflow.ellipsis,
                                                                          ),
                                                                        ),
                                                                        Padding(
                                                                          padding: const EdgeInsets.only(bottom: 15),
                                                                          child: RichText(
                                                                            text: TextSpan(
                                                                              text: "Prepared with ",
                                                                              style: Theme.of(context)
                                                                                  .primaryTextTheme
                                                                                  .displaySmall!
                                                                                  .copyWith(
                                                                                    color: const Color(0xFF201913)
                                                                                        .withOpacity(0.5),
                                                                                    fontSize: 10.8,
                                                                                  ),
                                                                              children: [
                                                                                TextSpan(
                                                                                  text: "🖤",
                                                                                  style: Theme.of(context)
                                                                                      .primaryTextTheme
                                                                                      .displaySmall!
                                                                                      .copyWith(
                                                                                          color:
                                                                                              const Color(0xFF201913),
                                                                                          fontSize: 10.8),
                                                                                ),
                                                                                TextSpan(
                                                                                  text: " by Onne",
                                                                                  style: Theme.of(context)
                                                                                      .primaryTextTheme
                                                                                      .displaySmall!
                                                                                      .copyWith(
                                                                                          color: const Color(0xFF201913)
                                                                                              .withOpacity(0.5),
                                                                                          fontSize: 10.8),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                        )
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          );
                                                        },
                                                        cardCount: global.user!.isPremiumUser! == false
                                                            ? homeController.aboutMeInsights!.insightsList!.length >= 10
                                                                ? 10
                                                                : homeController.aboutMeInsights!.insightsList!.length
                                                            : homeController.aboutMeInsights!.insightsList!.length,
                                                      ),

                                                      // Fixed position left button (half outside card)
                                                      (homeController.currentSwipePageIndex != 0)
                                                          ? Positioned(
                                                              left: -20,
                                                              top: 0,
                                                              bottom: 0,
                                                              child: Center(
                                                                child: InkWell(
                                                                  onTap: () async {
                                                                    controller.unswipe();
                                                                  },
                                                                  child: Container(
                                                                    decoration: BoxDecoration(
                                                                      shape: BoxShape.circle,
                                                                      boxShadow: [
                                                                        BoxShadow(
                                                                          color: Colors.black.withOpacity(0.12),
                                                                          spreadRadius: 3.5,
                                                                          blurRadius: 5,
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    child: CircleAvatar(
                                                                      backgroundColor: Colors.white,
                                                                      radius: 25,
                                                                      child: Center(
                                                                        child: Icon(
                                                                          Icons.arrow_back_rounded,
                                                                          color: theme.secondaryBlueColor,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            )
                                                          : const SizedBox(),

                                                      // Fixed position right button (half outside card)
                                                      // Show right arrow button if either:
                                                      // 1. User is on last card AND either:
                                                      //    - There are more insights to load OR
                                                      //    - The record is not finished OR
                                                      //    - User is not premium
                                                      // 2. User is not on last card AND either:
                                                      //    - User is premium OR
                                                      //    - User has seen less than 5 cards
                                                      ((homeController.currentSwipePageIndex ==
                                                                      (homeController.aboutMeInsights?.insightsList
                                                                                  ?.length ??
                                                                              0) -
                                                                          1) &&
                                                                  (((homeController.aboutMeInsights?.insightsList
                                                                                  ?.length !=
                                                                              homeController.currentSwipePageIndex +
                                                                                  1) ||
                                                                          (homeController.aboutMeInsights
                                                                                  ?.isAboutMeOnneRecordFinished ==
                                                                              false)) ||
                                                                      (global.user!.isPremiumUser! == false))) ||
                                                              (homeController.currentSwipePageIndex <
                                                                      (homeController.aboutMeInsights?.insightsList
                                                                                  ?.length ??
                                                                              0) -
                                                                          1 &&
                                                                  !(global.user!.isPremiumUser! == false &&
                                                                      homeController.currentSwipePageIndex >= 4))
                                                          ? Positioned(
                                                              right: -20,
                                                              top: 0,
                                                              bottom: 0,
                                                              child: Center(
                                                                child: InkWell(
                                                                  onTap: () async {
                                                                    homeController.currentSwipePageIndex++;
                                                                    controller.swipeLeft();
                                                                  },
                                                                  child: Container(
                                                                    decoration: BoxDecoration(
                                                                      shape: BoxShape.circle,
                                                                      boxShadow: [
                                                                        BoxShadow(
                                                                          color: Colors.black.withOpacity(0.12),
                                                                          spreadRadius: 3.5,
                                                                          blurRadius: 5,
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    child: CircleAvatar(
                                                                      backgroundColor: Colors.white,
                                                                      radius: 25,
                                                                      child: Center(
                                                                        child: Icon(
                                                                          Icons.arrow_forward_sharp,
                                                                          color: theme.secondaryBlueColor,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            )
                                                          : const SizedBox(),
                                                    ],
                                                  )
                                                : AppinioSwiper(
                                                    backgroundCardOffset: const Offset(0, -35),
                                                    backgroundCardCount: 2,
                                                    allowUnSwipe: true,
                                                    initialIndex: 0,
                                                    swipeOptions: const SwipeOptions.only(
                                                        up: false, right: false, down: false, left: false),
                                                    cardBuilder: (BuildContext context, int index) {
                                                      return CustomPaint(
                                                        painter: RPSCustomPainter(
                                                            color: homeController.currentSwipePageIndexForTodayOnne ==
                                                                    index
                                                                ? theme.getAppinioFirstBGColor()
                                                                : index ==
                                                                        homeController
                                                                                .currentSwipePageIndexForTodayOnne +
                                                                            1
                                                                    ? theme.getAppinioSeconBGColor()
                                                                    : theme.getAppinioThirdBGColor()),
                                                        child: Container(
                                                            width: Get.width,
                                                            padding: const EdgeInsets.all(20),
                                                            decoration: const BoxDecoration(),
                                                            child: Column(
                                                              mainAxisAlignment: MainAxisAlignment.center,
                                                              children: [
                                                                Image.asset(
                                                                  colorController.isDarkMode!
                                                                      ? "assets/images/homeWhite.png"
                                                                      : "assets/images/homeBlack.png",
                                                                  height: 70,
                                                                  color: Colors.black54,
                                                                ),
                                                                const SizedBox(height: 10),
                                                                Text(
                                                                  "No data found.",
                                                                  style: TextStyle(color: Colors.black),
                                                                ),
                                                              ],
                                                            )),
                                                      );
                                                    },
                                                    cardCount: 5,
                                                  )
                                            : AppinioSwiper(
                                                backgroundCardOffset: const Offset(0, -35),
                                                backgroundCardCount: 2,
                                                allowUnSwipe: true,
                                                initialIndex: 0,
                                                swipeOptions: const SwipeOptions.only(
                                                    up: false, right: false, down: false, left: false),
                                                cardBuilder: (BuildContext context, int index) {
                                                  return CustomPaint(
                                                    painter: RPSCustomPainter(
                                                        color: homeController.currentSwipePageIndex == index
                                                            ? theme.getAppinioFirstBGColor()
                                                            : index == homeController.currentSwipePageIndex + 1
                                                                ? theme.getAppinioSeconBGColor()
                                                                : theme.getAppinioThirdBGColor()),
                                                    child: Container(
                                                        width: Get.width,
                                                        padding: const EdgeInsets.all(20),
                                                        decoration: const BoxDecoration(),
                                                        child: Center(child: CircularProgressIndicator())),
                                                  );
                                                },
                                                cardCount: 5,
                                              );
                                      }),
                                    )
                                  : homeController.currentCardStep == 1
                                      ? Stack(
                                          children: [
                                            Container(
                                              margin: const EdgeInsets.only(left: 20, right: 20, top: 30),
                                              height: Get.height * 0.6,
                                              width: Get.width,
                                              padding: EdgeInsets.only(left: 50, right: 50),
                                              decoration: BoxDecoration(
                                                  image: DecorationImage(
                                                      image: AssetImage(colorController.selectedColor == "Green"
                                                          ? 'assets/images/gradientGreenBG.png'
                                                          : "assets/images/gredientOrangeBG.png"),
                                                      fit: BoxFit.fill),
                                                  color: const Color(0xFFC9E9E7).withOpacity(0.99),
                                                  borderRadius: BorderRadius.circular(25)),
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    "We have lots more astrology insights for you.",
                                                    style: Theme.of(context).primaryTextTheme.bodyLarge,
                                                    textAlign: TextAlign.center,
                                                  ),
                                                  PrimaryButton(
                                                    voidCallback: () async {
                                                      // homeController.currentCardStep = 2;
                                                      // homeController.update();
                                                      if (global.user!.isPremiumUser!) {
                                                        // global.showOnlyLoaderDialog(
                                                        //     context);
                                                        int tempIndex =
                                                            homeController.aboutMeInsights?.insightsList?.length ?? 0;
                                                        homeController.currentCardStep = 0;
                                                        homeController.update();
                                                        // Future.delayed(Duration(seconds: 2)).then(
                                                        //   (value) async {
                                                        //   },
                                                        // );
                                                        homeController.pageNumberForOnneMe++;
                                                        homeController.aboutMeApiCallCount++;
                                                        await homeController.aboutMe();
                                                        if ((homeController
                                                                    .aboutMeInsights?.isAboutMeOnneRecordFinished ??
                                                                false) &&
                                                            tempIndex ==
                                                                homeController.aboutMeInsights?.insightsList?.length) {
                                                          homeController.currentSwipePageIndex = tempIndex - 1;
                                                          Future.delayed(Duration(seconds: 1)).then(
                                                            (value) async {
                                                              for (var i = 0; i < tempIndex - 1; i++) {
                                                                await controller.swipeLeft();
                                                              }
                                                              // global.hideLoader();
                                                              homeController.update();
                                                            },
                                                          );
                                                          global.showSnackBar(Text("No more data available"), false);
                                                        } else {
                                                          homeController.currentSwipePageIndex = tempIndex;
                                                          Future.delayed(Duration(seconds: 1)).then(
                                                            (value) async {
                                                              for (var i = 0; i < tempIndex; i++) {
                                                                await controller.swipeLeft();
                                                              }
                                                              // global.hideLoader();
                                                              homeController.update();
                                                            },
                                                          );
                                                        }

                                                        // controller.swipeDefault();
                                                        homeController.update();
                                                        aboutMeScreenshotController.clear();
                                                        for (int i = 0;
                                                            i < homeController.aboutMeInsights!.insightsList!.length;
                                                            i++) {
                                                          var i = new ScreenshotController();
                                                          aboutMeScreenshotController.add(i);
                                                        }
                                                      } else {
                                                        homeController.currentCardStep = 2;
                                                        homeController.update();
                                                      }
                                                    },
                                                    width: Get.width - 190,
                                                    margine: EdgeInsets.only(top: 15),
                                                    text: "Load more cards",
                                                  )
                                                ],
                                              ),
                                            ),
                                            Positioned(
                                              top: 18,
                                              right: 13,
                                              child: InkWell(
                                                onTap: () {
                                                  homeController.currentSwipePageIndex = 0;
                                                  homeController.currentCardStep = 0;
                                                  homeController.update();
                                                },
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Container(
                                                    width: 34,
                                                    height: 34,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      gradient: global.getCommonGradient(),
                                                      color: global.getCommonGradient() == null
                                                          ? Theme.of(context).primaryColor
                                                          : null,
                                                    ),
                                                    child: Center(
                                                      child: Icon(
                                                        Icons.close,
                                                        color: Colors.white,
                                                        size: 20,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        )
                                      : Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            Container(
                                              margin: const EdgeInsets.only(left: 20, right: 20, top: 30),
                                              height: Get.height * 0.6,
                                              width: Get.width,
                                              padding: EdgeInsets.only(left: 25, right: 25, top: 0, bottom: 0),
                                              decoration: BoxDecoration(
                                                  image: DecorationImage(
                                                      image: AssetImage(colorController.selectedColor == "Green"
                                                          ? 'assets/images/gradientGreenBG.png'
                                                          : "assets/images/gredientOrangeBG.png"),
                                                      fit: BoxFit.fill),
                                                  color: const Color(0xFFC9E9E7).withOpacity(0.99),
                                                  borderRadius: BorderRadius.circular(25)),
                                              child: Center(
                                                child: SingleChildScrollView(
                                                  child: Column(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                    children: [
                                                      Padding(
                                                        padding: const EdgeInsets.only(),
                                                        child: Stack(
                                                          alignment: Alignment.centerRight,
                                                          children: [
                                                            Padding(
                                                              padding: const EdgeInsets.only(left: 15),
                                                              child: Column(
                                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                                children: [
                                                                  Text(
                                                                    "Upgrade to premium",
                                                                    style: Theme.of(context).primaryTextTheme.bodyLarge,
                                                                  ),
                                                                  Padding(
                                                                    padding: const EdgeInsets.only(top: 0),
                                                                    child: Text(
                                                                      "Discover deeper connections and cosmic insights, without limits.",
                                                                      style: Theme.of(context)
                                                                          .primaryTextTheme
                                                                          .displaySmall!
                                                                          .copyWith(
                                                                              fontSize: 14,
                                                                              color: theme.secondaryBlueColor
                                                                                  .withOpacity(0.5)),
                                                                      textAlign: ui.TextAlign.center,
                                                                    ),
                                                                  )
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding: const EdgeInsets.only(bottom: 20, top: 50),
                                                        child: Column(
                                                          children: [
                                                            Padding(
                                                                padding: EdgeInsets.only(left: 25, right: 25),
                                                                child: Row(
                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                  children: [
                                                                    Column(
                                                                      children: [
                                                                        CircleAvatar(
                                                                          radius: 30,
                                                                          backgroundColor: Colors.white,
                                                                          child: Center(
                                                                            child: Image.asset(
                                                                              "assets/images/cards.png",
                                                                              height: 27,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        Padding(
                                                                          padding: EdgeInsets.only(top: 10),
                                                                          child: Text("Unlimited Cards",
                                                                              style: Theme.of(context)
                                                                                  .textTheme
                                                                                  .labelSmall),
                                                                        )
                                                                      ],
                                                                    ),
                                                                    Column(
                                                                      children: [
                                                                        CircleAvatar(
                                                                          radius: 30,
                                                                          backgroundColor: Colors.white,
                                                                          child: Center(
                                                                            child: Image.asset(
                                                                              "assets/images/userGroup.png",
                                                                              height: 27,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        Padding(
                                                                          padding: EdgeInsets.only(top: 10),
                                                                          child: Text(
                                                                            "Unlimited Meets",
                                                                            style:
                                                                                Theme.of(context).textTheme.labelSmall,
                                                                          ),
                                                                        )
                                                                      ],
                                                                    ),
                                                                  ],
                                                                )),
                                                            Padding(
                                                                padding: EdgeInsets.only(left: 25, right: 25, top: 20),
                                                                child: Row(
                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                  children: [
                                                                    Column(
                                                                      children: [
                                                                        Padding(
                                                                          padding: const EdgeInsets.only(right: 15),
                                                                          child: CircleAvatar(
                                                                            radius: 30,
                                                                            backgroundColor: Colors.white,
                                                                            child: Center(
                                                                              child: Image.asset(
                                                                                "assets/images/community.png",
                                                                                height: 27,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        Padding(
                                                                          padding: EdgeInsets.only(top: 10),
                                                                          child: Text(
                                                                            "Unlimited Matches",
                                                                            style:
                                                                                Theme.of(context).textTheme.labelSmall,
                                                                          ),
                                                                        )
                                                                      ],
                                                                    ),
                                                                    Column(
                                                                      children: [
                                                                        CircleAvatar(
                                                                          radius: 30,
                                                                          backgroundColor: Colors.white,
                                                                          child: Center(
                                                                            child: Image.asset(
                                                                              "assets/images/chatImage.png",
                                                                              height: 27,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        Padding(
                                                                          padding: EdgeInsets.only(top: 10),
                                                                          child: Text(
                                                                            "Unlimited Chats",
                                                                            style:
                                                                                Theme.of(context).textTheme.labelSmall,
                                                                          ),
                                                                        )
                                                                      ],
                                                                    ),
                                                                  ],
                                                                )),
                                                          ],
                                                        ),
                                                      ),
                                                      Padding(
                                                          padding: const EdgeInsets.only(bottom: 10),
                                                          child: Column(
                                                            children: [
                                                              SubscriptionButton(
                                                                width: Get.width - 80,
                                                                onUpgradePressed: () {
                                                                  Get.find<InAppPurchaseController>()
                                                                      .requestSubscription();
                                                                },
                                                              ),
                                                              Padding(
                                                                padding: EdgeInsets.only(top: 08),
                                                                child: GestureDetector(
                                                                  onTap: () {
                                                                    Get.find<InAppPurchaseController>()
                                                                        .openRedeemCodeSheet();
                                                                  },
                                                                  child: Text(
                                                                    "I have a promo code that I’d like to use",
                                                                    style: Theme.of(context).textTheme.bodySmall,
                                                                  ),
                                                                ),
                                                              )
                                                            ],
                                                          ))
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              // top: 40,
                                              // left: 30,
                                              top: 18,
                                              right: 13,
                                              child: InkWell(
                                                // The child that doesn't get rebuilt
                                                onTap: () {
                                                  // homeController
                                                  //     .currentSwipePageIndex = 0;
                                                  // homeController
                                                  //     .currentCardStep = 0;
                                                  homeController.currentSwipePageIndex = 0;
                                                  homeController.currentCardStep = 0;
                                                  homeController.update();
                                                },
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    boxShadow: [
                                                      // BoxShadow(
                                                      //   color: Colors.black
                                                      //       .withOpacity(
                                                      //           0.12), // A subtle shadow color
                                                      //   spreadRadius: 3.5,
                                                      //   blurRadius: 5,
                                                      // ),
                                                    ],
                                                  ),
                                                  child: CircleAvatar(
                                                    backgroundColor: Theme.of(context).primaryColor,
                                                    radius: 17,
                                                    child: Center(
                                                      child: Icon(
                                                        Icons.close,
                                                        color: Colors.white,
                                                        size: 20,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                            }),
                            Expanded(
                              // padding: EdgeInsets.only(top: 0),
                              child: GetBuilder<HomeController>(builder: (c) {
                                return Container(
                                  // color: Colors.green,
                                  child: Center(
                                    child: Text(
                                      homeController.aboutMeInsights?.insightsList?.isNotEmpty ?? false
                                          ? ((homeController.isAboutMeLoaded &&
                                                      homeController.aboutMeInsights?.insightsList != null &&
                                                      homeController.currentSwipePageIndex <
                                                          (homeController.aboutMeInsights?.insightsList?.length)!
                                                              .toInt()) &&
                                                  homeController.currentCardStep == 0)
                                              ? "${homeController.currentSwipePageIndex + 1} of ${homeController.aboutMeInsights?.insightsList!.length} cards"
                                              : ""
                                          : "",
                                      style: TextStyle(color: const Color(0xFF92A8B2).withOpacity(0.7), fontSize: 13),
                                    ),
                                  ),
                                );
                              }),
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // BottomNavScreen(0)
              ],
            ),
          ],
        ),
        //     Container(
        //   margin: EdgeInsets.only(bottom: 150),
        //   height: Get.height,
        //   decoration: BoxDecoration(image: DecorationImage(image: AssetImage("assets/images/Untitled (1).png"), fit: BoxFit.cover)),
        //   child: Column(
        //     children: [
        //       Container(
        //         height: 0,
        //         color: Colors.white,
        //         // child: CustomPaint(
        //         //   painter: RPSCustomPainter2(),
        //         // ),
        //       ),
        //       // Expanded(
        //       //     child: Container(
        //       //   color: Colors.transparent,
        //       // )),
        //       // Container(
        //       //   height: 50,
        //       //   color: Colors.white,
        //       //   // child: CustomPaint(
        //       //   //   painter: RPSCustomPainter2(),
        //       //   // ),
        //       // )
        //     ],
        //   ),
        //   // child: Image.asset(
        //   //   "assets/images/Untitled (1).png",
        //   //   fit: BoxFit.cover,

        //   // ),
        // )
      ),
    );
  }
}

class RPSCustomPainter extends CustomPainter {
  RPSCustomPainter({this.color});
  Color? color;
  @override
  void paint(Canvas canvas, Size size) {
    // Layer 1

    Paint paint_fill_0 = Paint()
      ..color = color!
      ..style = PaintingStyle.fill
      ..strokeWidth = size.width * 0.01
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;

    // Path path_0 = Path();
    // path_0.moveTo(size.width * 0.1333333, 0);
    // path_0.quadraticBezierTo(size.width * 0.0083333, size.height * 0.0073171, size.width * 0.0200000, size.height * 0.1268293);
    // path_0.quadraticBezierTo(size.width * 0.0200000, size.height * 0.3109756, size.width * 0.0533333, size.height * 0.8585366);
    // path_0.quadraticBezierTo(size.width * 0.0650000, size.height * 0.9768293, size.width * 0.1666667, size.height * 0.9756098);
    // path_0.cubicTo(size.width * 0.3483333, size.height * 0.9756098, size.width * 0.6516667, size.height * 0.9707317, size.width * 0.8333333, size.height * 0.9707317);
    // path_0.quadraticBezierTo(size.width * 0.9733333, size.height * 0.9719512, size.width * 0.9866667, size.height * 0.8585366);
    // path_0.quadraticBezierTo(size.width * 1.0200000, size.height * 0.3109756, size.width * 1.0200000, size.height * 0.1268293);
    // path_0.quadraticBezierTo(size.width * 1.0400000, size.height * 0.0073171, size.width * 0.8600000, 0);
    // path_0.lineTo(size.width * 0.1333333, 0);
    // path_0.close();

    // canvas.drawPath(path_0, paint_fill_0);
    Path path_0 = Path();
    path_0.moveTo(size.width * 0.0733333, 0);
    path_0.quadraticBezierTo(size.width * -0.0104667, size.height * 0.0068293, 0, size.height * 0.1024390);
    path_0.quadraticBezierTo(
        size.width * 0.0066667, size.height * 0.3036585, size.width * 0.0266667, size.height * 0.9073171);
    path_0.quadraticBezierTo(
        size.width * 0.0292000, size.height * 0.9650732, size.width * 0.1133333, size.height * 0.9756098);
    path_0.cubicTo(size.width * 0.3066667, size.height * 0.9756098, size.width * 0.6933333, size.height * 0.9756098,
        size.width * 0.8866667, size.height * 0.9756098);
    path_0.quadraticBezierTo(
        size.width * 0.9619333, size.height * 0.9650732, size.width * 0.9733333, size.height * 0.9073171);
    path_0.quadraticBezierTo(
        size.width * 1.0033333, size.height * 0.3036585, size.width * 1.0133333, size.height * 0.1024390);
    path_0.quadraticBezierTo(
        size.width * 1.0184667, size.height * 0.0167805, size.width * 0.9266667, size.height * -0.0048780);
    path_0.lineTo(size.width * 0.0733333, 0);
    path_0.close();

    canvas.drawPath(path_0, paint_fill_0);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

class RPSCustomPainter2 extends CustomPainter {
  final ui.Image? image;
  RPSCustomPainter2({this.image});
  @override
  void paint(Canvas canvas, Size size) {
    // Layer 1

    Paint paint_fill_0 = Paint()
      ..color = const Color.fromARGB(255, 255, 255, 255)
      ..style = PaintingStyle.fill
      ..strokeWidth = size.width * 0.01
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;

    Path path_0 = Path();
    path_0.moveTo(size.width * 0.0025000, size.height * 0.3115183);
    path_0.lineTo(size.width * 0.0025000, size.height * 0.9955497);
    path_0.quadraticBezierTo(
        size.width * 0.0300000, size.height * 0.8865445, size.width * 0.1250000, size.height * 0.8702618);
    path_0.cubicTo(size.width * 0.2851000, size.height * 0.8623037, size.width * 0.7077500, size.height * 0.8803665,
        size.width * 0.8703000, size.height * 0.8671728);
    path_0.quadraticBezierTo(size.width * 1.0027500, size.height * 0.8376440, size.width, size.height * 0.7045026);
    path_0.lineTo(size.width * 1.0025500, size.height * 0.0018325);
    path_0.quadraticBezierTo(
        size.width * 0.9787500, size.height * 0.1418325, size.width * 0.8325000, size.height * 0.1413613);
    path_0.cubicTo(size.width * 0.6712500, size.height * 0.1518325, size.width * 0.2812500, size.height * 0.1518325,
        size.width * 0.1250000, size.height * 0.1570681);
    path_0.quadraticBezierTo(
        size.width * 0.0025000, size.height * 0.1767016, size.width * 0.0025000, size.height * 0.3115183);
    path_0.close();

    // canvas.drawPath(path_0, paint_fill_0);

    // canvas.drawPath(path_0, paint_fill_0);

    canvas.drawPath(path_0, paint_fill_0);

    // Layer 1

    Paint paint_stroke_0 = Paint()
      ..color = Colors.transparent
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.01
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;

    canvas.drawPath(path_0, paint_stroke_0);

    if (image != null) {
      canvas.clipPath(path_0);

      paintImage(
        canvas: canvas,
        rect: Rect.fromLTWH(0, 0, size.width, size.height),
        image: image!,
        fit: BoxFit.cover,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

class RPSCustomPainter3 extends CustomPainter {
  RPSCustomPainter3({this.image});
  final ui.Image? image;

  @override
  void paint(Canvas canvas, Size size) {
    // Layer 1

    Paint paint_fill_0 = Paint()
      ..color = const Color.fromARGB(255, 255, 255, 255)
      ..style = PaintingStyle.fill
      ..strokeWidth = size.width * 0.01
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;

    Path path_0 = Path();
    path_0.moveTo(size.width * 0.0025000, size.height * 0.3115183);
    path_0.lineTo(size.width * 0.0025000, size.height * 0.9955497);
    path_0.quadraticBezierTo(
        size.width * 0.0300000, size.height * 0.8865445, size.width * 0.1250000, size.height * 0.8702618);
    path_0.cubicTo(size.width * 0.2851000, size.height * 0.8623037, size.width * 0.7077500, size.height * 0.8803665,
        size.width * 0.8703000, size.height * 0.8671728);
    path_0.quadraticBezierTo(size.width * 1.0027500, size.height * 0.8376440, size.width, size.height * 0.7045026);
    path_0.lineTo(size.width * 1.0025500, size.height * 0.0018325);
    path_0.quadraticBezierTo(
        size.width * 0.9787500, size.height * 0.1418325, size.width * 0.8325000, size.height * 0.1413613);
    path_0.cubicTo(size.width * 0.6712500, size.height * 0.1518325, size.width * 0.2812500, size.height * 0.1518325,
        size.width * 0.1250000, size.height * 0.1570681);
    path_0.quadraticBezierTo(
        size.width * 0.0025000, size.height * 0.1767016, size.width * 0.0025000, size.height * 0.3115183);
    path_0.close();

    canvas.drawPath(path_0, paint_fill_0);

    // Layer 1

    // canvas.drawPath(path_0, paint_stroke_0);
    if (image != null) {
      canvas.clipPath(path_0);

      paintImage(
        canvas: canvas,
        rect: Rect.fromLTWH(0, 0, size.width, size.height),
        image: image!,
        fit: BoxFit.cover,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
