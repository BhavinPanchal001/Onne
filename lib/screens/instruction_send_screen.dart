import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/screens/add_more_data_signup_screen.dart';
import 'package:onneai_app/screens/forgot_change_password_screen.dart';
import 'package:onneai_app/screens/home_screen.dart';
import 'package:onneai_app/screens/sign_up_screen.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';
import 'package:onneai_app/widgets/primary_secondary_button.dart';

class InstructionSentScreen extends StatefulWidget {
  const InstructionSentScreen({super.key});

  @override
  State<InstructionSentScreen> createState() => _InstructionSentScreenState();
}

class _InstructionSentScreenState extends State<InstructionSentScreen> {
  LoginController loginController = Get.find<LoginController>();
  bool _hasFocusForEmail = false;
  bool _hasFocusForPassword = false;

  @override
  void initState() {
    super.initState();
    loginController.fEmail
        .addListener(() => setState(() => _hasFocusForEmail = loginController.fEmail.hasFocus));
    loginController.fPassword.addListener(
        () => setState(() => _hasFocusForPassword = loginController.fPassword.hasFocus));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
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
                  onTap: () {
                    if (Get.find<ColorController>().selectedColor == "Green") {
                      Get.find<ColorController>().selectedColor = "Orange";
                      Get.find<ColorController>().update();
                    } else {
                      Get.find<ColorController>().selectedColor = "Green";
                      Get.find<ColorController>().update();
                    }
                    // Get.changeTheme(Get.isDarkMode ? ThemeData.light() : ThemeData.dark());
                    if (colorController.isDarkMode == true) {
                      colorController.isDarkMode = false;
                      colorController.update();
                    } else {
                      colorController.isDarkMode = true;
                      colorController.update();
                    }
                  },
                  child: Image.asset(
                    'assets/images/OnniLogoWhite.png',
                    height: 75,
                  ),
                ),
              ),
              Container(
                height: Get.height * 0.6,
                width: Get.width,
                margin: EdgeInsets.only(),
                padding: EdgeInsets.only(
                  left: global.commonPadding,
                  right: global.commonPadding,
                ),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    color: Theme.of(context).primaryColorLight),
                child: Center(
                  child: Container(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          margin: EdgeInsets.only(bottom: 35),
                          height: 80,
                          width: 80,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Theme.of(context).primaryColor.withOpacity(0.1)),
                          child: Center(
                            child: Image.asset(
                              "assets/images/mail-arrow-up.png",
                              height: 40,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ),
                        Text(
                          "Instructions Sent!",
                          style: Theme.of(context).primaryTextTheme.displayLarge,
                          textAlign: TextAlign.center,
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: 15, left: 25, right: 25),
                          child: Text(
                            "We sent instructions to change your password to your email. Please check both your inbox and spam folder.",
                            style: Theme.of(context).primaryTextTheme.titleSmall!.copyWith(
                                color: colorController.isDarkMode == false
                                    ? theme.secondaryBlueColor.withOpacity(0.7)
                                    : Color(0xFFFDFEFF).withOpacity(0.7)),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 15, bottom: 25),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PrimaryButton(
                        voidCallback: () {
                          // Get.to(() => const ForgotChangePasswordScreen());
                          Get.back();
                        },
                        width: Get.width - 160,
                        // text: "Resend Email",
                        text: "Continue to Onne",
                      ),
                    ],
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
