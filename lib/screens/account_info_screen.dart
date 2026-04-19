import 'package:email_validator/email_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:onneai_app/controllers/account_info_controller.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/models/place_sugesssion_model.dart';
import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/widgets/common_curve.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/common_drop_down_widget.dart';
import 'package:onneai_app/widgets/common_shadermask_icon.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';
import 'package:onneai_app/widgets/primary_button.dart';

// ignore: must_be_immutable
class AccountInfoScreen extends StatefulWidget {
  // AccountInfoScreen({super.key, a, o}) : super(a: a, o: o, r: 'AccountInfoScreen');
  const AccountInfoScreen({super.key});

  @override
  State<AccountInfoScreen> createState() => _AccountInfoScreenState();
}

class _AccountInfoScreenState extends State<AccountInfoScreen> {
  SplashController splashController = Get.put(SplashController());
  ColorController colorController = Get.find<ColorController>();
  List<Map<String, dynamic>> places = [];
  AccountInfoController accountInfoController = Get.find<AccountInfoController>();

  LifeCycleController lifeCycleController = Get.put(LifeCycleController());
  bool _hasFocusForName = false;

  bool _hasFocusForBirthPlace = false;
  bool _hasFocusForBirthDate = false;
  bool _hasFocusForBirthTime = false;
  bool _hasFocusForGender = false;
  bool _hasFocusForEmail = false;
  String selectedPlaceText = '';
  APIHelper apiHelper = APIHelper();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      accountInfoController.fPersonName
          .addListener(() => setState(() => _hasFocusForName = accountInfoController.fPersonName.hasFocus));
      accountInfoController.fTypeAhead
          .addListener(() => setState(() => _hasFocusForBirthPlace = accountInfoController.fTypeAhead.hasFocus));
      accountInfoController.fBirthDate
          .addListener(() => setState(() => _hasFocusForBirthDate = accountInfoController.fBirthDate.hasFocus));
      accountInfoController.fBirthTime
          .addListener(() => setState(() => _hasFocusForBirthTime = accountInfoController.fBirthTime.hasFocus));
      accountInfoController.fGender
          .addListener(() => setState(() => _hasFocusForGender = accountInfoController.fGender.hasFocus));
      accountInfoController.fEmail
          .addListener(() => setState(() => _hasFocusForEmail = accountInfoController.fEmail.hasFocus));
      places.add(
          {"placeName": accountInfoController.cTypeAhead.text, "placeId": accountInfoController.selectedBirthPlaceId});
      setState(() {});
    });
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
                        "ACCOUNT INFORMATION",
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
                  child: LayoutBuilder(builder: (context, constrants) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: constrants.maxHeight),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 35),
                              child: GetBuilder<AccountInfoController>(
                                builder: (C) {
                                  return CommonTextFormField(
                                    textInputAction: TextInputAction.next,
                                    textCapitalization: TextCapitalization.words,
                                    onChanged: (val) {},
                                    controller: accountInfoController.cPersonName,
                                    focusNode: accountInfoController.fPersonName,
                                    hintText: "Enter your name",

                                    // prefixIcon: ShaderMask(
                                    //     shaderCallback: (bounds) {
                                    //       return LinearGradient(
                                    //               colors: _hasFocusForName
                                    //                   ? theme.availableColors.where((element) => element['colorName'] == colorController.selectedColor).first['gradientColors'].isNotEmpty
                                    //                       ? theme.availableColors.where((element) => element['colorName'] == colorController.selectedColor).first['gradientColors']
                                    //                       : [theme.availableColors.where((element) => element['colorName'] == colorController.selectedColor).first['colorCode'], theme.availableColors.where((element) => element['colorName'] == colorController.selectedColor).first['colorCode']]
                                    //                   : [const Color(0xFF8A8D90), const Color(0xFF8A8D90)],
                                    //               begin: Alignment.topLeft,
                                    //               end: Alignment.bottomRight,
                                    //               stops: [0.1621, 1.0003],
                                    //               transform: GradientRotation(221.7 * (3.141592653589793 / 180.0)))
                                    //           .createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height));
                                    //     },
                                    //     child: Icon(
                                    //       Icons.person_outline_sharp, size: 20,
                                    //       // color: _hasFocusForName ? Theme.of(context).primaryColor : const Color(0xFF8A8D90)
                                    //       color: Colors.white,
                                    //     )),
                                    prefixIcon: CommonShaderMaskIcon(
                                      hasFocus: _hasFocusForName,
                                      child: Icon(
                                        Icons.person_outline_sharp, size: 20,
                                        // color: _hasFocusForName ? Theme.of(context).primaryColor : const Color(0xFF8A8D90)
                                        color: Colors.white,
                                      ),
                                    ),
                                    onFieldSubmitted: (val) {
                                      // Focus.of(context).requestFocus(loginController.fPassword);
                                      FocusScope.of(context).requestFocus(accountInfoController.fEmail);
                                    },
                                  );
                                },
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: GetBuilder<AccountInfoController>(
                                builder: (C) {
                                  return CommonTextFormField(
                                      textInputAction: TextInputAction.done,
                                      // textCapitalization: TextCapitalization.words,
                                      onChanged: (val) {
                                        accountInfoController.isEmailValidated = EmailValidator.validate(val!);
                                        accountInfoController.update();
                                      },
                                      controller: accountInfoController.cEmail,
                                      focusNode: accountInfoController.fEmail,
                                      hintText: "Enter your email",
                                      prefixIcon: CommonShaderMaskIcon(
                                        hasFocus: _hasFocusForEmail,
                                        child: Icon(
                                          Icons.mail_outline,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                      ));
                                },
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: CommonTextFormField(
                                focusNode: accountInfoController.fBirthDate,
                                hintText: "Date of Birth",
                                controller: accountInfoController.cBirthdate,
                                readOnly: true,
                                onTap: () {
                                  Locale locale = Localizations.localeOf(context);
                                  accountInfoController.selectDate(context);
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
                                    hasFocus: _hasFocusForBirthDate,
                                    child: Icon(Icons.calendar_month, size: 18, color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: CommonTextFormField(
                                hintText: "Time of Birth",
                                focusNode: accountInfoController.fBirthTime,
                                controller: accountInfoController.cBirthTime,
                                readOnly: true,
                                onTap: () {
                                  accountInfoController.selectTime(context);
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
                                      hasFocus: _hasFocusForBirthTime,
                                      child: Icon(
                                        Icons.access_time,
                                        size: 18,
                                        color: Colors.white,
                                      )),
                                ),
                              ),
                            ),
                            Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child:
                                    //  CommonTextFormField(
                                    //   focusNode: accountInfoController.fBirthPlace,
                                    //   controller: accountInfoController.cBirthPlace,
                                    //   hintText: "Place of Birth",
                                    //   prefixIcon: Padding(
                                    //     padding: const EdgeInsets.all(0.0),
                                    //     // child: ImageIcon(
                                    //     //   AssetImage('assets/images/icon-lock.png'),
                                    //     //   color: _hasFocusForPassword ? Theme.of(context).primaryColor : Colors.grey,
                                    //     //   size: 10,
                                    //     //   // size: 10,
                                    //     // ),
                                    //     child: Icon(
                                    //       Icons.lock_outline_rounded,
                                    //       size: 18,
                                    //       color: _hasFocusForBirthPlace
                                    //           ? Theme.of(context).primaryColor
                                    //           : colorController.isDarkMode == false
                                    //               ? const Color(0xFF8A8D90)
                                    //               : const Color(0xFF8A8D90),
                                    //     ),
                                    //   ),
                                    // ),
                                    GetBuilder<AccountInfoController>(builder: (c) {
                                  // accountInfoController.cTypeAhead = accountInfoController.cTypeAhead;
                                  return TypeAheadField<Suggestion>(
                                    // hideOnUnfocus: false,
                                    controller: accountInfoController.cTypeAhead,
                                    focusNode: accountInfoController.fTypeAhead,
                                    // showOnFocus: true,
                                    // hideOnEmpty: accountInfoController.cTypeAhead.text == "" ? true : false,
                                    // suggestionsController: ,
                                    suggestionsCallback: (search) {
                                      if (search != "" && search != selectedPlaceText) {
                                        // return accountInfoController.autoLocation(search);
                                        return apiHelper.getPlaceSuggestions(search, global.googleAPIKey);
                                      } else {
                                        return null;
                                      }
                                      // return null;
                                    },
                                    // listBuilder: (context, children) {
                                    //   return GestureDetector(
                                    //       onTap: () async {
                                    //         await Future.delayed(Duration(seconds: 2));
                                    //         // ignore: use_build_context_synchronously
                                    //         FocusScope.of(context).unfocus();
                                    //         accountInfoController.fTypeAhead.unfocus();
                                    //       },
                                    //       child: children[0]);
                                    // },
                                    builder: (context, controller, focusNode) {
                                      // if (accountInfoController.hideSuggestions) {
                                      //   focusNode.unfocus();
                                      // }
                                      // controller.text = selectedPlaceText;
                                      return Padding(
                                        padding: EdgeInsets.only(),
                                        child: CommonTextFormField(
                                          // focusNode: accountInfoController.fBirthPlace,
                                          // controller: accountInfoController.cBirthPlace,
                                          focusNode: focusNode,
                                          controller: controller,
                                          hintText: "Place of Birth",
                                          prefixIcon: Padding(
                                            padding: const EdgeInsets.all(0.0),
                                            // child: ImageIcon(
                                            //   AssetImage('assets/images/icon-lock.png'),
                                            //   color: _hasFocusForPassword ? Theme.of(context).primaryColor : Colors.grey,
                                            //   size: 10,
                                            //   // size: 10,
                                            // ),
                                            child: CommonShaderMaskIcon(
                                                hasFocus: _hasFocusForBirthPlace,
                                                child: Icon(
                                                  Icons.place,
                                                  size: 18,
                                                  color: Colors.white,
                                                )),
                                          ),
                                        ),
                                      );
                                    },
                                    itemBuilder: (context, Suggestion location) {
                                      return ListTile(
                                        title: Text(location.description),
                                      );
                                    },
                                    emptyBuilder: (context) {
                                      return Center(
                                        child: Text(
                                          "No place found",
                                          style: TextStyle(color: Colors.black),
                                        ),
                                      );
                                      // return SizedBox();
                                    },
                                    loadingBuilder: (context) {
                                      return Center(
                                        child: CircularProgressIndicator(),
                                      );
                                    },
                                    constraints: BoxConstraints(maxHeight: 200),
                                    offset: Offset(0, -250),
                                    decorationBuilder: (context, child) {
                                      return Material(
                                        type: MaterialType.card,
                                        elevation: 4,
                                        borderRadius: BorderRadius.circular(8),
                                        child: child,
                                      );
                                    },
                                    hideOnSelect: true,
                                    onSelected: (city) {
                                      places.add({"placeName": city.description, "placeId": city.placeId});
                                      // accountInfoController.cTypeAhead.text = city.description;
                                      // accountInfoController.update();
                                      accountInfoController.cTypeAhead.text = city.description;
                                      selectedPlaceText = city.description;
                                      accountInfoController.selectedBirthPlaceId = city.placeId;

                                      setState(() {});
                                      // FocusScope.of(context).unfocus();
                                      // searchAndNavigate2(city.name!, city.locationGeoPoint!);
                                      // FocusScope.of(context).unfocus();
                                    },
                                  );
                                })),
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              // child: CommonTextFormField(
                              //   // focusNode: accountInfoController.fPassword,
                              //   hintText: "Select Gender",
                              //   prefixIcon: Padding(
                              //     padding: const EdgeInsets.all(0.0),
                              //     // child: ImageIcon(
                              //     //   AssetImage('assets/images/icon-lock.png'),
                              //     //   color: _hasFocusForPassword ? Theme.of(context).primaryColor : Colors.grey,
                              //     //   size: 10,
                              //     //   // size: 10,
                              //     // ),
                              //     child: Icon(
                              //       Icons.lock_outline_rounded,
                              //       size: 18,
                              //       color: _hasFocusForPassword
                              //           ? Theme.of(context).primaryColor
                              //           : colorController.isDarkMode == false
                              //               ? Color(0xFF8A8D90)
                              //               : Color(0xFF8A8D90),
                              //     ),
                              //   ),
                              // ),
                              child: GetBuilder<AccountInfoController>(builder: (c) {
                                return CommonDropDown(
                                  hint: Row(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(left: 0, right: 15),
                                        child: Icon(
                                          FontAwesomeIcons.neuter,
                                          size: 16,
                                          color: colorController.isDarkMode == false
                                              ? const Color(0xFF8A8D90)
                                              : const Color(0xFF8A8D90),
                                        ),
                                      ),
                                      Text(
                                        "Select Gender",
                                        style: Theme.of(context).primaryTextTheme.headlineSmall,
                                      ),
                                    ],
                                  ),
                                  selectedValue: accountInfoController.selectedGender,
                                  suggestionList: splashController.genderTypes.map((e) => e.text!).toList(),
                                  focusNode: accountInfoController.fGender,
                                  hasFocusForGender: _hasFocusForGender,
                                  onChanged: (p0) {
                                    accountInfoController.selectedGender = p0;
                                    // accountInfoController.update();
                                  },
                                );
                                // return Theme(
                                //   data: Theme.of(context).copyWith(
                                //       // canvasColor: Theme.of(context).primaryColorLight,
                                //       canvasColor: Colors.white),
                                //   child: DropdownButtonFormField(
                                //       padding: EdgeInsets.zero,
                                //       style: TextStyle(color: Get.find<ColorController>().isDarkMode == false ? Color(0xFF151624) : Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                                //       hint: Row(
                                //         children: [
                                //           Padding(
                                //             padding: const EdgeInsets.only(left: 0, right: 15),
                                //             child: Icon(
                                //               FontAwesomeIcons.neuter,
                                //               size: 16,
                                //               color: colorController.isDarkMode == false ? const Color(0xFF8A8D90) : const Color(0xFF8A8D90),
                                //             ),
                                //           ),
                                //           Text(
                                //             "Select Gender",
                                //             style: Theme.of(context).primaryTextTheme.headlineSmall,
                                //           ),
                                //         ],
                                //       ),
                                //       isExpanded: true,
                                //       focusNode: accountInfoController.fGender,
                                //       decoration: InputDecoration(
                                //           enabledBorder: OutlineInputBorder(
                                //             borderSide: BorderSide(color: (colorController.isDarkMode == false ? Color(0xFFD0D1D3) : Color(0xFF474767))),
                                //             borderRadius: BorderRadius.circular(05),
                                //           ),
                                //           focusedBorder: OutlineInputBorder(
                                //             borderSide: BorderSide(color: Theme.of(context).primaryColor),
                                //             borderRadius: BorderRadius.circular(05),
                                //           ),
                                //           filled: true,
                                //           fillColor: (colorController.isDarkMode == false ? Colors.white : Color(0xFF3D3D5D)),
                                //           contentPadding: EdgeInsets.only(
                                //             left: 15,
                                //           )),
                                //       value: accountInfoController.selectedGender,
                                //       icon: Padding(
                                //         padding: const EdgeInsets.only(right: 15),
                                //         child: Icon(
                                //           Icons.keyboard_arrow_down_rounded,
                                //           color: _hasFocusForGender ? Theme.of(context).primaryColor : const Color(0xFF8A8D90),
                                //         ),
                                //       ),
                                //       selectedItemBuilder: (BuildContext context) {
                                //         return accountInfoController.genders.map((value) {
                                //           return Text(
                                //             value,
                                //             style: TextStyle(color: Get.find<ColorController>().isDarkMode == false ? Color(0xFF151624) : Colors.white),
                                //           ); // Keep the selected value appearance unchanged
                                //         }).toList();
                                //       },
                                //       items: accountInfoController.genders.map<DropdownMenuItem<dynamic>>((dynamic value) {
                                //         return DropdownMenuItem<dynamic>(
                                //           value: value,
                                //           child: Container(
                                //             // color: Colors.red,
                                //             padding: const EdgeInsets.only(right: 0),
                                //             child: Text(
                                //               value,
                                //               style: TextStyle(color: Colors.black),
                                //               // style: Get.theme.primaryTextTheme.subtitle1!.copyWith(
                                //               //   fontWeight: FontWeight.normal,
                                //               //   color: Color(0xFF0f2638),
                                //               //   fontSize: 16,
                                //               // ),
                                //             ),
                                //           ),
                                //         );
                                //       }).toList(),
                                //       onChanged: (v) {
                                //         accountInfoController.selectedGender = v;
                                //         accountInfoController.update();
                                //       }),
                                // );
                              }),
                            ),
                            PrimaryButton(
                              margine: EdgeInsets.only(top: 35),
                              width: Get.width,
                              text: "Save changes",
                              voidCallback: () {
                                if (accountInfoController.cPersonName.text != "" &&
                                    accountInfoController.cBirthdate.text != "" &&
                                    accountInfoController.cTypeAhead.text != "" &&
                                    accountInfoController.selectedGender != null &&
                                    accountInfoController.isEmailValidated) {
                                  accountInfoController.cTypeAhead.text = places
                                      .where(
                                          (element) => element["placeId"] == accountInfoController.selectedBirthPlaceId)
                                      .first['placeName'];
                                  accountInfoController.updateAccount(true);
                                } else if (accountInfoController.cPersonName.text == "") {
                                  // global.showSnackBar();
                                  global.showSnackBar(Text("Please enter name"), false);
                                } else if (accountInfoController.cEmail.text == "") {
                                  global.showSnackBar(Text("Please enter your email"), false);
                                } else if (accountInfoController.cBirthdate.text == "") {
                                  global.showSnackBar(Text("Please enter Date of Birth"), false);
                                } else if (accountInfoController.cTypeAhead.text == "") {
                                  global.showSnackBar(Text("Please enter Place of Birth"), false);
                                } else if (accountInfoController.selectedGender == null) {
                                  global.showSnackBar(Text("Please select Gender"), false);
                                } else if (!accountInfoController.isEmailValidated) {
                                  global.showSnackBar(Text("Please enter valid email"), false);
                                }
                              },
                            )
                          ],
                        ),
                      ),
                    );
                  }));
            },
          )),
      bottomNavigationBar: BottomNavScreen(
        currentIndex: Get.find<BottomNavController>().currentIndex,
      ),
    );
  }
}
