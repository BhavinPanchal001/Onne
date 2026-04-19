import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/widgets/common_curve.dart';
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:badges/badges.dart' as badges;
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/widgets/common_gradient_switch.dart';
import 'package:onneai_app/widgets/primary_button.dart';

// ignore: must_be_immutable
class AccountPrivacyScreen extends StatefulWidget {
  // AccountPrivacyScreen({super.key, a, o}) : super(a: a, o: o, r: 'AccountPrivacyScreen');
  const AccountPrivacyScreen({super.key});

  @override
  State<AccountPrivacyScreen> createState() => _AccountPrivacyScreenState();
}

class _AccountPrivacyScreenState extends State<AccountPrivacyScreen> {
  SplashController splashController = Get.put(SplashController());
  ColorController colorController = Get.find<ColorController>();
  MatchController matchController = Get.find<MatchController>();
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
                        "ACCOUNT PRIVACY",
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
                              "Private account",
                              style: Theme.of(context).primaryTextTheme.bodyLarge!.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: colorController.isDarkMode! ? Colors.white : null),
                            ),
                            GetBuilder<ProfileController>(builder: (c) {
                              return CommonGradientSwitch(
                                  isEnable: profileController.isPrivateAccount,
                                  voidCallback: (val) {
                                    profileController.isPrivateAccount = val;
                                    profileController.update();
                                  });
                              //  CupertinoSwitch(
                              //     thumbColor: colorController.isDarkMode! ? theme.secondaryBlueColor : null,
                              //     activeColor: Theme.of(context).primaryColor,
                              //     value: profileController.isPrivateAccount!,
                              //     onChanged: (val) {
                              //       profileController.isPrivateAccount = val;
                              //       profileController.update();
                              //     });
                            })
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 25),
                        child: Text(
                          "Please indicate whether you would like your profile to be private or publicly available.",
                          style: Theme.of(context).primaryTextTheme.titleMedium!.copyWith(fontWeight: FontWeight.w400),
                        ),
                      ),
                      Padding(
                          padding: EdgeInsets.only(top: 25),
                          child: RichText(
                            text: TextSpan(
                                text: "Public profiles ",
                                style: Theme.of(context)
                                    .primaryTextTheme
                                    .titleMedium!
                                    .copyWith(fontWeight: FontWeight.w600),
                                children: [
                                  TextSpan(
                                      text: "will be visible in searches and other parts of the application.",
                                      style: Theme.of(context)
                                          .primaryTextTheme
                                          .titleMedium!
                                          .copyWith(fontWeight: FontWeight.w400))
                                ]),
                          )),
                      Padding(
                          padding: EdgeInsets.only(top: 25),
                          child: RichText(
                            text: TextSpan(
                                text: "Private profiles ",
                                style: Theme.of(context)
                                    .primaryTextTheme
                                    .titleMedium!
                                    .copyWith(fontWeight: FontWeight.w600),
                                children: [
                                  TextSpan(
                                      text:
                                          "will be only visible to the individuals whom you allow to follow or connect with you within this app.",
                                      style: Theme.of(context)
                                          .primaryTextTheme
                                          .titleMedium!
                                          .copyWith(fontWeight: FontWeight.w400))
                                ]),
                          )),
                      PrimaryButton(
                        margine: EdgeInsets.only(top: 35),
                        width: Get.width,
                        text: "Save changes",
                        voidCallback: () {
                          profileController
                              .updateAccountPrivacy(profileController.isPrivateAccount! ? "Private" : "Public");
                        },
                      )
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
