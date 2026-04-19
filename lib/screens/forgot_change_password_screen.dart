import 'package:email_validator/email_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/screens/change_password_success_screen.dart';
import 'package:onneai_app/screens/instruction_send_screen.dart';
import 'package:onneai_app/screens/login_screen.dart';
import 'package:onneai_app/screens/sign_up_screen.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/widgets/common_shadermask_icon.dart';
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ForgotChangePasswordScreen extends StatefulWidget {
  final String token;
  const ForgotChangePasswordScreen({super.key, required this.token});

  @override
  State<ForgotChangePasswordScreen> createState() => _ForgotChangePasswordScreenState();
}

class _ForgotChangePasswordScreenState extends State<ForgotChangePasswordScreen> {
  LoginController loginController = Get.find<LoginController>();
  bool _hasFocusForNewPassword = false;
  bool _hasFocusForConfirmPassword = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    loginController.cNewPasswordForForgotChange.text = '';
    loginController.cConfirmPasswordForForgotChange.text = '';
    loginController.fNewPasswordForgotChange
        .addListener(() => setState(() => _hasFocusForNewPassword = loginController.fNewPasswordForgotChange.hasFocus));
    loginController.fConfirmPasswordForgotChange.addListener(
        () => setState(() => _hasFocusForConfirmPassword = loginController.fConfirmPasswordForgotChange.hasFocus));
    global.sp = await SharedPreferences.getInstance();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        // resizeToAvoidBottomInset: false,
        backgroundColor: theme.secondaryBlueColor,
        body: Container(
          child: LayoutBuilder(builder: (context, constraints) {
            return SingleChildScrollView(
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
                        padding: EdgeInsets.only(bottom: Get.height * 0.03, top: Get.height * 0.08),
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
                            left: global.commonPadding, right: global.commonPadding, top: 15, bottom: 0),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50), color: Theme.of(context).primaryColorLight),
                        child: Center(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  margin: EdgeInsets.only(bottom: 35),
                                  height: 80,
                                  width: 80,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle, color: Theme.of(context).primaryColor.withOpacity(0.1)),
                                  child: Center(
                                    child: Image.asset(
                                      "assets/images/lock 01.png",
                                      height: 40,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                  ),
                                ),
                                Text(
                                  "Reset Password",
                                  style: Theme.of(context).primaryTextTheme.displayLarge,
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 15),
                                  child: Text(
                                    "Reset your account password",
                                    style: Theme.of(context).primaryTextTheme.titleSmall,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 35),
                                  child: GetBuilder<LoginController>(
                                    builder: (C) {
                                      return CommonTextFormField(
                                          textInputAction: TextInputAction.next,
                                          onChanged: (val) {
                                            loginController.isEmailValidated = EmailValidator.validate(val!);
                                            loginController.update();
                                          },
                                          controller: loginController.cNewPasswordForForgotChange,
                                          focusNode: loginController.fNewPasswordForgotChange,
                                          obscureText: !_isPasswordVisible,
                                          hintText: "New password*",
                                          onFieldSubmitted: (val) {
                                            // Focus.of(context).requestFocus(loginController.fPassword);
                                            FocusScope.of(context)
                                                .requestFocus(loginController.fConfirmPasswordForgotChange);
                                          },

                                          // prefixIcon: Icon(Icons.add, color: _hasFocus ? Colors.blue : Colors.grey),

                                          // prefixIcon: ImageIcon(
                                          //   AssetImage('assets/images/icon-email.png'),
                                          //   color: _hasFocusForEmail ? Theme.of(context).primaryColor : Colors.grey,
                                          //   // size: 10,
                                          // ),
                                          prefixIcon: Icon(
                                            Icons.lock_outline_rounded,
                                            size: 18,
                                            color: _hasFocusForNewPassword
                                                ? Theme.of(context).primaryColor
                                                : Color(0xFF8A8D90),
                                          ),
                                          suffixIcon: CommonShaderMaskIcon(
                                            hasFocus: _hasFocusForNewPassword,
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
                                  padding: EdgeInsets.only(top: 10),
                                  child: CommonTextFormField(
                                    controller: loginController.cConfirmPasswordForForgotChange,
                                    focusNode: loginController.fConfirmPasswordForgotChange,
                                    obscureText: !_isConfirmPasswordVisible,
                                    hintText: "Re-enter new password*",
                                    prefixIcon: Padding(
                                      padding: const EdgeInsets.all(0.0),
                                      // child: ImageIcon(
                                      //   AssetImage('assets/images/icon-lock.png'),
                                      //   color: _hasFocusForPassword ? Theme.of(context).primaryColor : Colors.grey,
                                      //   size: 10,
                                      //   // size: 10,
                                      // ),
                                      child: Icon(
                                        Icons.lock_outline_rounded,
                                        size: 18,
                                        color: _hasFocusForConfirmPassword
                                            ? Theme.of(context).primaryColor
                                            : colorController.isDarkMode == false
                                                ? Color(0xFF8A8D90)
                                                : Color(0xFF8A8D90),
                                      ),
                                    ),
                                    suffixIcon: CommonShaderMaskIcon(
                                      hasFocus: _hasFocusForConfirmPassword,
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
                                    ),
                                  ),
                                ),

                                Container(
                                  padding: EdgeInsets.only(
                                    top: 40,
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // GestureDetector(
                                      //   onTap: () {
                                      //     global.showSnackBar(
                                      //         Text(
                                      //             "If you didn’t receive the password reset email, please check your spam folder or request a new one from the Sign-In screen."),
                                      //         true);
                                      //   },
                                      //   child: Text(
                                      //     "I didn’t receive the email",
                                      //     style: Theme.of(context).primaryTextTheme.labelMedium,
                                      //   ),
                                      // ),
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 10),
                                        child: GestureDetector(
                                          onTap: () {
                                            Get.to(() => const LoginScreen());
                                            Get.find<LoginController>().cPassword.clear();
                                            // Get.find<LoginController>().logout();
                                          },
                                          child: Padding(
                                            padding: EdgeInsets.only(top: 10),
                                            child: RichText(
                                                text: TextSpan(
                                                    style: Theme.of(context).primaryTextTheme.displayMedium!.copyWith(
                                                        color: colorController.isDarkMode!
                                                            ? Color(0xFFFDFEFF)
                                                            : theme.secondaryBlueColor),
                                                    text: "Back to ",
                                                    children: [
                                                  TextSpan(
                                                    text: "Sign-In",
                                                    style: Theme.of(context)
                                                        .primaryTextTheme
                                                        .displayMedium!
                                                        .copyWith(color: Theme.of(context).primaryColor),
                                                  ),
                                                ])),
                                          ),
                                        ),
                                      )
                                    ],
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
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              PrimaryButton(
                                voidCallback: () {
                                  // Get.to(() =>
                                  //     const LoginScreen());
                                  if (loginController.cNewPasswordForForgotChange.text != "") {
                                    if (loginController.cNewPasswordForForgotChange.text ==
                                        loginController.cConfirmPasswordForForgotChange.text) {
                                      loginController.resetPassword(
                                          global.sp!.getString("emailForForgotPassword") ?? global.user?.userName ?? "",
                                          loginController.cNewPasswordForForgotChange.text,
                                          widget.token);
                                    } else {
                                      global.showSnackBar(Text("Passwords do not match"), false);
                                    }
                                  } else {
                                    global.showSnackBar(Text("Please enter password"), false);
                                  }
                                },
                                width: Get.width - 160,
                                text: "Reset Password",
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
          }),
        ),
      ),
    );
  }
}
