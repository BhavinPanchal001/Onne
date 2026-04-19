import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/account_info_controller.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/screens/chat_detail_screen.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/common_meet_user_widget.dart';
import 'package:badges/badges.dart' as badges;
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/widgets/common_curve.dart';
import 'package:onneai_app/widgets/primary_button.dart';

// ignore: must_be_immutable
class PreferenceScreen extends StatefulWidget {
  // PreferenceScreen({super.key, a, o}) : super(a: a, o: o, r: 'PreferenceScreen');
  const PreferenceScreen({super.key});

  @override
  State<PreferenceScreen> createState() => _PreferenceScreenState();
}

class _PreferenceScreenState extends State<PreferenceScreen> {
  SplashController splashController = Get.put(SplashController());
  ColorController colorController = Get.find<ColorController>();
  MatchController matchController = Get.find<MatchController>();
  ChatController chatController = Get.find<ChatController>();
  LifeCycleController lifeCycleController = Get.put(LifeCycleController());

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColorLight,
      body: CommonCurve(
          appbarWidget: Padding(
            padding: EdgeInsets.only(top: 15, left: global.commonPadding, right: global.commonPadding),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "PREFERENCES",
                        // style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                        style: Theme.of(context).appBarTheme.titleTextStyle!.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: CircleAvatar(
                    backgroundColor: const Color(0xFF242548),
                    // backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    radius: 22,
                    child: Center(
                      child: Image.asset(
                        "assets/images/direction-left 01.png",
                        height: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          child: GetBuilder<ChatController>(
            builder: (C) {
              return Padding(
                  padding: EdgeInsets.only(
                      bottom: global.commonPadding, left: global.commonPadding, right: global.commonPadding, top: 35),
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Theme",
                              style: Theme.of(context).primaryTextTheme.bodyLarge!.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: colorController.isDarkMode! ? Colors.white : null),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                          padding: EdgeInsets.only(top: 25),
                          child: Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () async {
                                    Get.find<ColorController>().isDarkMode = false;
                                    Get.find<ColorController>().update();
                                    Get.find<BottomNavController>().isBottomBgBlack = true;
                                    Get.find<BottomNavController>().update();
                                    global.sp!.setBool("isDarkMode", false);
                                    await Get.find<AccountInfoController>().bindExistingData(context);
                                    Get.find<AccountInfoController>().updateAccount(false);
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                        border: Get.find<ColorController>().isDarkMode!
                                            ? Border.all(width: 0, color: Color(0xFFD0D1D3))
                                            : Border.all(width: 2, color: Theme.of(context).primaryColor),
                                        borderRadius: BorderRadius.circular(10)),
                                    margin: EdgeInsets.only(right: 15),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          margin: EdgeInsets.only(left: 15, top: 15),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(0),
                                            child: Image.asset(
                                              "assets/images/lightFrame.png",
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(top: 15, left: 15, bottom: 15),
                                          child: Text(
                                            "Light mode",
                                            style: TextStyle(
                                                color: colorController.isDarkMode! ? Colors.white : Color(0xFF232627),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () async {
                                    Get.find<ColorController>().isDarkMode = true;
                                    Get.find<ColorController>().update();
                                    Get.find<BottomNavController>().isBottomBgBlack = false;
                                    Get.find<BottomNavController>().update();
                                    global.sp!.setBool("isDarkMode", true);
                                    await Get.find<AccountInfoController>().bindExistingData(context);
                                    Get.find<AccountInfoController>().updateAccount(false);
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                        color: Color(0xFFF3F5F7),
                                        border: Get.find<ColorController>().isDarkMode!
                                            ? Border.all(width: 2, color: Theme.of(context).primaryColor)
                                            : null,
                                        borderRadius: BorderRadius.circular(10)),
                                    margin: EdgeInsets.only(right: 15),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          margin: EdgeInsets.only(left: 15, top: 15, right: 15),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(10),
                                            child: Image.asset(
                                              "assets/images/darkFrame.png",
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(top: 15, left: 15, bottom: 15),
                                          child: Text(
                                            "Dark mode",
                                            style: TextStyle(
                                                color: Color(0xFF232627).withOpacity(0.5),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )),
                      Padding(
                        padding: EdgeInsets.only(top: 40),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Color",
                              style: Theme.of(context).primaryTextTheme.bodyLarge!.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: colorController.isDarkMode! ? Colors.white : null),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                          padding: EdgeInsets.only(top: 25),
                          child: Row(
                            children: List.generate(
                              theme.availableColors.length,
                              (index) {
                                return Expanded(
                                  child: GetBuilder<ColorController>(builder: (c) {
                                    return GestureDetector(
                                      onTap: () async {
                                        // if (Get.find<ColorController>().selectedColor == "Green") {
                                        //   Get.find<ColorController>().selectedColor = "Orange";
                                        //   Get.find<ColorController>().update();
                                        // } else {
                                        //   Get.find<ColorController>().selectedColor = "Green";
                                        //   Get.find<ColorController>().update();
                                        // }
                                        Get.find<ColorController>().selectedColor =
                                            theme.availableColors[index]['colorName'];
                                        Get.find<ColorController>().update();
                                        global.sp!.setString("appColor", Get.find<ColorController>().selectedColor);
                                        await Get.find<AccountInfoController>().bindExistingData(context);
                                        Get.find<AccountInfoController>().updateAccount(false);
                                      },
                                      child: Container(
                                        padding: EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                            border: Border.all(
                                                width: theme.availableColors[index]['colorName'] ==
                                                        Get.find<ColorController>().selectedColor
                                                    ? 2
                                                    : 1,
                                                color: theme.availableColors[index]['colorName'] ==
                                                        Get.find<ColorController>().selectedColor
                                                    ? Theme.of(context).primaryColor
                                                    : Color(0xFFD0D1D3)),
                                            borderRadius: BorderRadius.circular(10)),
                                        margin: EdgeInsets.only(right: 15),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            CircleAvatar(
                                              radius: 22,
                                              backgroundColor: theme.availableColors[index]['colorCode'],
                                            ),
                                            Padding(
                                              padding: EdgeInsets.only(left: 10),
                                              child: Text(
                                                "${theme.availableColors[index]['colorName'].toString()}",
                                                style: TextStyle(
                                                    color:
                                                        colorController.isDarkMode! ? Colors.white : Color(0xFF232627),
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600),
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                );
                              },
                            ),
                          )),
                    ],
                  ));
            },
          )),
      bottomNavigationBar: BottomNavScreen(
        currentIndex: Get.find<BottomNavController>().currentIndex,
      ),
    );
  }
}
