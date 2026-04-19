import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/models/location_model.dart';
import 'package:onneai_app/models/place_sugesssion_model.dart';
import 'package:onneai_app/screens/birth_time_selecion_screen.dart';
import 'package:onneai_app/screens/sign_up_screen.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/widgets/common_drop_down_widget.dart';
import 'package:onneai_app/widgets/common_shadermask_icon.dart';
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';
import 'package:onneai_app/widgets/primary_secondary_button.dart';

class AddMoreDataSigUpScreen extends StatefulWidget {
  const AddMoreDataSigUpScreen({super.key});

  @override
  State<AddMoreDataSigUpScreen> createState() => _AddMoreDataSigUpScreenState();
}

class _AddMoreDataSigUpScreenState extends State<AddMoreDataSigUpScreen> {
  LoginController loginController = Get.find<LoginController>();
  bool _hasFocusForName = false;
  bool _hasFocusForPassword = false;
  bool _hasFocusForBirthPlace = false;
  bool _hasFocusForBirthDate = false;
  bool _hasFocusForBirthTime = false;
  bool _hasFocusForGender = false;
  APIHelper apiHelper = APIHelper();

  @override
  void initState() {
    super.initState();
    loginController.fPersonName
        .addListener(() => setState(() => _hasFocusForName = loginController.fPersonName.hasFocus));
    loginController.fTypeAhead
        .addListener(() => setState(() => _hasFocusForBirthPlace = loginController.fTypeAhead.hasFocus));
    loginController.fBirthDate
        .addListener(() => setState(() => _hasFocusForBirthDate = loginController.fBirthDate.hasFocus));
    loginController.fBirthTime
        .addListener(() => setState(() => _hasFocusForBirthTime = loginController.fBirthTime.hasFocus));
    loginController.fGender.addListener(() => setState(() => _hasFocusForGender = loginController.fGender.hasFocus));
  }

  String selectedPlaceText = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // resizeToAvoidBottomInset: false,
      backgroundColor: theme.secondaryBlueColor,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Padding(
            // padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            padding: EdgeInsets.only(),
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                // height: Get.height,
                child: IntrinsicHeight(
                  child: Column(
                    // crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        // padding: const EdgeInsets.only(bottom: 40, top: 75),
                        padding: EdgeInsets.only(bottom: Get.height * 0.03, top: Get.height * 0.08),
                        child: GestureDetector(
                          onTap: () {},
                          child: Image.asset(
                            'assets/images/OnniLogoWhite.png',
                            height: 75,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: Get.width,
                          padding: EdgeInsets.only(
                            left: global.commonPadding,
                            right: global.commonPadding,
                            top: 50,
                          ),
                          decoration: BoxDecoration(
                              borderRadius:
                                  const BorderRadius.only(topLeft: Radius.circular(50), topRight: Radius.circular(50)),
                              color: Theme.of(context).primaryColorLight),
                          child: Padding(
                            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewPadding.bottom),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 15),
                                  child: Text(
                                    "SETUP PROFILE",
                                    style: Theme.of(context).primaryTextTheme.titleSmall,
                                  ),
                                ),
                                Text(
                                  "Just a few more things",
                                  style: Theme.of(context).primaryTextTheme.displayLarge,
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 15),
                                  child: Text(
                                    "Now to get Astrology + AI magic to work, please complete a few more items.",
                                    style: Theme.of(context).primaryTextTheme.titleSmall,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 35),
                                  child: GetBuilder<LoginController>(
                                    builder: (C) {
                                      return CommonTextFormField(
                                        textInputAction: TextInputAction.done,
                                        textCapitalization: TextCapitalization.words,
                                        onChanged: (val) {},
                                        controller: loginController.cPersonName,
                                        focusNode: loginController.fPersonName,
                                        hintText: "Enter your name",

                                        // prefixIcon: Icon(Icons.add, color: _hasFocus ? Colors.blue : Colors.grey),

                                        // prefixIcon: ImageIcon(
                                        //   AssetImage('assets/images/icon-email.png'),
                                        //   color: _hasFocusForName ? Theme.of(context).primaryColor : Colors.grey,
                                        //   // size: 10,
                                        // ),
                                        prefixIcon: CommonShaderMaskIcon(
                                          hasFocus: _hasFocusForName,
                                          child: Icon(
                                            Icons.person_outline_sharp,
                                            size: 20,
                                            color: Colors.white,
                                          ),
                                        ),
                                        // suffixIcon: GetBuilder<LoginController>(
                                        //   builder: (controller) {
                                        //     return loginController.cEmail.text.isNotEmpty && loginController.fEmail.hasFocus
                                        //         ? Transform.scale(
                                        //             scale: loginController.fEmail.hasPrimaryFocus ? 0.5 : 0,
                                        //             child: RawMaterialButton(
                                        //                 shape: CircleBorder(),
                                        //                 elevation: 1,
                                        //                 fillColor: Colors.grey[800],
                                        //                 child: Icon(Icons.close_outlined,
                                        //                     size: 25,
                                        //                     color: Colors.grey.withOpacity(
                                        //                       0.3,
                                        //                     )),
                                        //                 onPressed: () {
                                        //                   loginController.cEmail.clear();
                                        //                   setState(() {
                                        //                     loginController.fEmail.unfocus();
                                        //                   });
                                        //                 }),
                                        //           )
                                        //         : SizedBox();
                                        //   },
                                        // )
                                      );
                                    },
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: CommonTextFormField(
                                    focusNode: loginController.fBirthDate,
                                    hintText: "Date of Birth",
                                    controller: loginController.cBirthdate,
                                    readOnly: true,
                                    onTap: () {
                                      loginController.selectDate(context);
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
                                        child: Icon(
                                          Icons.calendar_month,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: CommonTextFormField(
                                    hintText: "Time of Birth",
                                    focusNode: loginController.fBirthTime,
                                    controller: loginController.cBirthTime,
                                    readOnly: true,
                                    onTap: () {
                                      loginController.selectTime(context);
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
                                        child: Icon(Icons.access_time, size: 18, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child:
                                        //  CommonTextFormField(
                                        //   focusNode: loginController.fBirthPlace,
                                        //   controller: loginController.cBirthPlace,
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
                                        GetBuilder<LoginController>(builder: (c) {
                                      loginController.cTypeAhead = loginController.cTypeAhead;
                                      return TypeAheadField<Suggestion>(
                                        // hideOnUnfocus: false,
                                        controller: loginController.cTypeAhead,
                                        focusNode: loginController.fTypeAhead,
                                        // showOnFocus: true,
                                        // hideOnEmpty: loginController.cTypeAhead.text == "" ? true : false,
                                        // suggestionsController: ,
                                        suggestionsCallback: (search) {
                                          if (search != "" && search != selectedPlaceText) {
                                            // return loginController.autoLocation(search);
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
                                        //         loginController.fTypeAhead.unfocus();
                                        //       },
                                        //       child: children[0]);
                                        // },
                                        builder: (context, controller, focusNode) {
                                          // if (loginController.hideSuggestions) {
                                          //   focusNode.unfocus();
                                          // }
                                          controller.text = selectedPlaceText;
                                          return Padding(
                                            padding: EdgeInsets.only(),
                                            child: CommonTextFormField(
                                              // focusNode: loginController.fBirthPlace,
                                              // controller: loginController.cBirthPlace,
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
                                                  child: Icon(Icons.place, size: 18, color: Colors.white),
                                                ),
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
                                        hideOnSelect: false,
                                        onSelected: (city) {
                                          loginController.cTypeAhead.text = city.description;
                                          loginController.update();
                                          selectedPlaceText = city.description;
                                          loginController.selectedBirthPlaceId = city.placeId;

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
                                  //   // focusNode: loginController.fPassword,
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
                                  child: GetBuilder<LoginController>(builder: (c) {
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
                                      selectedValue: loginController.selectedGender,
                                      suggestionList:
                                          Get.find<SplashController>().genderTypes.map((e) => e.text!).toList(),
                                      focusNode: loginController.fGender,
                                      hasFocusForGender: _hasFocusForGender,
                                      onChanged: (p0) {
                                        loginController.selectedGender = p0;
                                        // loginController.update();
                                      },
                                    );
                                    // return Container(
                                    //   width: Get.width,
                                    //   height: 45,
                                    //   padding: EdgeInsets.only(left: loginController.selectedGender != null ? 15 : 0),
                                    //   decoration: BoxDecoration(borderRadius: BorderRadius.circular(5), color: colorController.isDarkMode == false ? null : const Color(0xFF3D3D5D), border: Border.all(color: colorController.isDarkMode == false ? const Color(0xFFD0D1D3) : const Color(0xFF474767))),
                                    //   child: DropdownButton(
                                    //       style: TextStyle(color: Get.find<ColorController>().isDarkMode == false ? Color(0xFF151624) : Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                                    //       hint: Row(
                                    //         children: [
                                    //           Padding(
                                    //             padding: const EdgeInsets.only(left: 15, right: 15),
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
                                    //       underline: const Icon(
                                    //         Icons.add,
                                    //         size: 0,
                                    //       ),
                                    //       value: loginController.selectedGender,
                                    //       icon: Padding(
                                    //         padding: const EdgeInsets.only(right: 15),
                                    //         child: Icon(
                                    //           Icons.keyboard_arrow_down_rounded,
                                    //           color: colorController.isDarkMode == false ? const Color(0xFF8A8D90) : const Color(0xFF8A8D90),
                                    //         ),
                                    //       ),
                                    //       items: loginController.genders.map<DropdownMenuItem<dynamic>>((String value) {
                                    //         return DropdownMenuItem<dynamic>(
                                    //           value: value,
                                    //           child: Padding(
                                    //             padding: const EdgeInsets.only(right: 50),
                                    //             child: Text(
                                    //               value,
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
                                    //         loginController.selectedGender = v;
                                    //         loginController.update();
                                    //       }),
                                    // );
                                  }),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        color: Theme.of(context).primaryColorLight,
        margin: EdgeInsets.only(top: 0, bottom: Platform.isIOS ? 15 : 0),
        padding: const EdgeInsets.only(bottom: 15, left: 25, right: 25, top: 15),
        child: PrimarySecondaryButton(
          width: Get.width,
          primaryText: "Next",
          secondaryText: "Back",
          voidCallbackForSecondaryButton: () {
            Get.back();
          },
          voidCallbackForPrimaryButton: () {
            if (loginController.cPersonName.text != "" &&
                loginController.cBirthdate.text != "" &&
                loginController.cTypeAhead.text != "" &&
                loginController.selectedGender != null) {
              if (loginController.selectedBirthTime != null) {
                loginController.signup();
              } else {
                Get.to(() => const BirthTimeSelectionScreen());
              }
            } else if (loginController.cPersonName.text == "") {
              global.showSnackBar(Text("Please enter your name"), false);
            } else if (loginController.cBirthdate.text == "") {
              global.showSnackBar(Text("Please enter Date of Birth"), false);
            } else if (loginController.cTypeAhead.text == "") {
              global.showSnackBar(Text("Please enter Place of Birth"), false);
            } else if (loginController.selectedGender == null) {
              global.showSnackBar(Text("Please select Gender"), false);
            }

            // Get.to(() => const BirthTimeSelectionScreen());
          },
        ),
      ),
    );
  }
}
