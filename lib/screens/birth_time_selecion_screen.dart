import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/screens/add_more_data_signup_screen.dart';
import 'package:onneai_app/screens/sign_up_screen.dart';
import 'package:onneai_app/screens/sign_up_success_screen.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/widgets/common_textformfield.dart';
import 'package:onneai_app/widgets/primary_secondary_button.dart';

class BirthTimeSelectionScreen extends StatefulWidget {
  const BirthTimeSelectionScreen({super.key});

  @override
  State<BirthTimeSelectionScreen> createState() => _BirthTimeSelectionScreenState();
}

class _BirthTimeSelectionScreenState extends State<BirthTimeSelectionScreen> {
  LoginController loginController = Get.find<LoginController>();
  bool _hasFocusForEmail = false;
  bool _hasFocusForPassword = false;

  @override
  void initState() {
    super.initState();
    loginController.fEmail.addListener(() => setState(() => _hasFocusForEmail = loginController.fEmail.hasFocus));
    loginController.fPassword.addListener(() => setState(() => _hasFocusForPassword = loginController.fPassword.hasFocus));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // resizeToAvoidBottomInset: false,
      backgroundColor: theme.secondaryBlueColor,
      body: SingleChildScrollView(
        child: Container(
          height: Get.height,
          child: Column(
            // mainAxisSize: MainAxisSize.min,
            // alignment: Alignment.center,
            // mainAxisAlignment: MainAxisAlignment.center,
            // crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                // padding: const EdgeInsets.only(bottom: 20, top: 50),
                padding: EdgeInsets.only(bottom: Get.height * 0.03, top: Get.height * 0.08),
                child: GestureDetector(
                  onTap: () {},
                  child: Image.asset(
                    'assets/images/OnniLogoWhite.png',
                    height: 75,
                  ),
                ),
              ),
              Container(
                height: Get.height * 0.6,
                // constraints: BoxConstraints(minHeight: Get.height * 0.6, maxHeight: Get.height * 0.7),
                width: Get.width,
                margin: EdgeInsets.only(),
                padding: EdgeInsets.only(
                  left: global.commonPadding,
                  right: global.commonPadding,
                ),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(50), color: Theme.of(context).primaryColorLight),
                child: Center(
                  child: SingleChildScrollView(
                    child: Container(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Time of Birth",
                            style: Theme.of(context).primaryTextTheme.displayLarge,
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 15),
                            child: Text("We've noticed your birth time is missing which is an essential detail for our fascinating astrology insights you'll enjoy.", style: Theme.of(context).primaryTextTheme.titleSmall, textAlign: TextAlign.center),
                          ),
                          Container(
                            margin: EdgeInsets.only(top: 15),
                            padding: EdgeInsets.only(left: 30, right: 30),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(25), color: Color(0xFFF8F6F9)),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 20),
                                  child: Text(
                                    "If time of birth is unknown, please indicate if born during day or night.",
                                    style: Theme.of(context).primaryTextTheme.titleSmall!.copyWith(color: theme.secondaryBlueColor.withOpacity(0.7)),
                                  ),
                                ),
                                GetBuilder<LoginController>(builder: (c) {
                                  return GestureDetector(
                                    onTap: () {
                                      loginController.isDayBorn = true;
                                      loginController.update();
                                    },
                                    child: Container(
                                      margin: EdgeInsets.only(top: 30),
                                      height: 55,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(50),
                                        color: Color(0xFFFFC641),
                                        border: Border.all(width: 2, color: loginController.isDayBorn == true ? theme.secondaryBlueColor : Colors.transparent),
                                      ),
                                      child: Center(
                                          child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Image.asset(
                                            "assets/images/dayImage.png",
                                            height: 20,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(left: 10),
                                            child: Text(
                                              'Born during day',
                                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      )),
                                    ),
                                  );
                                }),
                                GetBuilder<LoginController>(builder: (c) {
                                  return GestureDetector(
                                    onTap: () {
                                      loginController.isDayBorn = false;
                                      loginController.update();
                                    },
                                    child: Container(
                                      margin: EdgeInsets.only(top: 10, bottom: 20),
                                      height: 55,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(50),
                                        color: Color(0xFF45A6FC),
                                        border: Border.all(width: 2, color: loginController.isDayBorn == false ? theme.secondaryBlueColor : Colors.transparent),
                                      ),
                                      child: Center(
                                          child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.only(left: 10),
                                            child: Image.asset(
                                              "assets/images/nightImage.png",
                                              height: 17,
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(left: 10),
                                            child: Text(
                                              'Born during night',
                                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      )),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          )

                          // CommonMeetUserWidget(
                          //   percentage: 25,
                          //   radius: 40,
                          // ),
                          // CommonMatchUserWidget(
                          //   radius: 55,
                          //   percentage: 25,
                          //   width: Get.width - 130,
                          // )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(
                    bottom: 25,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 15),
                    child: PrimarySecondaryButton(
                      width: Get.width - 50,
                      primaryText: "Next",
                      secondaryText: "Back",
                      secondaryButtonTextColor: Colors.white,
                      secondaryButtonBgColor: Color(0xFF4A4A67),
                      voidCallbackForPrimaryButton: () {
                        if (loginController.isDayBorn != null) {
                          if (loginController.isDayBorn == true) {
                            loginController.selectedBirthTime = TimeOfDay(hour: 12, minute: 0);
                          } else {
                            loginController.selectedBirthTime = TimeOfDay(hour: 0, minute: 0);
                          }
                          loginController.signup();
                        } else {
                          global.showSnackBar(Text("Please select born during day or night"), false);
                        }
                      },
                      voidCallbackForSecondaryButton: () {
                        Get.back();
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
