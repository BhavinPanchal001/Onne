import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/screens/add_match_user_screen.dart';
import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/screens/compatibility_screen.dart';
import 'package:onneai_app/screens/invitation_successfull_screen.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/widgets/common_curve.dart';
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/common_shadermask_icon.dart';
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/common_match_user_widget.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';
import 'package:onneai_app/widgets/primary_secondary_button.dart';

// ignore: must_be_immutable
class ChangePasswordScreen extends StatefulWidget {
  // ChangePasswordScreen({super.key, a, o}) : super(a: a, o: o, r: 'ChangePasswordScreen');
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  SplashController splashController = Get.put(SplashController());
  ColorController colorController = Get.find<ColorController>();
  LoginController loginController = Get.find<LoginController>();
  bool _hasFocusForCurrentEmail = false;
  bool _hasFocusForNewEmail = false;
  bool _hasFocusForConfirmNewEmail = false;
  LifeCycleController lifeCycleController = Get.put(LifeCycleController());
  bool _isCurrentPasswordVisible = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    init();
  }

  void init() {
    loginController.fCurrentEmail
        .addListener(() => setState(() => _hasFocusForCurrentEmail = loginController.fCurrentEmail.hasFocus));
    loginController.fNewPassword
        .addListener(() => setState(() => _hasFocusForNewEmail = loginController.fNewPassword.hasFocus));
    loginController.fConfirmNewPassword
        .addListener(() => setState(() => _hasFocusForConfirmNewEmail = loginController.fConfirmNewPassword.hasFocus));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColorLight,
      body: CommonCurve(
          appbarWidget: Padding(
            padding: EdgeInsets.only(top: 15, left: global.commonPadding, right: global.commonPadding),
            child: Center(
              child: Stack(
                alignment: Alignment.centerLeft,
                // mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Center(
                    child: Container(
                      child: Text(
                        "CHANGE PASSWORD",
                        style: Theme.of(context).appBarTheme.titleTextStyle!.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    child: GestureDetector(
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
                  ),
                ],
              ),
            ),
          ),
          child: GetBuilder<MatchController>(
            builder: (C) {
              return Padding(
                padding: EdgeInsets.only(
                    bottom: global.commonPadding, left: global.commonPadding, right: global.commonPadding, top: 35),
                child: LayoutBuilder(builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            "Your password must be at least 6 characters and should include a combination of numbers, letters and special characters (!\$@%).",
                            style: Theme.of(context).primaryTextTheme.labelSmall,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 35),
                            child: GetBuilder<LoginController>(
                              builder: (C) {
                                return CommonTextFormField(
                                    textInputAction: TextInputAction.next,
                                    onChanged: (val) {},
                                    obscureText: !_isCurrentPasswordVisible,
                                    controller: loginController.cCurrentPassword,
                                    focusNode: loginController.fCurrentEmail,
                                    hintText: global.user!.lastPasswordUpdatedDateTime != null
                                        ? "Current password (Updated ${global.formatDateByLocale(global.user!.lastPasswordUpdatedDateTime!, context)})"
                                        :
                                        // "Current password (Updated ${global.formatDateByLocale(DateTime.now(), context)})",
                                        "Current password",
                                    onFieldSubmitted: (val) {
                                      FocusScope.of(context).requestFocus(loginController.fNewPassword);
                                    },
                                    prefixIcon: Icon(
                                      Icons.lock_outline_rounded,
                                      size: 18,
                                      color: _hasFocusForCurrentEmail
                                          ? Theme.of(context).primaryColor
                                          : colorController.isDarkMode == false
                                              ? Color(0xFF8A8D90)
                                              : Color(0xFF8A8D90),
                                    ),
                                    suffixIcon: CommonShaderMaskIcon(
                                      hasFocus: _hasFocusForCurrentEmail,
                                      child: IconButton(
                                        icon: Icon(
                                          _isCurrentPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _isCurrentPasswordVisible = !_isCurrentPasswordVisible;
                                          });
                                        },
                                      ),
                                    ));
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: GetBuilder<LoginController>(
                              builder: (C) {
                                return CommonTextFormField(
                                    obscureText: !_isPasswordVisible,
                                    textInputAction: TextInputAction.next,
                                    onChanged: (val) {},
                                    controller: loginController.cNewPassword,
                                    focusNode: loginController.fNewPassword,
                                    hintText: "New password",
                                    onFieldSubmitted: (val) {
                                      FocusScope.of(context).requestFocus(loginController.fConfirmNewPassword);
                                    },
                                    prefixIcon: Icon(
                                      Icons.lock_outline_rounded,
                                      size: 18,
                                      color: _hasFocusForNewEmail
                                          ? Theme.of(context).primaryColor
                                          : colorController.isDarkMode == false
                                              ? Color(0xFF8A8D90)
                                              : Color(0xFF8A8D90),
                                    ),
                                    suffixIcon: CommonShaderMaskIcon(
                                      hasFocus: _hasFocusForNewEmail,
                                      child: IconButton(
                                        icon: Icon(
                                          _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _isPasswordVisible = !_isPasswordVisible;
                                          });
                                        },
                                      ),
                                    ));
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: GetBuilder<LoginController>(
                              builder: (C) {
                                return CommonTextFormField(
                                    textInputAction: TextInputAction.done,
                                    obscureText: !_isConfirmPasswordVisible,
                                    onChanged: (val) {},
                                    controller: loginController.cConfirmNewPassword,
                                    focusNode: loginController.fConfirmNewPassword,
                                    hintText: "Re-try new password",
                                    // onFieldSubmitted: (val) {
                                    //   FocusScope.of(context).requestFocus(loginController.fPassword);
                                    // },
                                    prefixIcon: Icon(
                                      Icons.lock_outline_rounded,
                                      size: 18,
                                      color: _hasFocusForConfirmNewEmail
                                          ? Theme.of(context).primaryColor
                                          : colorController.isDarkMode == false
                                              ? Color(0xFF8A8D90)
                                              : Color(0xFF8A8D90),
                                    ),
                                    suffixIcon: CommonShaderMaskIcon(
                                      hasFocus: _hasFocusForConfirmNewEmail,
                                      child: IconButton(
                                        icon: Icon(
                                          _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                                          });
                                        },
                                      ),
                                    ));
                              },
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              loginController.forgotPassword(email: global.user!.userName);
                            },
                            child: Padding(
                              padding: EdgeInsets.only(top: 15),
                              // child: Text(
                              //   "Forgot password?",
                              //   style: Theme.of(context).primaryTextTheme.labelMedium,
                              // ),
                              child: global.getCommonGradientText(
                                  "Forgot password?", Theme.of(context).primaryTextTheme.labelMedium!),
                            ),
                          ),
                          // Padding(
                          //   padding: const EdgeInsets.only(top: 25),
                          //   child: GetBuilder<LoginController>(
                          //     builder: (c) {
                          //       return GestureDetector(
                          //         onTap: () {
                          //           if (loginController.isRemembered == true) {
                          //             loginController.isRemembered = false;
                          //             loginController.update();
                          //           } else {
                          //             loginController.isRemembered = true;
                          //             loginController.update();
                          //           }
                          //         },
                          //         child: Row(
                          //           children: [
                          //             Container(
                          //               height: 19,
                          //               width: 19,
                          //               decoration: BoxDecoration(color: loginController.isRemembered ? Theme.of(context).primaryColor : Colors.transparent, border: Border.all(color: Theme.of(context).primaryColor)),
                          //               child: loginController.isRemembered == true
                          //                   ? const Center(
                          //                       child: Icon(
                          //                         Icons.check,
                          //                         color: Colors.white,
                          //                         size: 12,
                          //                       ),
                          //                     )
                          //                   : const SizedBox(),
                          //             ),
                          //             Expanded(
                          //               child: Padding(
                          //                 padding: EdgeInsets.only(left: 10),
                          //                 child: Text(
                          //                   "Log out of other devices. Choose this if someone else used your account.",
                          //                   style: Theme.of(context).primaryTextTheme.labelSmall!.copyWith(fontSize: 12),
                          //                 ),
                          //               ),
                          //             )
                          //           ],
                          //         ),
                          //       );
                          //     },
                          //   ),
                          // ),
                          PrimaryButton(
                            isDisable: false,
                            voidCallback: () {
                              // global.showSnackBar(
                              //   Text("Email sent to Kevin.Dalvi@example.com with instructions to reset your password."),
                              //   Image.asset(
                              //     "assets/images/warning.png",
                              //     height: 20,
                              //   ),
                              // );
                              if (loginController.cCurrentPassword.text != "" &&
                                  loginController.cNewPassword.text != "" &&
                                  loginController.cConfirmNewPassword.text != "" &&
                                  (loginController.cConfirmNewPassword.text == loginController.cNewPassword.text)) {
                                loginController.changePassword();
                              } else if (loginController.cCurrentPassword.text == "") {
                                global.showSnackBar(Text("Please enter current password"), false);
                              } else if (loginController.cNewPassword.text == "") {
                                global.showSnackBar(Text("Please enter new password"), false);
                              } else if (loginController.cNewPassword.text == "") {
                                global.showSnackBar(Text("Please enter confirm new password"), false);
                              } else if (loginController.cConfirmNewPassword.text !=
                                  loginController.cNewPassword.text) {
                                global.showSnackBar(Text("The passwords do not match"), false);
                              }
                            },
                            width: Get.width,
                            margine: EdgeInsets.only(top: 20),
                            text: "Change password",
                          )
                        ],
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
