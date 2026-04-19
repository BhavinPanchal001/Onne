import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/notification_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/screens/chat_detail_screen.dart';
import 'package:onneai_app/screens/followers_following_screen.dart';
import 'package:onneai_app/screens/setting_screen.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/common_meet_user_widget.dart';
import 'package:badges/badges.dart' as badges;

// ignore: must_be_immutable
class ProfileScreen2 extends StatefulWidget {
  // ProfileScreen2({super.key, a, o}) : super(a: a, o: o, r: 'ProfileScreen2');
  const ProfileScreen2({super.key});

  @override
  State<ProfileScreen2> createState() => _ProfileScreen2State();
}

class _ProfileScreen2State extends State<ProfileScreen2> {
  ColorController colorController = Get.find<ColorController>();
  NotificationController notificationController = Get.find<NotificationController>();
  ProfileController profileController = Get.find<ProfileController>();
  LifeCycleController lifeCycleController = Get.put(LifeCycleController());

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColorLight,
      body: IntrinsicHeight(
        child: Stack(
          children: [
            Container(
              color: Colors.transparent,
              height: Get.height,
              width: Get.width,
            ),
            Stack(
              children: [
                SizedBox(
                  height: 350,
                  width: Get.width,
                  child: Image.asset(
                    "assets/images/userImage.jpg",
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 40, left: 25, right: 25),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Get.to(() => const SettingScreen());
                        },
                        child: CircleAvatar(
                          backgroundColor: Colors.white.withOpacity(0.1),
                          // backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                          radius: 22,
                          child: Center(
                            child: Image.asset(
                              "assets/images/setting.png",
                              height: 21,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        // color: Colors.red,
                        margin: EdgeInsets.only(right: 5),
                        child: badges.Badge(
                          showBadge: (notificationController.notificationCount != 0 &&
                                  notificationController.notificationCount != null)
                              ? true
                              : false,
                          position: badges.BadgePosition.topEnd(top: -08, end: -4),
                          badgeStyle: badges.BadgeStyle(
                              padding: EdgeInsets.all(05), badgeColor: Theme.of(context).primaryColor),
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
                            radius: 21,
                            backgroundColor: Colors.white.withOpacity(0.1),
                            child: Padding(
                              padding: const EdgeInsets.only(right: 0),
                              child: Center(
                                child: Image.asset(
                                  "assets/images/notification-white.png",
                                  height: 22,
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
                // top: 15,
                bottom: 0,
                child: Container(
                  height: Get.height - 250,
                  width: Get.width,
                  child: CustomPaint(
                    painter: RPSCustomPainter(color: Theme.of(context).primaryColorLight),
                    child: Container(
                        margin: EdgeInsets.only(top: 110),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          // borderRadius: const BorderRadius.only(topLeft: Radius.circular(80)),
                        ),
                        child: GetBuilder<ChatController>(
                          builder: (C) {
                            return Container(
                                width: Get.width,
                                padding: EdgeInsets.only(
                                    bottom: global.commonPadding,
                                    left: global.commonPadding,
                                    right: global.commonPadding,
                                    top: 0),
                                child: SingleChildScrollView(
                                  // physics: NeverScrollableScrollPhysics(),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Center(
                                        child: Padding(
                                          padding: const EdgeInsets.only(top: 30),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Kevin Dalvi",
                                                style: Theme.of(context).primaryTextTheme.displayLarge,
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(left: 10),
                                                child: Image.asset(
                                                  "assets/images/Frame.png",
                                                  height: 22,
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                      Center(
                                        child: Padding(
                                          padding: const EdgeInsets.only(top: 10),
                                          child: Text(
                                            "New York, New York",
                                            style: Theme.of(context).primaryTextTheme.titleSmall,
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(top: 25),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Container(
                                                height: 85,
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(20),
                                                  color: theme.getCommonGreyBGColor(),
                                                ),
                                                child: Padding(
                                                  padding: const EdgeInsets.only(left: 15),
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      Text(
                                                        "128",
                                                        style: Theme.of(context).primaryTextTheme.titleMedium!.copyWith(
                                                            color: colorController.isDarkMode!
                                                                ? theme.textBlueColor
                                                                : null),
                                                      ),
                                                      Padding(
                                                        padding: EdgeInsets.only(top: 5),
                                                        child: Text(
                                                          "Photos",
                                                          style: Theme.of(context)
                                                              .primaryTextTheme
                                                              .displaySmall!
                                                              .copyWith(
                                                                  color: colorController.isDarkMode!
                                                                      ? theme.textBlueColor.withOpacity(0.7)
                                                                      : null),
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: 10,
                                            ),
                                            Expanded(
                                              child: GestureDetector(
                                                onTap: () {
                                                  Get.to(() => FollowersFollowingScreen());
                                                },
                                                child: Container(
                                                  height: 85,
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(20),
                                                    color: theme.getCommonGreyBGColor(),
                                                  ),
                                                  child: Padding(
                                                    padding: const EdgeInsets.only(left: 15),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        Text(
                                                          "128",
                                                          style: Theme.of(context)
                                                              .primaryTextTheme
                                                              .titleMedium!
                                                              .copyWith(
                                                                  color: colorController.isDarkMode!
                                                                      ? theme.textBlueColor
                                                                      : null),
                                                        ),
                                                        Padding(
                                                          padding: EdgeInsets.only(top: 5),
                                                          child: Text(
                                                            "Following",
                                                            style: Theme.of(context)
                                                                .primaryTextTheme
                                                                .displaySmall!
                                                                .copyWith(
                                                                    color: colorController.isDarkMode!
                                                                        ? theme.textBlueColor.withOpacity(0.7)
                                                                        : null),
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: 10,
                                            ),
                                            Expanded(
                                              child: GestureDetector(
                                                onTap: () {
                                                  Get.to(() => FollowersFollowingScreen());
                                                },
                                                child: Container(
                                                  height: 85,
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(20),
                                                    color: theme.getCommonGreyBGColor(),
                                                  ),
                                                  child: Padding(
                                                    padding: const EdgeInsets.only(left: 15),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        Text(
                                                          "1024",
                                                          style: Theme.of(context)
                                                              .primaryTextTheme
                                                              .titleMedium!
                                                              .copyWith(
                                                                  color: colorController.isDarkMode!
                                                                      ? theme.textBlueColor
                                                                      : null),
                                                        ),
                                                        Padding(
                                                          padding: EdgeInsets.only(top: 5),
                                                          child: Text(
                                                            "Followers",
                                                            style: Theme.of(context)
                                                                .primaryTextTheme
                                                                .displaySmall!
                                                                .copyWith(
                                                                    color: colorController.isDarkMode!
                                                                        ? theme.textBlueColor.withOpacity(0.7)
                                                                        : null),
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(top: 35),
                                        child: Text(
                                          "My astrology",
                                          style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                                              color: colorController.isDarkMode!
                                                  ? theme.textBlueColor.withOpacity(0.5)
                                                  : theme.secondaryBlueColor.withOpacity(0.5)),
                                        ),
                                      ),
                                      Container(
                                        height: 135,
                                        padding: EdgeInsets.only(top: 15),
                                        child: ListView.builder(
                                            shrinkWrap: true,
                                            scrollDirection: Axis.horizontal,
                                            itemBuilder: (context, index) {
                                              return Container(
                                                margin: EdgeInsets.only(right: 40),
                                                // color: Colors.red,
                                                child: Column(
                                                  children: [
                                                    Container(
                                                      height: 50,
                                                      width: 50,
                                                      child: Center(
                                                        child: Image.asset("assets/images/Aries.png"),
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding: EdgeInsets.only(top: 10),
                                                      child: Text(
                                                        "Aries",
                                                        style: Theme.of(context).textTheme.labelMedium!.copyWith(
                                                            color: colorController.isDarkMode!
                                                                ? theme.textBlueColor
                                                                : null),
                                                      ),
                                                    ),
                                                    Text(
                                                      "Zodiac",
                                                      style: Theme.of(context)
                                                          .primaryTextTheme
                                                          .titleSmall!
                                                          .copyWith(fontWeight: FontWeight.w300, fontSize: 12),
                                                    )
                                                  ],
                                                ),
                                              );
                                            }),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(top: 15),
                                        child: Text("I’m looking for",
                                            style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                                                color: colorController.isDarkMode!
                                                    ? theme.textBlueColor.withOpacity(0.5)
                                                    : theme.secondaryBlueColor.withOpacity(0.5))),
                                      ),
                                      Padding(
                                          padding: EdgeInsets.only(top: 15),
                                          child: GetBuilder<ProfileController>(builder: (c) {
                                            return Wrap(
                                                children: List.generate(
                                              profileController.lookingForList.length,
                                              (index) {
                                                return GestureDetector(
                                                  onTap: () {
                                                    // meetController.lookingForList.map(
                                                    //   (e) {
                                                    //     e['isSelected'] = false;
                                                    //   },
                                                    // ).toList();
                                                    profileController.lookingForList[index]['isSelected'] =
                                                        !profileController.lookingForList[index]['isSelected'];
                                                    profileController.update();
                                                    setState(() {});
                                                    (() {},);
                                                  },
                                                  child: GetBuilder<ProfileController>(builder: (c) {
                                                    return Container(
                                                      margin: EdgeInsets.only(right: 10, bottom: 10),
                                                      padding:
                                                          EdgeInsets.only(top: 10, bottom: 10, left: 20, right: 20),
                                                      decoration: BoxDecoration(
                                                          borderRadius: BorderRadius.circular(50),
                                                          color: profileController.lookingForList[index]['isSelected']
                                                              ? Theme.of(context).primaryColor
                                                              : theme.getCommonGreyBGColor()),
                                                      child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          Text(
                                                            '${profileController.lookingForList[index]['name']}',
                                                            style: profileController.lookingForList[index]['isSelected']
                                                                ? Theme.of(context)
                                                                    .textTheme
                                                                    .titleMedium!
                                                                    .copyWith(color: Colors.white)
                                                                : Theme.of(context).textTheme.titleMedium!.copyWith(
                                                                    color: colorController.isDarkMode!
                                                                        ? theme.textBlueColor
                                                                        : theme.secondaryBlueColor),
                                                          ),
                                                          profileController.lookingForList[index]['isSelected']
                                                              ? Container(
                                                                  margin: EdgeInsets.only(left: 10),
                                                                  height: 08,
                                                                  child: Center(
                                                                    child: Image.asset("assets/images/checkWhite.png"),
                                                                  ),
                                                                )
                                                              : const SizedBox()
                                                        ],
                                                      ),
                                                    );
                                                  }),
                                                );
                                              },
                                            ));
                                          })),
                                      Padding(
                                        padding: EdgeInsets.only(top: 35),
                                        child: Text("About Me",
                                            style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                                                color: colorController.isDarkMode!
                                                    ? theme.textBlueColor.withOpacity(0.5)
                                                    : theme.secondaryBlueColor.withOpacity(0.5))),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(top: 15),
                                        child: Text(
                                          "Hi there! I'm Kevin ✨, a fun-loving adventurer looking for great connections. Lorem ipsum dolor sit amet consectetur. Adipiscing ipsum duis ante enim id semper.",
                                          style: Theme.of(context).primaryTextTheme.labelSmall,
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(top: 35),
                                        child: Text("My Followers",
                                            style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                                                color: colorController.isDarkMode!
                                                    ? theme.textBlueColor.withOpacity(0.5)
                                                    : theme.secondaryBlueColor.withOpacity(0.5))),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(top: 15),
                                        child: Wrap(
                                            children: List.generate(
                                          profileController.lookingForList.length,
                                          (index) {
                                            return Padding(
                                              padding: const EdgeInsets.only(right: 15, bottom: 20),
                                              child: CommonMeetUserWidget(
                                                percentage: 25,
                                                radius: 35,
                                                isFromMeet: false,
                                                isOnline: false,
                                              ),
                                            );
                                          },
                                        )),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(top: 20),
                                        child: Text("I am following",
                                            style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                                                color: colorController.isDarkMode!
                                                    ? theme.textBlueColor.withOpacity(0.5)
                                                    : theme.secondaryBlueColor.withOpacity(0.5))),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(top: 15),
                                        child: Wrap(
                                            children: List.generate(
                                          8,
                                          (index) {
                                            return Padding(
                                              padding: const EdgeInsets.only(right: 15, bottom: 20),
                                              child: CommonMeetUserWidget(
                                                percentage: 25,
                                                radius: 35,
                                                isFromMeet: false,
                                                isOnline: false,
                                              ),
                                            );
                                          },
                                        )),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(top: 15),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text("Photos",
                                                style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                                                    color: colorController.isDarkMode!
                                                        ? theme.textBlueColor.withOpacity(0.5)
                                                        : theme.secondaryBlueColor.withOpacity(0.5))),
                                            Text(
                                              "View all",
                                              style: TextStyle(color: Theme.of(context).primaryColor, fontSize: 14),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        height: 90,
                                        margin: EdgeInsets.only(top: 20),
                                        width: Get.width,
                                        child: Row(
                                          children: [
                                            Container(
                                                height: 90,
                                                width: 90,
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(10),
                                                  color: theme.getCommonPrimaryLightColor(),
                                                ),
                                                margin: EdgeInsets.only(right: 15),
                                                child: Center(
                                                  child: Image.asset(
                                                    colorController.isDarkMode!
                                                        ? "assets/images/plusWhite.png"
                                                        : "assets/images/plus.png",
                                                    height: 25,
                                                  ),
                                                )),
                                            Expanded(
                                              child: ListView.builder(
                                                  itemCount: 10,
                                                  shrinkWrap: true,
                                                  scrollDirection: Axis.horizontal,
                                                  itemBuilder: (context, index) {
                                                    return Container(
                                                      decoration: BoxDecoration(
                                                        borderRadius: BorderRadius.circular(10),
                                                        // color: theme.getCommonPrimaryLightColor(),
                                                      ),
                                                      width: 90,
                                                      margin: EdgeInsets.only(right: 15),
                                                      child: ClipRRect(
                                                        borderRadius: BorderRadius.circular(10),
                                                        child: Image.asset(
                                                          "assets/images/personBg.png",
                                                          fit: BoxFit.fill,
                                                        ),
                                                      ),
                                                    );
                                                  }),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ));
                          },
                        )),
                  ),
                ))
            // Expanded(
            //     child: Stack(
            //   alignment: Alignment.center,
            //   clipBehavior: Clip.none,
            //   children: [
            //     Container(
            //       color: Get.find<theme>().secondaryBlueColor,
            //     ),
            //   ],
            // ))
          ],
        ),
      ),
      bottomNavigationBar: BottomNavScreen(
        currentIndex: Get.find<BottomNavController>().currentIndex,
      ),
    );
  }
}

class RPSCustomPainter extends CustomPainter {
  Color? color;
  RPSCustomPainter({this.color});
  @override
  void paint(Canvas canvas, Size size) {
    // Layer 1

    Paint paint_fill_0 = Paint()
      ..color = color!
      ..style = PaintingStyle.fill
      ..strokeWidth = size.width * 0.00
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;

    Path path_0 = Path();
    path_0.moveTo(0, 0);
    path_0.quadraticBezierTo(
        size.width * 0.0425000, size.height * 0.1335714, size.width * 0.1666667, size.height * 0.1285714);
    path_0.cubicTo(size.width * 0.3375000, size.height * 0.1285714, size.width * 0.6500000, size.height * 0.1285714,
        size.width * 0.8166667, size.height * 0.1285714);
    path_0.quadraticBezierTo(size.width * 0.9716667, size.height * 0.1271429, size.width, size.height * 0.2428571);
    path_0.lineTo(size.width, size.height);
    path_0.lineTo(0, size.height);
    path_0.lineTo(0, 0);
    path_0.close();

    canvas.drawPath(path_0, paint_fill_0);

    // Layer 1

    Paint paint_stroke_0 = Paint()
      ..color = Colors.transparent
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.00
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;

    canvas.drawPath(path_0, paint_stroke_0);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
