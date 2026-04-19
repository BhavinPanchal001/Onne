import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/report_controller.dart';
import 'package:onneai_app/screens/add_match_user_screen.dart';
import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/screens/compatibility_screen.dart';
import 'package:onneai_app/screens/invitation_successfull_screen.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/widgets/common_curve.dart';
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/common_match_user_widget.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';
import 'package:onneai_app/widgets/primary_secondary_button.dart';

// ignore: must_be_immutable
class ReportScreen extends StatefulWidget {
  int? reportUserId;
  String? reportUserName;
  // ReportScreen({super.key, a, o}) : super(a: a, o: o, r: 'ReportScreen');
  ReportScreen({super.key, required this.reportUserId, required this.reportUserName});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  SplashController splashController = Get.put(SplashController());
  ColorController colorController = Get.find<ColorController>();
  ReportController reportController = Get.find<ReportController>();
  bool _hasFocusForCurrentEmail = false;
  bool _hasFocusForNewEmail = false;
  bool _hasFocusForConfirmNewEmail = false;
  LifeCycleController lifeCycleController = Get.put(LifeCycleController());

  @override
  void initState() {
    super.initState();
    init();
  }

  void init() {}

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
                        "REPORT PROFILE",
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
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            "Don't worry, your feedback is anonymous and they won't know that you've blocked or reported them.",
                            style: Theme.of(context).primaryTextTheme.labelSmall,
                          ),
                          GetBuilder<ReportController>(builder: (c) {
                            return Container(
                              width: Get.width,
                              margin: EdgeInsets.only(top: 30, bottom: 30),
                              decoration: BoxDecoration(
                                  border: Border.all(
                                      width: 1,
                                      color: (colorController.isDarkMode == false
                                          ? Color(0xFFD0D1D3)
                                          : Color(0xFF474767))),
                                  borderRadius: BorderRadius.circular(5)),
                              child: ListView.builder(
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: reportController.reportTypes.length,
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                itemBuilder: (context, index) {
                                  return Column(
                                    children: [
                                      GetBuilder<ReportController>(builder: (c) {
                                        return GestureDetector(
                                          onTap: () {
                                            reportController.reportTypes.map((e) => e.isSelected = false).toList();
                                            reportController.reportTypes[index].isSelected =
                                                !reportController.reportTypes[index].isSelected!;
                                            reportController.update();
                                          },
                                          child: Container(
                                            color: Colors.transparent,
                                            height: 50,
                                            padding: EdgeInsets.only(top: 15, bottom: 15, left: 15, right: 15),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              children: [
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  // crossAxisAlignment: CrossAxisAlignment.center,
                                                  children: [
                                                    Container(
                                                      // color: Colors.red,
                                                      height: 20,
                                                      width: 20,
                                                      child: Center(
                                                        child: reportController.reportTypes[index].iconUrl != ""
                                                            ? CachedNetworkImage(
                                                                height: null,
                                                                imageUrl: reportController.reportTypes[index].iconUrl!,
                                                                progressIndicatorBuilder:
                                                                    (context, url, downloadProgress) => Padding(
                                                                  padding: const EdgeInsets.all(8.0),
                                                                  child: Center(
                                                                      child: CircularProgressIndicator(
                                                                          value: downloadProgress.progress)),
                                                                ),
                                                                // errorWidget: (context, url, error) => const Icon(Icons.error),
                                                                errorWidget: (context, url, error) => Image.asset(
                                                                  "assets/images/Aries.png",
                                                                  color: Theme.of(context).primaryColor,
                                                                ),
                                                              )
                                                            : Image.asset(
                                                                "assets/images/Aries.png",
                                                                color: Theme.of(context).primaryColor,
                                                              ),
                                                      ),
                                                    ),
                                                    Container(
                                                      margin: EdgeInsets.only(left: 08),
                                                      // alignment: Alignment.centerLeft,
                                                      constraints: BoxConstraints(maxWidth: Get.width - 150),
                                                      // color: Colors.yellow,
                                                      child: Text(
                                                        "${reportController.reportTypes[index].reportText}",
                                                        style: Theme.of(context).textTheme.headlineSmall,
                                                        textAlign: TextAlign.center,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Container(
                                                  margin: EdgeInsets.only(right: 15),
                                                  height: 20,
                                                  width: 20,
                                                  decoration: BoxDecoration(
                                                    color: reportController.reportTypes[index].isSelected!
                                                        ? Theme.of(context).primaryColor
                                                        : null,
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                        color: reportController.reportTypes[index].isSelected!
                                                            ? Theme.of(context).primaryColor
                                                            : const Color(0xFFE4E4E4)),
                                                  ),
                                                  child: reportController.reportTypes[index].isSelected!
                                                      ? Center(
                                                          child: Container(
                                                            height: 07,
                                                            width: 07,
                                                            child: Image.asset(
                                                              "assets/images/checked.png",
                                                              height: 15,
                                                            ),
                                                          ),
                                                        )
                                                      : const SizedBox(),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }),
                                      Divider(
                                        height: 0,
                                        thickness: 0.2,
                                      )
                                    ],
                                  );
                                },
                              ),
                            );
                          }),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(),
                                child: RichText(
                                    text: TextSpan(
                                        style: Theme.of(context).primaryTextTheme.labelSmall,
                                        text: "Comments ",
                                        children: [
                                      TextSpan(
                                        text: "(Optional)",
                                        style: Theme.of(context).primaryTextTheme.labelSmall!.copyWith(
                                            color: colorController.isDarkMode!
                                                ? null
                                                : theme.secondaryBlueColor.withOpacity(0.7)),
                                      ),
                                    ])),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: GetBuilder<ReportController>(
                                  builder: (C) {
                                    return CommonTextFormField(
                                      height: 100,
                                      maxLines: 4,
                                      textInputAction: TextInputAction.next,
                                      onChanged: (val) {},
                                      controller: reportController.cCommnet,
                                      focusNode: reportController.fComment,
                                      hintText: "Any additional comments you want to add...",
                                      // onFieldSubmitted: (val) {
                                      //   FocusScope.of(context).requestFocus(reportController.fComment);
                                      // },
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                          GetBuilder<ReportController>(builder: (c) {
                            return PrimaryButton(
                              isDisable:
                                  reportController.reportTypes.indexWhere((element) => element.isSelected == true) != -1
                                      ? false
                                      : true,
                              voidCallback: () async {
                                // global.showSnackBar(
                                //   Text("Email sent to Kevin.Dalvi@example.com with instructions to reset your password."),
                                //   Image.asset(
                                //     "assets/images/warning.png",
                                //     height: 20,
                                //   ),
                                // );
                                if (reportController.reportTypes.indexWhere((element) => element.isSelected == true) !=
                                    -1) {
                                  await reportController.reporUser(
                                    widget.reportUserId!,
                                    reportController.reportTypes
                                        .where((element) => element.isSelected == true)
                                        .first
                                        .reportId!,
                                    reportController.cCommnet.text,
                                    widget.reportUserName!,
                                    true,
                                  );
                                } else {
                                  global.showSnackBar(Text("Please choose one report option"), false);
                                }
                              },
                              width: Get.width,
                              margine: EdgeInsets.only(top: 20),
                              text: "Report",
                            );
                          }),
                          GestureDetector(
                            onTap: () async {
                              if (reportController.reportTypes.indexWhere((element) => element.isSelected == true) !=
                                  -1) {
                                await reportController.reporUser(
                                  widget.reportUserId!,
                                  reportController.reportTypes
                                      .where((element) => element.isSelected == true)
                                      .first
                                      .reportId!,
                                  reportController.cCommnet.text,
                                  widget.reportUserName!,
                                  false,
                                );
                                Get.find<ProfileController>().blockUser(widget.reportUserId!, widget.reportUserName!);
                              } else {
                                global.showSnackBar(Text("Please choose one report option"), false);
                              }
                            },
                            child: Padding(
                              padding: EdgeInsets.only(top: 15),
                              child: Text(
                                "Repot and Block",
                                style: TextStyle(color: theme.textBlueColor),
                              ),
                            ),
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
