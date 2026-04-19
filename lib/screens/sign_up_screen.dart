import 'dart:io';

import 'package:email_validator/email_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/screens/add_more_data_signup_screen.dart';
import 'package:onneai_app/screens/login_screen.dart';
import 'package:onneai_app/screens/sign_up_screen.dart';
import 'package:onneai_app/screens/sign_up_success_screen.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/widgets/common_shadermask_icon.dart';
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  LoginController loginController = Get.find<LoginController>();
  bool _hasFocusForEmail = false;
  bool _hasFocusForPassword = false;
  bool _hasFocusForConfirmPassword = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    loginController.fEmailForNew.addListener(() => setState(
        () => _hasFocusForEmail = loginController.fEmailForNew.hasFocus));
    loginController.fPasswordForNew.addListener(() => setState(
        () => _hasFocusForPassword = loginController.fPasswordForNew.hasFocus));
    loginController.fConfirmPassword.addListener(() => setState(() =>
        _hasFocusForConfirmPassword =
            loginController.fConfirmPassword.hasFocus));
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
                padding: EdgeInsets.only(
                    bottom: Get.height * 0.03, top: Get.height * 0.08),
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
                  child: SingleChildScrollView(
                    // physics: NeverScrollableScrollPhysics(),
                    child: Container(
                      child: Column(
                        // crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Create new account",
                            style:
                                Theme.of(context).primaryTextTheme.displayLarge,
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 15),
                            child: Text(
                              "Fill out the info below to get started",
                              style:
                                  Theme.of(context).primaryTextTheme.titleSmall,
                            ),
                          ),
                          // Text(
                          //   "Your password must be at least 6 characters and should include a combination of numbers, letters and special characters (!\$@%).",
                          //   style: Theme.of(context).primaryTextTheme.titleSmall!.copyWith(fontSize: 12),
                          //   textAlign: TextAlign.center,
                          // ),
                          Padding(
                            padding: EdgeInsets.only(top: 35),
                            child: GetBuilder<LoginController>(
                              builder: (C) {
                                return CommonTextFormField(
                                    textInputAction: TextInputAction.next,
                                    onChanged: (val) {
                                      loginController.isEmailValidated =
                                          EmailValidator.validate(val!);
                                      loginController.update();
                                    },
                                    onFieldSubmitted: (val) {
                                      // Focus.of(context).requestFocus(loginController.fPassword);
                                      FocusScope.of(context).requestFocus(
                                          loginController.fPasswordForNew);
                                    },
                                    controller: loginController.cEmailForNew,
                                    focusNode: loginController.fEmailForNew,
                                    hintText: "Enter your email",
                                    prefixIcon: CommonShaderMaskIcon(
                                      hasFocus: _hasFocusForEmail,
                                      child: Icon(
                                        Icons.mail_outline,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                    ),
                                    suffix: GetBuilder<LoginController>(
                                      builder: (controller) {
                                        return loginController.cEmailForNew.text
                                                    .isNotEmpty &&
                                                loginController
                                                    .isEmailValidated &&
                                                _hasFocusForEmail
                                            ? Container(
                                                margin:
                                                    EdgeInsets.only(right: 20),
                                                height: 18,
                                                width: 18,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Theme.of(context)
                                                      .primaryColor,
                                                ),
                                                child: Center(
                                                  child: Container(
                                                    child: Image.asset(
                                                      "assets/images/checked.png",
                                                      height: 06,
                                                    ),
                                                  ),
                                                ),
                                              )
                                            : SizedBox();
                                      },
                                    ));
                              },
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: CommonTextFormField(
                                textInputAction: TextInputAction.next,
                                focusNode: loginController.fPasswordForNew,
                                hintText: "Enter your password",
                                obscureText: !_isPasswordVisible,
                                controller: loginController.cPasswordForNew,
                                onFieldSubmitted: (val) {
                                  // Focus.of(context).requestFocus(loginController.fPassword);
                                  FocusScope.of(context).requestFocus(
                                      loginController.fConfirmPassword);
                                },
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.all(0.0),
                                  // child: ImageIcon(
                                  //   AssetImage('assets/images/icon-lock.png'),
                                  //   color: _hasFocusForPassword ? Theme.of(context).primaryColor : Colors.grey,
                                  //   size: 10,
                                  //   // size: 10,
                                  // ),
                                  child: CommonShaderMaskIcon(
                                    hasFocus: _hasFocusForPassword,
                                    child: Icon(
                                      Icons.lock_outline_rounded,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                suffixIcon: CommonShaderMaskIcon(
                                  hasFocus: _hasFocusForPassword,
                                  child: IconButton(
                                    icon: Icon(
                                      _isPasswordVisible
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _isPasswordVisible =
                                            !_isPasswordVisible;
                                      });
                                    },
                                  ),
                                )),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: CommonTextFormField(
                              focusNode: loginController.fConfirmPassword,
                              hintText: "Confirm password",
                              controller: loginController.cConfirmPassword,
                              obscureText: !_isConfirmPasswordVisible,
                              prefixIcon: Padding(
                                padding: const EdgeInsets.all(0.0),
                                // child: ImageIcon(
                                //   AssetImage('assets/images/icon-lock.png'),
                                //   color: _hasFocusForPassword ? Theme.of(context).primaryColor : Colors.grey,
                                //   size: 10,
                                //   // size: 10,
                                // ),
                                child: CommonShaderMaskIcon(
                                  hasFocus: _hasFocusForConfirmPassword,
                                  child: Icon(
                                    Icons.lock_outline_rounded,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              suffixIcon: CommonShaderMaskIcon(
                                hasFocus: _hasFocusForConfirmPassword,
                                child: IconButton(
                                  icon: Icon(
                                    _isConfirmPasswordVisible
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _isConfirmPasswordVisible =
                                          !_isConfirmPasswordVisible;
                                    });
                                  },
                                ),
                              ),
                            ),
                          ),

                          GetBuilder<ColorController>(
                            builder: (c) {
                              return PrimaryButton(
                                width: Get.width - 120,
                                text: "Create account",
                                margine: EdgeInsets.only(top: 30),
                                voidCallback: () {
                                  // Get.to(() => SignUpSuccessfullScreen());
                                  if (loginController.cEmailForNew.text.isNotEmpty &&
                                      loginController
                                          .cEmailForNew.text.isNotEmpty &&
                                      loginController
                                          .cConfirmPassword.text.isNotEmpty &&
                                      loginController.cPasswordForNew.text ==
                                          loginController
                                              .cConfirmPassword.text &&
                                      loginController.isEmailValidated) {
                                    Get.to(() => AddMoreDataSigUpScreen());
                                  } else if (loginController
                                      .cEmailForNew.text.isEmpty) {
                                    global.showSnackBar(
                                        Text("Please enter email"), false);
                                  } else if (loginController
                                      .cPasswordForNew.text.isEmpty) {
                                    global.showSnackBar(
                                        Text("Please enter password"), false);
                                  } else if (loginController
                                      .cConfirmPassword.text.isEmpty) {
                                    global.showSnackBar(
                                        Text("Please enter confirm password"),
                                        false);
                                  } else if (loginController
                                          .cPasswordForNew.text !=
                                      loginController.cConfirmPassword.text) {
                                    global.showSnackBar(
                                        Text("The passwords do not match"),
                                        false);
                                  } else if (!loginController
                                      .isEmailValidated) {
                                    global.showSnackBar(
                                        Text("Please enter valid email"),
                                        false);
                                  }
                                },
                              );
                            },
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Text(
                              "By clicking continue you agree to the following Terms and Conditions without reservation.",
                              textAlign: TextAlign.center,
                              style:
                                  Theme.of(context).primaryTextTheme.bodySmall,
                            ),
                          )

                          // Padding(
                          //   padding: const EdgeInsets.only(top: 15),
                          //   child: PrimarySecondaryButton(
                          //     width: Get.width,
                          //     primaryText: "Next",
                          //     secondaryText: "Cancel",
                          //   ),
                          // ),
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
                child: SizedBox(),
                // child: Container(
                //   margin: EdgeInsets.only(bottom: 0, top: 0),
                //   child: Row(
                //     mainAxisAlignment: MainAxisAlignment.center,
                //     children: [
                //       CircleAvatar(
                //         backgroundColor: colorController.isDarkMode == false ? Colors.white : Color(0xFF3D3D5D),
                //         radius: 23,
                //         child: Center(
                //           child: Image.asset(
                //             "assets/images/icon-facebook.png",
                //             height: 17,
                //           ),
                //         ),
                //       ),
                //       Padding(
                //         padding: const EdgeInsets.only(left: 15, right: 15),
                //         child: CircleAvatar(
                //           backgroundColor: colorController.isDarkMode == false ? Colors.white : Color(0xFF3D3D5D),
                //           radius: 23,
                //           child: Center(
                //             child: Image.asset(
                //               "assets/images/icon-google.png",
                //               height: 20,
                //             ),
                //           ),
                //         ),
                //       ),
                //       CircleAvatar(
                //         backgroundColor: colorController.isDarkMode == false ? Colors.white : Color(0xFF3D3D5D),
                //         radius: 23,
                //         child: Center(
                //             child: ImageIcon(
                //           AssetImage("assets/images/icon-apple.png"),
                //           color: colorController.isDarkMode == false ? Color(0xFF3D3D5D) : Colors.white,
                //           // size: ,
                //         )),
                //       ),
                //     ],
                //   ),
                // ),
              ),
              Container(
                color: Colors.transparent,
                padding: EdgeInsets.only(
                    bottom: Platform.isAndroid ? 25 : 30, top: 20),
                child: GestureDetector(
                  onTap: () {
                    Get.to(() => const LoginScreen());
                  },
                  child: RichText(
                      text: TextSpan(
                          style:
                              Theme.of(context).primaryTextTheme.displayMedium,
                          text: "Already have an account?",
                          children: [
                        TextSpan(
                          text: " Sign-In",
                          style: Theme.of(context)
                              .primaryTextTheme
                              .displayMedium!
                              .copyWith(color: Theme.of(context).primaryColor),
                        ),
                      ])),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
