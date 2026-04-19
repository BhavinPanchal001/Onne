import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/models/place_sugesssion_model.dart';
import 'package:onneai_app/screens/birth_time_selecion_screen.dart';
import 'package:onneai_app/screens/sign_up_screen.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/widgets/common_circalavatar.dart';
import 'package:onneai_app/widgets/common_drop_down_widget.dart';
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';
import 'package:onneai_app/widgets/primary_secondary_button.dart';

class AddMatchUserScreen extends StatefulWidget {
  const AddMatchUserScreen({super.key});

  @override
  State<AddMatchUserScreen> createState() => _AddMatchUserScreenState();
}

class _AddMatchUserScreenState extends State<AddMatchUserScreen> {
  MatchController matchController = Get.find<MatchController>();
  bool _hasFocusForName = false;
  bool _hasFocusForPassword = false;
  bool _hasFocusForGender = false;
  bool _hasFocusForBirthPlace = false;
  bool _hasFocusForBirthDate = false;
  bool _hasFocusForBirthTime = false;
  String selectedPlaceText = '';

  @override
  void initState() {
    super.initState();
    matchController.clearForm();
    matchController.fPersonName.addListener(() => setState(() => _hasFocusForName = matchController.fPersonName.hasFocus));
    matchController.fTypeAhead.addListener(() => setState(() => _hasFocusForBirthPlace = matchController.fTypeAhead.hasFocus));
    matchController.fBirthDate.addListener(() => setState(() => _hasFocusForBirthDate = matchController.fBirthDate.hasFocus));
    matchController.fBirthTime.addListener(() => setState(() => _hasFocusForBirthTime = matchController.fBirthTime.hasFocus));
    matchController.fGender.addListener(() => setState(() => _hasFocusForGender = matchController.fGender.hasFocus));
  }

  APIHelper apiHelper = APIHelper();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // resizeToAvoidBottomInset: false,
      // backgroundColor: Get.find<ColorController>().secondaryBlueColor,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              Container(
                color: theme.secondaryBlueColor,
                height: Get.height / 2,
              ),
              SingleChildScrollView(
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
                            padding: EdgeInsets.only(left: global.commonPadding, right: global.commonPadding, top: 50),
                            decoration: BoxDecoration(borderRadius: const BorderRadius.only(topLeft: Radius.circular(50), topRight: Radius.circular(50)), color: Theme.of(context).primaryColorLight),
                            child: Padding(
                              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewPadding.bottom),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 15),
                                    child: Text(
                                      "ONNE MATCH",
                                      style: Theme.of(context).primaryTextTheme.titleSmall,
                                    ),
                                  ),
                                  Text(
                                    "Add Information",
                                    style: Theme.of(context).primaryTextTheme.displayLarge,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 15),
                                    child: Text(
                                      "Please complete the following information about you match to assess compatibility.",
                                      style: Theme.of(context).primaryTextTheme.titleSmall,
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(top: 25),
                                    child: GestureDetector(
                                      onTap: () {
                                        matchController.imagePickerForAddNewMatch(context);
                                      },
                                      child: GetBuilder<MatchController>(builder: (c) {
                                        // return CommonCircalAvatar(
                                        //   height: 95,
                                        //   width: 95,
                                        //   personIconSize: 50,
                                        //   image: "",
                                        //   file: matchController.profilePic,
                                        // );
                                        return Container(
                                          height: 95,
                                          width: 95,
                                          // radius: 25,
                                          decoration: BoxDecoration(shape: BoxShape.circle, color: matchController.profilePic == null ? Color(0xFFDFE0E1) : Theme.of(context).primaryColor),
                                          child: matchController.profilePic != null
                                              ? ClipOval(child: Image.file(matchController.profilePic!))
                                              : Center(
                                                  child: Image.asset(
                                                  "assets/images/galaryImage.png",
                                                  height: 30,
                                                )),
                                        );
                                      }),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 35),
                                    child: GetBuilder<MatchController>(
                                      builder: (C) {
                                        return CommonTextFormField(
                                          onChanged: (val) {
                                            matchController.cPersonName.text = val!;
                                            matchController.update();
                                          },
                                          controller: matchController.cPersonName,
                                          focusNode: matchController.fPersonName,
                                          hintText: "Enter your name",

                                          // prefixIcon: Icon(Icons.add, color: _hasFocus ? Colors.blue : Colors.grey),

                                          // prefixIcon: ImageIcon(
                                          //   AssetImage('assets/images/icon-email.png'),
                                          //   color: _hasFocusForName ? Theme.of(context).primaryColor : Colors.grey,
                                          //   // size: 10,
                                          // ),
                                          prefixIcon: Icon(
                                            Icons.mail_outline,
                                            size: 18,
                                            color: _hasFocusForName
                                                ? Theme.of(context).primaryColor
                                                : colorController.isDarkMode == false
                                                    ? const Color(0xFF8A8D90)
                                                    : const Color(0xFF8A8D90),
                                          ),
                                          // suffixIcon: GetBuilder<matchController>(
                                          //   builder: (controller) {
                                          //     return matchController.cPersonName.text.isNotEmpty && matchController.fEmail.hasFocus
                                          //         ? Transform.scale(
                                          //             scale: matchController.fEmail.hasPrimaryFocus ? 0.5 : 0,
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
                                          //                   matchController.cPersonName.clear();
                                          //                   setState(() {
                                          //                     matchController.fEmail.unfocus();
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
                                      hintText: "Date of Birth",
                                      controller: matchController.cBirthDate,
                                      focusNode: matchController.fBirthDate,
                                      readOnly: true,
                                      onTap: () {
                                        matchController.selectDate(context);
                                      },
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
                                          color: _hasFocusForBirthDate
                                              ? Theme.of(context).primaryColor
                                              : colorController.isDarkMode == false
                                                  ? const Color(0xFF8A8D90)
                                                  : const Color(0xFF8A8D90),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: CommonTextFormField(
                                      hintText: "Time of Birth",
                                      controller: matchController.cBirthTime,
                                      focusNode: matchController.fBirthTime,
                                      readOnly: true,
                                      onTap: () {
                                        matchController.selectTime(context);
                                      },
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
                                          color: _hasFocusForBirthTime
                                              ? Theme.of(context).primaryColor
                                              : colorController.isDarkMode == false
                                                  ? const Color(0xFF8A8D90)
                                                  : const Color(0xFF8A8D90),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: GetBuilder<MatchController>(builder: (c) {
                                      matchController.cTypeAhead = matchController.cTypeAhead;
                                      return TypeAheadField<Suggestion>(
                                        // hideOnUnfocus: false,
                                        controller: matchController.cTypeAhead,
                                        focusNode: matchController.fTypeAhead,
                                        // showOnFocus: true,
                                        // hideOnEmpty: matchController.cTypeAhead.text == "" ? true : false,
                                        // suggestionsController: ,
                                        suggestionsCallback: (search) {
                                          if (search != "" && search != selectedPlaceText) {
                                            // return matchController.autoLocation(search);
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
                                        //         matchController.fTypeAhead.unfocus();
                                        //       },
                                        //       child: children[0]);
                                        // },
                                        builder: (context, controller, focusNode) {
                                          // if (matchController.hideSuggestions) {
                                          //   focusNode.unfocus();
                                          // }
                                          controller.text = selectedPlaceText;
                                          return Padding(
                                            padding: EdgeInsets.only(),
                                            child: CommonTextFormField(
                                              // focusNode: matchController.fBirthPlace,
                                              // controller: matchController.cBirthPlace,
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
                                                child: Icon(
                                                  Icons.lock_outline_rounded,
                                                  size: 18,
                                                  color: _hasFocusForBirthPlace
                                                      ? Theme.of(context).primaryColor
                                                      : colorController.isDarkMode == false
                                                          ? const Color(0xFF8A8D90)
                                                          : const Color(0xFF8A8D90),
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
                                          matchController.cTypeAhead.text = city.description;
                                          matchController.update();
                                          selectedPlaceText = city.description;
                                          matchController.selectedBirthPlaceId = city.placeId;

                                          setState(() {});
                                          // FocusScope.of(context).unfocus();
                                          // searchAndNavigate2(city.name!, city.locationGeoPoint!);
                                          // FocusScope.of(context).unfocus();
                                        },
                                      );
                                    }),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    // child: CommonTextFormField(
                                    //   // focusNode: matchController.fPassword,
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
                                    child: CommonDropDown(
                                      focusNode: matchController.fGenderForNewMatch,
                                      hasFocusForGender: _hasFocusForGender,
                                      hint: Row(
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.only(left: 15, right: 15),
                                            child: Icon(
                                              FontAwesomeIcons.neuter,
                                              size: 16,
                                              color: colorController.isDarkMode == false ? const Color(0xFF8A8D90) : const Color(0xFF8A8D90),
                                            ),
                                          ),
                                          Text(
                                            "Select gender",
                                            style: Theme.of(context).primaryTextTheme.headlineSmall,
                                          ),
                                        ],
                                      ),
                                      selectedValue: matchController.selectedGender,
                                      suggestionList: matchController.genders,
                                      onChanged: (p0) {
                                        matchController.selectedGender = p0;
                                      },
                                    ),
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
            ],
          );
        },
      ),
      bottomNavigationBar: Container(
        color: Theme.of(context).primaryColorLight,
        margin: const EdgeInsets.only(
          top: 0,
        ),
        padding: EdgeInsets.only(bottom: global.commonPadding, left: global.commonPadding, right: global.commonPadding, top: 20),
        child: PrimarySecondaryButton(
          width: Get.width,
          primaryText: "Add Match",
          secondaryText: "Cancel",
          voidCallbackForSecondaryButton: () {
            Get.back();
          },
          voidCallbackForPrimaryButton: () {
            if (matchController.cPersonName.text != "" && matchController.cBirthDate.text != "" && matchController.cTypeAhead.text != "" && matchController.selectedGender != null && matchController.selectedBirthTime != null) {
              // if (matchController.selectedBirthTime != null) {
              matchController.addNewMatch();
              // } else {
              //   Get.to(() => const BirthTimeSelectionScreen());
              // }
            } else if (matchController.cPersonName.text == "") {
              global.showSnackBar(Text("Please enter your name"), false);
            } else if (matchController.cBirthDate.text == "") {
              global.showSnackBar(Text("Please enter Date of Birth"), false);
            } else if (matchController.cTypeAhead.text == "") {
              global.showSnackBar(Text("Please enter Place of Birth"), false);
            } else if (matchController.selectedGender == null) {
              global.showSnackBar(Text("Please select Gender"), false);
            } else if (matchController.selectedBirthTime == null) {
              global.showSnackBar(Text("Please choose birth time"), false);
            }
          },
        ),
      ),
    );
  }
}
