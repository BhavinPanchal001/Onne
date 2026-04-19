import 'dart:io';

import 'package:email_validator/email_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/screens/instruction_send_screen.dart';
import 'package:onneai_app/screens/sign_up_screen.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/widgets/common_shadermask_icon.dart';
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  LoginController loginController = Get.find<LoginController>();
  bool _hasFocusForEmail = false;
  bool _hasFocusForPassword = false;
  bool _isPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    loginController.fEmail.addListener(() =>
        setState(() => _hasFocusForEmail = loginController.fEmail.hasFocus));
    loginController.fPassword.addListener(() => setState(
        () => _hasFocusForPassword = loginController.fPassword.hasFocus));
    global.sp = await SharedPreferences.getInstance();
    if (global.sp!.containsKey("email")) {
      loginController.cEmail.text = global.sp!.getString("email") ?? "";
      loginController.isRemembered = true;
      loginController.update();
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
        // resizeToAvoidBottomInset: false,
        backgroundColor: theme.secondaryBlueColor,
        body: Container(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: Get.height),
              // height: Get.height,
              child: IntrinsicHeight(
                child: Column(
                  // mainAxisSize: MainAxisSize.min,
                  // alignment: Alignment.center,
                  // mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                          bottom: Get.height * 0.03, top: Get.height * 0.08),
                      // padding: const EdgeInsets.only(bottom: 020, top: 50),
                      child: GestureDetector(
                        onTap: () {},
                        child: Image.asset(
                          'assets/images/OnniLogoWhite.png',
                          height: 75,
                        ),
                      ),
                    ),
                    Container(
                      width: Get.width,
                      height: Get.height * 0.6,
                      margin: EdgeInsets.only(top: 10, bottom: 0),
                      padding: EdgeInsets.only(
                          left: global.commonPadding,
                          right: global.commonPadding,
                          top: 15,
                          bottom: 0),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50),
                          color: Theme.of(context).primaryColorLight),
                      child: Center(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                "Welcome back",
                                style: Theme.of(context)
                                    .primaryTextTheme
                                    .displayLarge,
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: 15),
                                child: Text(
                                  "Use your credentials below to login",
                                  style: Theme.of(context)
                                      .primaryTextTheme
                                      .titleSmall,
                                ),
                              ),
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
                                        controller: loginController.cEmail,
                                        focusNode: loginController.fEmail,
                                        hintText: "Enter user name",
                                        onFieldSubmitted: (val) {
                                          // Focus.of(context).requestFocus(loginController.fPassword);
                                          FocusScope.of(context).requestFocus(
                                              loginController.fPassword);
                                        },

                                        // prefixIcon: Icon(Icons.add, color: _hasFocus ? Colors.blue : Colors.grey),

                                        // prefixIcon: ImageIcon(
                                        //   AssetImage('assets/images/icon-email.png'),
                                        //   color: _hasFocusForEmail ? Theme.of(context).primaryColor : Colors.grey,
                                        //   // size: 10,
                                        // ),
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
                                            return loginController.cEmail.text
                                                        .isNotEmpty &&
                                                    loginController
                                                        .isEmailValidated &&
                                                    _hasFocusForEmail
                                                ? Container(
                                                    margin: EdgeInsets.only(
                                                        right: 20),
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
                                  controller: loginController.cPassword,
                                  focusNode: loginController.fPassword,
                                  hintText: "Enter your password",
                                  obscureText:
                                      !_isPasswordVisible, // Toggle password visibility
                                  prefixIcon: Padding(
                                    padding: const EdgeInsets.all(0.0),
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
                                  ),
                                ),
                              ),

                              Padding(
                                padding: EdgeInsets.only(top: 20),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    GetBuilder<LoginController>(
                                      builder: (c) {
                                        return GestureDetector(
                                          onTap: () {
                                            if (loginController.isRemembered ==
                                                true) {
                                              loginController.isRemembered =
                                                  false;
                                              loginController.update();
                                            } else {
                                              loginController.isRemembered =
                                                  true;
                                              loginController.update();
                                            }
                                          },
                                          child: Row(
                                            children: [
                                              Container(
                                                height: 19,
                                                width: 19,
                                                decoration: BoxDecoration(
                                                    gradient: global
                                                        .getCommonGradient(),
                                                    color: loginController
                                                            .isRemembered
                                                        ? Theme.of(context)
                                                            .primaryColor
                                                        : Colors.transparent,
                                                    border: Border.all(
                                                        color: Theme.of(context)
                                                            .primaryColor)),
                                                child: loginController
                                                            .isRemembered ==
                                                        true
                                                    ? const Center(
                                                        child: Icon(
                                                          Icons.check,
                                                          color: Colors.white,
                                                          size: 12,
                                                        ),
                                                      )
                                                    : const SizedBox(),
                                              ),
                                              Padding(
                                                padding:
                                                    EdgeInsets.only(left: 10),
                                                child: Text(
                                                  "Remember me",
                                                  style: Theme.of(context)
                                                      .primaryTextTheme
                                                      .labelSmall,
                                                ),
                                              )
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        if (loginController.cEmail.text != "") {
                                          loginController.forgotPassword();
                                        } else {
                                          global.showSnackBar(
                                              Text("Please enter user name"),
                                              false);
                                        }
                                      },
                                      child: Padding(
                                          padding: const EdgeInsets.only(),
                                          // child: ShaderMask(
                                          //   shaderCallback: (bounds) {
                                          //     return global.getCommonGradient().createShader(Rect.fromLTWH(0.0, 0.0, bounds.width, bounds.height));
                                          //   },
                                          //   child: Text(
                                          //     "Forgot password",
                                          //     style: Theme.of(context).primaryTextTheme.labelMedium!.copyWith(fontSize: 25),
                                          //   ),
                                          // ),
                                          child: global.getCommonGradientText(
                                              "Forgot password",
                                              Theme.of(context)
                                                  .primaryTextTheme
                                                  .labelMedium!)),
                                    )
                                  ],
                                ),
                              ),
                              GetBuilder<ColorController>(
                                builder: (c) {
                                  return PrimaryButton(
                                    width: Get.width - 80,
                                    text: "Login into your account",
                                    margine: const EdgeInsets.only(top: 50),
                                    voidCallback: () {
                                      loginController.fEmail.unfocus();
                                      loginController.fPassword.unfocus();
                                      if (loginController.cEmail.text != "") {
                                        loginController.isEmailValidated =
                                            EmailValidator.validate(
                                                loginController.cEmail.text);
                                      }
                                      if (loginController.cEmail.text != "" &&
                                          loginController.cPassword.text !=
                                              "") {
                                        if (loginController.isRemembered) {
                                          global.rememberEmail(
                                              loginController.cEmail.text);
                                        } else {
                                          global.sp!.remove("email");
                                        }
                                        loginController.checkUserExist();
                                      } else if (loginController.cEmail.text ==
                                          "") {
                                        // global.showOnlyLoaderDialog(context);
                                        global.showSnackBar(
                                            Text("Please enter user name"),
                                            false);
                                      } else if (loginController
                                              .cPassword.text ==
                                          "") {
                                        global.showSnackBar(
                                            Text("Please enter password"),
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
                    Expanded(child: SizedBox()
                        // child: Padding(
                        //   padding: const EdgeInsets.only(),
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
                          loginController.clearSignupForm();
                          Get.to(() => SignUpScreen());
                        },
                        child: RichText(
                            text: TextSpan(
                                style: Theme.of(context)
                                    .primaryTextTheme
                                    .displayMedium,
                                text: "Don't have an account?",
                                children: [
                              TextSpan(
                                text: " Sign-Up",
                                style: Theme.of(context)
                                    .primaryTextTheme
                                    .displayMedium!
                                    .copyWith(
                                        color: Theme.of(context).primaryColor),
                              ),
                            ])),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
