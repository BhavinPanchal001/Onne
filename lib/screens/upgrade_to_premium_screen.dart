import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/inapp_purchase_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/screens/chat_detail_screen.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/common_meet_user_widget.dart';
import 'package:badges/badges.dart' as badges;
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/subscription_button.dart';
import 'package:onneai_app/widgets/common_curve.dart';

// ignore: must_be_immutable
class UpgradeToPremiumScreen extends StatefulWidget {
  // UpgradeToPremiumScreen({super.key, a, o}) : super(a: a, o: o, r: 'UpgradeToPremiumScreen');
  const UpgradeToPremiumScreen({super.key});

  @override
  State<UpgradeToPremiumScreen> createState() => _UpgradeToPremiumScreenState();
}

class _UpgradeToPremiumScreenState extends State<UpgradeToPremiumScreen> {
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
                        "PREMIUM",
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
              return Container(
                margin: EdgeInsets.only(
                    bottom: global.commonPadding + 10,
                    left: global.commonPadding,
                    right: global.commonPadding,
                    top: 35),
                // alignment: Alignment.center,
                padding: EdgeInsets.only(left: 15, right: 15, top: 35, bottom: 30),
                decoration: BoxDecoration(
                    image: DecorationImage(
                        image: AssetImage(colorController.selectedColor == "Green"
                            ? 'assets/images/gradientGreenBG.png'
                            : "assets/images/gredientOrangeBG.png"),
                        fit: BoxFit.fill),
                    // gradient: LinearGradient(colors: [Color(0xFFCCE5D6), Color(0xFFC6DEE6)], begin: Alignment.centerLeft, end: Alignment.centerRight),
                    // color: const Color(0xFFC9E9E7).withOpacity(0.99),
                    borderRadius: BorderRadius.circular(25)),
                child: LayoutBuilder(builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: IntrinsicHeight(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          // crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 0),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(),
                                    child: Stack(
                                      alignment: Alignment.centerRight,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(left: 15, top: 15),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Premium Features",
                                                style: Theme.of(context).primaryTextTheme.bodyLarge,
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(top: 04),
                                                child: Text(
                                                  "Discover deeper connections and cosmic insights, without limits.",
                                                  style: Theme.of(context).primaryTextTheme.displaySmall!.copyWith(
                                                      fontSize: 14, color: theme.secondaryBlueColor.withOpacity(0.5)),
                                                  textAlign: TextAlign.center,
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 20, top: 30),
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
                                ],
                              ),
                            ),
                            Expanded(
                              child: SizedBox(
                                width: Get.width,
                              ),
                            ),
                            Padding(
                                // padding: EdgeInsets.only(top: Get.height * 0.1),
                                padding: EdgeInsets.only(bottom: 0),
                                child: Column(
                                  children: [
                                    SubscriptionButton(
                                      width: Get.width - 80,
                                      onUpgradePressed: () {
                                        Get.find<InAppPurchaseController>().requestSubscription();
                                      },
                                    ),
                                    Padding(
                                      padding: EdgeInsets.only(top: 08),
                                      child: Text(
                                        "Subscriptions will be charged to your credit card through your Google Play or App Store account. Your subscription will automatically renew unless cancelled at least 24 hours before the end of the current period. You will not be able to cancel the subscription once activated. Manage your subscriptions in Account Settings after purchase.",
                                        style: Theme.of(context).textTheme.bodySmall,
                                        textAlign: TextAlign.center,
                                      ),
                                    )
                                  ],
                                ))
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          )),
      bottomNavigationBar: BottomNavScreen(
        currentIndex: Get.find<BottomNavController>().currentIndex,
      ),
    );
  }
}
