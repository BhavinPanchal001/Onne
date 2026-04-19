import 'dart:math';
import 'dart:ui' as ui;

import 'package:appinio_swiper/appinio_swiper.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/models/compatibility_model.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/home_controller.dart';
import 'package:onneai_app/controllers/inapp_purchase_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/screens/add_match_user_screen.dart';
import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/screens/match_screen.dart';
import 'package:onneai_app/screens/profile_screen.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/subscription_button.dart';
import 'package:badges/badges.dart' as badges;
import 'package:onneai_app/widgets/common_match_user_widget.dart';
import 'package:screenshot/screenshot.dart';

// ignore: must_be_immutable
class CompatibilityScreen extends StatefulWidget {
  final int otherUserFK;
  final String otherUserProfilePic;
  final String otherUserName;

  // CompatibilityScreen({super.key, a, o}) : super(a: a, o: o, r: 'CompatibilityScreen');
  const CompatibilityScreen({
    super.key,
    required this.otherUserFK,
    required this.otherUserName,
    required this.otherUserProfilePic,
  });

  @override
  State<CompatibilityScreen> createState() => _CompatibilityScreenState();
}

class _CompatibilityScreenState extends State<CompatibilityScreen> with SingleTickerProviderStateMixin {
  MatchController matchController = Get.find<MatchController>();

  final AppinioSwiperController controller = AppinioSwiperController();
  List<ScreenshotController> _compatibilityControllers = [];

  Future<void> moreSelectionSheet() async {
    return showModalBottomSheet(
        isScrollControlled: false,
        // constraints: BoxConstraints(maxHeight: 250),
        backgroundColor: Colors.transparent,
        // backgroundColor: colorController.isDarkMode! ? colorController.secondaryBlueColor : Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(70), // Specify the desired radius here
          ),
        ),
        context: context,
        builder: (BuildContext context) {
          return GetBuilder<MatchController>(builder: (C) {
            return StatefulBuilder(
              builder: (context, setState1) {
                return Padding(
                  padding: EdgeInsets.only(left: global.commonPadding, right: global.commonPadding, top: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.only(
                            left: global.commonPadding,
                            right: global.commonPadding,
                            top: 10,
                            bottom: global.commonPadding),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(35),
                            color:
                                colorController.isDarkMode! ? Theme.of(context).primaryColorLight : Color(0xFFFAFAFA)),
                        child: Column(
                          children: [
                            Center(
                              child: Container(
                                width: 70,
                                height: 07,
                                color: theme.getCommonGreyBGColor(),
                              ),
                            ),
                            GestureDetector(
                              onTap: () async {
                                Get.back();
                                // global.showOnlyLoaderDialog(Get.context);
                                // await Get.find<ProfileController>()
                                //     .getGeneralProfileDetail(
                                //         widget.otherUserFK);
                                // global.hideLoader();
                                Get.to(() => ProfileScreen(
                                          isForAnotherUser: true,
                                          name: widget.otherUserName,
                                          userFK: widget.otherUserFK,
                                        ))!
                                    .then(
                                  (value) {
                                    // Get.to(() => CompatibilityScreen(otherUserFK: widget.otherUserFK, otherUserName: widget.otherUserName, otherUserProfilePic: widget.otherUserProfilePic));
                                    // Navigator.of(context).push(MaterialPageRoute(builder: (context) => CompatibilityScreen(otherUserFK: widget.otherUserFK, otherUserName: widget.otherUserName, otherUserProfilePic: widget.otherUserProfilePic)));
                                    // Get.find<BottomNavController>().currentIndex = 1;
                                    Get.find<BottomNavController>().isBottomBgBlack = false;
                                    Get.find<BottomNavController>().update();
                                    if (value != null && value == "Blocked") {
                                      Get.back();
                                    }
                                  },
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 1,
                                      color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                    ),
                                    borderRadius: BorderRadius.circular(15)),
                                padding: EdgeInsets.all(08),
                                margin: EdgeInsets.only(top: 15),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Container(
                                              height: 25,
                                              width: 25,
                                              child: Center(
                                                  child: Image.asset(
                                                "assets/images/profileBlack.png",
                                                color: colorController.isDarkMode! ? Colors.white : null,
                                              ))),
                                          Expanded(
                                            child: Padding(
                                              padding: EdgeInsets.only(left: 15),
                                              child: Text(
                                                "View ${widget.otherUserName}'s profile",
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                    color: colorController.isDarkMode!
                                                        ? Color(0xFFFFFFFF)
                                                        : Color(0xFF000000),
                                                    fontSize: 17),
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(right: 5),
                                      child: Icon(
                                        Icons.keyboard_arrow_right_outlined,
                                        color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                        size: 25,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            matchController.compatibility.isMatch!
                                ? GestureDetector(
                                    onTap: () {
                                      Get.back();
                                      matchController.removeMatch(widget.otherUserFK, widget.otherUserName);
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                          border: Border.all(
                                            width: 1,
                                            color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                          ),
                                          borderRadius: BorderRadius.circular(15)),
                                      padding: EdgeInsets.all(08),
                                      margin: EdgeInsets.only(top: 15),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                  height: 25,
                                                  width: 25,
                                                  child: Center(
                                                      child: Image.asset(
                                                    "assets/images/user-remove-red.png",
                                                    color: colorController.isDarkMode!
                                                        ? Colors.white
                                                        : theme.secondaryBlueColor,
                                                    height: 20,
                                                  ))),
                                              Padding(
                                                padding: EdgeInsets.only(left: 15),
                                                child: Text(
                                                  "Remove match",
                                                  style: TextStyle(
                                                      color: colorController.isDarkMode!
                                                          ? Color(0xFFFFFFFF)
                                                          : Color(0xFF000000),
                                                      fontSize: 17),
                                                ),
                                              )
                                            ],
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(right: 5),
                                            child: Icon(
                                              Icons.keyboard_arrow_right_outlined,
                                              color:
                                                  colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                              size: 25,
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  )
                                : GestureDetector(
                                    onTap: () {
                                      Get.back();
                                      matchController.addMatch(widget.otherUserFK, widget.otherUserName,
                                          isFreshOne: true);
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                          border: Border.all(
                                            width: 1,
                                            color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                          ),
                                          borderRadius: BorderRadius.circular(15)),
                                      padding: EdgeInsets.all(08),
                                      margin: EdgeInsets.only(top: 15),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                  height: 25,
                                                  width: 25,
                                                  child: Center(
                                                      child: Image.asset(
                                                    "assets/images/add-circle-white.png",
                                                    color: colorController.isDarkMode! ? Colors.white : null,
                                                  ))),
                                              Padding(
                                                padding: EdgeInsets.only(left: 15),
                                                child: Text(
                                                  "Add match",
                                                  style: TextStyle(
                                                      color: colorController.isDarkMode!
                                                          ? Color(0xFFFFFFFF)
                                                          : Color(0xFF000000),
                                                      fontSize: 17),
                                                ),
                                              )
                                            ],
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(right: 5),
                                            child: Icon(
                                              Icons.keyboard_arrow_right_outlined,
                                              color:
                                                  colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                              size: 25,
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  )
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Get.back();
                        },
                        child: Container(
                          margin: EdgeInsets.only(top: 10, left: 2, right: 2, bottom: 20),
                          height: 55,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(35), color: Theme.of(context).primaryColorLight),
                          child: Center(
                            child: Text(
                              "Cancel",
                              style: TextStyle(
                                  color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                  fontSize: 17),
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                );
              },
            );
          });
        });
  }

  @override
  void initState() {
    init();

    matchController.currentSwipePageIndex = 0;
    super.initState();
  }

  ui.Image? image;

  init() async {
    matchController.isCompatibilityLoaded = false;
    // matchController.update();
    const keyName = 'assets/images/Pattern.png';
    final data = (await rootBundle.load(keyName));
    final bytes = data.buffer.asUint8List();
    image = await decodeImageFromList(bytes);
    image;
    setState(() {});
    matchController.pageNumberForCompatibility = 1;
    matchController.currentCardStep = 0;
    matchController.compatibility = Compatibility();
    await matchController.getCompatibility(widget.otherUserFK);
    for (int i = 0; i < matchController.compatibility.insightsList!.length; i++) {
      var i = new ScreenshotController();
      _compatibilityControllers.add(i);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (didpop) {
        if (colorController.isDarkMode!) {
          Get.find<BottomNavController>().isBottomBgBlack = false;
          Get.find<BottomNavController>().update();
        } else {
          Get.find<BottomNavController>().isBottomBgBlack = true;
          Get.find<BottomNavController>().update();
        }
      },
      child: Scaffold(
        backgroundColor: theme.secondaryBlueColor,
        appBar: AppBar(
          toolbarHeight: 70,
          backgroundColor: colorController.isDarkMode! ? theme.secondaryBlueColor.withOpacity(1) : null,
          elevation: 0,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.transparent,
          title: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: const Text("ONNE MATCH"),
          ),
          centerTitle: true,
          leadingWidth: 70,
          leading: Padding(
            padding: EdgeInsets.only(left: 30, top: 10),
            child: GestureDetector(
              onTap: () {
                // Get.to(() => MatchScreen());
                Get.back();
                if (colorController.isDarkMode!) {
                  Get.find<BottomNavController>().isBottomBgBlack = false;
                  Get.find<BottomNavController>().update();
                } else {
                  Get.find<BottomNavController>().isBottomBgBlack = true;
                  Get.find<BottomNavController>().update();
                }
              },
              child: CircleAvatar(
                backgroundColor: colorController.isDarkMode! ? Color(0xFF16163C) : const Color(0xFFFAFAFA),
                // radius: 50,
                child: Center(
                  child: Image.asset(
                    colorController.isDarkMode!
                        ? "assets/images/arrowLeftWhite.png"
                        : "assets/images/arrowLeftBlack.png",
                    height: colorController.isDarkMode! ? 25 : 25,
                  ),
                ),
              ),
            ),
          ),
          actions: [
            GetBuilder<MatchController>(builder: (c) {
              return matchController.isCompatibilityLoaded
                  ? GestureDetector(
                      onTap: () {
                        moreSelectionSheet();
                      },
                      child: Container(
                        // color: Colors.red,
                        margin: EdgeInsets.only(right: 30, top: 10),
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: colorController.isDarkMode! ? Color(0xFF16163C) : const Color(0xFFFAFAFA),
                          child: Padding(
                            padding: const EdgeInsets.only(right: 0),
                            child: Center(
                              child: Image.asset(
                                colorController.isDarkMode!
                                    ? "assets/images/moreWhite.png"
                                    : "assets/images/moreBlack.png",
                                height: 22,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox();
            })
          ],
        ),
        // backgroundColor: Colors.red,
        body: GetBuilder<ColorController>(builder: (c) {
          return Stack(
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
                      child: Column(
                        // mainAxisAlignment: MainAxisAlignment.center,
                        // crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GetBuilder<MatchController>(builder: (c) {
                            return matchController.currentCardStep == 0
                                ? Container(
                                    height: Get.height * 0.6,
                                    width: Get.width,
                                    margin: EdgeInsets.only(
                                        left: global.commonPadding, right: global.commonPadding, top: 80),
                                    clipBehavior: Clip.none,
                                    // decoration: BoxDecoration(color: Color(0xFFC9E9E7)),
                                    child: GetBuilder<MatchController>(builder: (c) {
                                      return matchController.isCompatibilityLoaded
                                          ? matchController.compatibility.insightsList?.isNotEmpty ?? false
                                              ? Stack(
                                                  clipBehavior: Clip.none,
                                                  children: [
                                                    AppinioSwiper(
                                                      onEnd: () {
                                                        print("OnEnd Called");
                                                        matchController.currentCardStep = 1;
                                                        matchController.update();
                                                      },
                                                      backgroundCardOffset: const Offset(0, -35),
                                                      backgroundCardCount: 2,
                                                      allowUnSwipe: true,
                                                      controller: controller,
                                                      allowUnlimitedUnSwipe: true,
                                                      initialIndex: 0,
                                                      swipeOptions: SwipeOptions.only(
                                                        up: false,
                                                        right: (matchController
                                                                        .compatibility.isCompatibilityRecordFinished ==
                                                                    true &&
                                                                (matchController.currentSwipePageIndex ==
                                                                    (matchController
                                                                                .compatibility.insightsList?.length ??
                                                                            0) -
                                                                        1))
                                                            ? false
                                                            : true,
                                                        down: false,
                                                        left: (matchController
                                                                        .compatibility.isCompatibilityRecordFinished ==
                                                                    true &&
                                                                (matchController.currentSwipePageIndex ==
                                                                    (matchController
                                                                                .compatibility.insightsList?.length ??
                                                                            0) -
                                                                        1))
                                                            ? false
                                                            : true,
                                                      ),
                                                      invertAngleOnBottomDrag: true,
                                                      onSwipeEnd: (previousIndex, targetIndex, activity) async {
                                                        matchController.currentSwipePageIndex = targetIndex;
                                                        setState(() {});
                                                        // Lazy loading: Load more data when user is near the end
                                                        if (targetIndex >=
                                                                matchController.compatibility!.insightsList!.length /
                                                                    2 &&
                                                            !matchController.isLoadingMoreCompatibility &&
                                                            global.user!.isPremiumUser!) {
                                                          matchController.isLoadingMoreCompatibility = true;
                                                          matchController.pageNumberForCompatibility++;
                                                          // matchController
                                                          //     .compatibilityApiCallCount++;
                                                          await matchController.getCompatibility(widget.otherUserFK,
                                                              isHideLoader: true);
                                                          matchController.update();
                                                          _compatibilityControllers.clear();
                                                          for (int i = 0;
                                                              i < matchController.compatibility.insightsList!.length;
                                                              i++) {
                                                            var i = new ScreenshotController();
                                                            _compatibilityControllers.add(i);
                                                          }
                                                          matchController.isLoadingMoreCompatibility = false;
                                                        }
                                                      },
                                                      cardBuilder: (BuildContext context, int index) {
                                                        // // Add bounds checking to prevent RangeError
                                                        // if (index >=
                                                        //         matchController.compatibility.insightsList!.length ||
                                                        //     index >= _compatibilityControllers.length) {
                                                        //   return Container(); // Return empty container for invalid indices
                                                        // }
                                                        return Stack(
                                                          alignment: Alignment.centerRight,
                                                          clipBehavior: Clip.none,
                                                          children: [
                                                            Screenshot(
                                                              key: UniqueKey(),
                                                              controller:
                                                                  _compatibilityControllers!.asMap().containsKey(index)
                                                                      ? _compatibilityControllers[index]
                                                                      : ScreenshotController(),
                                                              child: Container(
                                                                width: Get.width,
                                                                padding: const EdgeInsets.all(20),
                                                                decoration: BoxDecoration(
                                                                    // image: DecorationImage(image: AssetImage('assets/images/gradientGreenBG.png'), fit: BoxFit.fill),
                                                                    image: matchController.currentSwipePageIndex ==
                                                                            index
                                                                        ? DecorationImage(
                                                                            image: AssetImage(colorController
                                                                                        .selectedColor ==
                                                                                    "Green"
                                                                                ? 'assets/images/gradientGreenBG.png'
                                                                                : "assets/images/gredientOrangeBG.png"),
                                                                            fit: BoxFit.fill)
                                                                        : null,
                                                                    color: matchController.currentSwipePageIndex ==
                                                                            index
                                                                        ? null
                                                                        : index ==
                                                                                matchController.currentSwipePageIndex +
                                                                                    1
                                                                            ? theme.getAppinioSeconBGColor()
                                                                            : theme.getAppinioThirdBGColor(),
                                                                    borderRadius: BorderRadius.circular(25)),
                                                                child: Column(
                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                                  children: [
                                                                    Padding(
                                                                      padding: const EdgeInsets.only(),
                                                                      child: Stack(
                                                                        alignment: Alignment.topRight,
                                                                        clipBehavior: Clip.none,
                                                                        children: [
                                                                          Center(
                                                                            child: GestureDetector(
                                                                              onTap: () async {
                                                                                // global.showOnlyLoaderDialog(Get.context);
                                                                                // await Get.find<ProfileController>().getGeneralProfileDetail(widget.otherUserFK);
                                                                                // global.hideLoader();
                                                                                // Get.to(() => ProfileScreen(
                                                                                //           isForAnotherUser: true,
                                                                                //           name: widget.otherUserName,
                                                                                //           userFK: widget.otherUserFK,
                                                                                //         ))!
                                                                                //     .then(
                                                                                //   (value) {
                                                                                //     Get.find<BottomNavController>().isBottomBgBlack = false;
                                                                                //     Get.find<BottomNavController>().update();
                                                                                //   },
                                                                                // );
                                                                              },
                                                                              child: CommonMatchUserWidget(
                                                                                backgroundColor:
                                                                                    Color(0xFFFFFFFF).withOpacity(0.24),
                                                                                percentageBackgroundColor:
                                                                                    Color(0xFFFFFFFF).withOpacity(0.8),
                                                                                borderColor: Colors.white,
                                                                                radius: 40,
                                                                                otherUserImageUrl:
                                                                                    widget.otherUserProfilePic,
                                                                                percentage: matchController
                                                                                    .compatibility
                                                                                    .compatibilityPercentage!
                                                                                    .round()
                                                                                    .toDouble(),
                                                                                width: 190,
                                                                                otherUserName: widget.otherUserName,
                                                                                isOnline: matchController
                                                                                    .compatibility.isOnline,
                                                                                isFromCompatibility: true,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                          GestureDetector(
                                                                            onTap: () {
                                                                              final RenderBox? box = context.findRenderObject() as RenderBox?;
                                                                              final Rect? position = box?.localToGlobal(Offset.zero) != null
                                                                                  ? Rect.fromPoints(
                                                                                      box!.localToGlobal(Offset.zero),
                                                                                      box.localToGlobal(box.size.bottomRight(Offset.zero)),
                                                                                    )
                                                                                  : null;
                                                                              Get.find<HomeController>().shareHomeOnne(
                                                                                _compatibilityControllers[index],
                                                                                sharePositionOrigin: position,
                                                                              );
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
                                                                      // color: Colors
                                                                      //     .red,
                                                                      constraints:
                                                                          BoxConstraints(maxHeight: Get.height * 0.28),
                                                                      padding: EdgeInsets.only(
                                                                          top: 0,
                                                                          left: global.commonPadding + 15,
                                                                          right: global.commonPadding + 15,
                                                                          bottom: 30),
                                                                      child: Text(
                                                                        "${matchController.compatibility.insightsList![index].text}",
                                                                        textAlign: TextAlign.center,
                                                                        style: Theme.of(context)
                                                                            .primaryTextTheme
                                                                            .bodyMedium,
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
                                                                                      color: const Color(0xFF201913),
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
                                                          ],
                                                        );
                                                      },
                                                      cardCount: matchController.compatibility.insightsList!.length,
                                                    ),

                                                    // Fixed position left button (half outside card)
                                                    (matchController.currentSwipePageIndex != 0)
                                                        ? Positioned(
                                                            left: -15,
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
                                                    ((matchController.currentSwipePageIndex ==
                                                                    (matchController
                                                                                .compatibility.insightsList?.length ??
                                                                            0) -
                                                                        1) &&
                                                                (((matchController.compatibility.insightsList?.length !=
                                                                            matchController.currentSwipePageIndex +
                                                                                1) ||
                                                                        (matchController.compatibility
                                                                                .isCompatibilityRecordFinished ==
                                                                            false)) ||
                                                                    (matchController.compatibility.isPremiumAccount ==
                                                                        false))) ||
                                                            (matchController.currentSwipePageIndex <
                                                                (matchController.compatibility.insightsList?.length ??
                                                                        0) -
                                                                    1)
                                                        ? Positioned(
                                                            right: -15,
                                                            top: 0,
                                                            bottom: 0,
                                                            child: Center(
                                                              child: InkWell(
                                                                onTap: () async {
                                                                  matchController.currentSwipePageIndex++;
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
                                                          color: matchController.currentSwipePageIndex == index
                                                              ? theme.getAppinioFirstBGColor()
                                                              : index == matchController.currentSwipePageIndex + 1
                                                                  ? theme.getAppinioSeconBGColor()
                                                                  : theme.getAppinioThirdBGColor()),
                                                      child: Container(
                                                          width: Get.width,
                                                          padding: const EdgeInsets.all(20),
                                                          decoration: const BoxDecoration(),
                                                          child: Center(
                                                              child: Text(
                                                            "No data found",
                                                            style: Theme.of(context).textTheme.headlineSmall,
                                                          ))),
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
                                                      color: matchController.currentSwipePageIndex == index
                                                          ? theme.getAppinioFirstBGColor()
                                                          : index == matchController.currentSwipePageIndex + 1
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
                                : matchController.currentCardStep == 1
                                    ? Stack(
                                        children: [
                                          Container(
                                            margin: const EdgeInsets.only(left: 20, right: 20, top: 30),
                                            height: Get.height * 0.68,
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
                                                    if (matchController.compatibility.isPremiumAccount == true) {
                                                      global.showOnlyLoaderDialog(context);
                                                      int tempIndex =
                                                          matchController.compatibility.insightsList?.length ?? 0;
                                                      matchController.currentCardStep = 0;
                                                      matchController.update();
                                                      // Future.delayed(Duration(seconds: 2)).then(
                                                      //   (value) async {
                                                      //   },
                                                      // );
                                                      matchController.pageNumberForCompatibility++;
                                                      // matchController.onneNowApiCallCount++;
                                                      await matchController.getCompatibility(widget.otherUserFK);
                                                      if ((matchController
                                                                  .compatibility.isCompatibilityRecordFinished ??
                                                              false) &&
                                                          tempIndex ==
                                                              matchController.compatibility.insightsList?.length) {
                                                        matchController.currentSwipePageIndex = tempIndex - 1;
                                                        Future.delayed(Duration(seconds: 1)).then(
                                                          (value) async {
                                                            for (var i = 0; i < tempIndex - 1; i++) {
                                                              await controller.swipeLeft();
                                                            }
                                                            global.hideLoader();
                                                            matchController.update();
                                                          },
                                                        );
                                                        global.showSnackBar(Text("No more data available"), false);
                                                      } else {
                                                        matchController.currentSwipePageIndex = tempIndex;
                                                        Future.delayed(Duration(seconds: 1)).then(
                                                          (value) async {
                                                            for (var i = 0; i < tempIndex; i++) {
                                                              await controller.swipeLeft();
                                                            }
                                                            global.hideLoader();
                                                            matchController.update();
                                                          },
                                                        );
                                                      }

                                                      // controllerForTodayOnne.swipeDefault();
                                                      matchController.update();
                                                      _compatibilityControllers.clear();
                                                      for (int i = 0;
                                                          i < matchController.compatibility.insightsList!.length;
                                                          i++) {
                                                        var i = new ScreenshotController();
                                                        _compatibilityControllers.add(i);
                                                      }
                                                    } else {
                                                      matchController.currentCardStep = 2;
                                                      matchController.update();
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
                                                matchController.currentCardStep = 0;
                                                matchController.currentSwipePageIndex = 0;
                                                matchController.update();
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
                                            height: Get.height * 0.68,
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
                                                                        child: Text(
                                                                          "Unlimited Cards",
                                                                          style: Theme.of(context).textTheme.labelSmall,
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
                                                                          style: Theme.of(context).textTheme.labelSmall,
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
                                                                          style: Theme.of(context).textTheme.labelSmall,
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
                                                                          style: Theme.of(context).textTheme.labelSmall,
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
                                                matchController.currentCardStep = 0;
                                                matchController.currentSwipePageIndex = 0;
                                                matchController.update();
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
                            child: Container(
                              // color: Colors.green,
                              child: GetBuilder<MatchController>(builder: (c) {
                                return Center(
                                  child: Text(
                                    // matchController.isCompatibilityLoaded ? "${matchController.currentSwipePageIndex + 1} of ${matchController.compatibility.insightsList!.length} cards" : "",
                                    matchController.compatibility.insightsList?.isNotEmpty ?? false
                                        ? ((matchController.isCompatibilityLoaded &&
                                                    matchController.currentSwipePageIndex <
                                                        (matchController.compatibility.insightsList!.length).toInt()) &&
                                                matchController.currentCardStep == 0)
                                            ? "${matchController.currentSwipePageIndex + 1} of ${matchController.compatibility.insightsList!.length} cards"
                                            : ""
                                        : "",
                                    style: TextStyle(color: Color(0xFF92A8B2).withOpacity(0.7), fontSize: 13),
                                  ),
                                );
                              }),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                  GetBuilder<MatchController>(builder: (c) {
                    return BottomNavScreen(
                      currentIndex: Get.find<BottomNavController>().currentIndex,
                    );
                  })
                ],
              ),
            ],
          );
        }),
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
