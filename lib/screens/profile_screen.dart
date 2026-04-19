import 'dart:convert';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:googleapis_auth/auth.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/meet_controller.dart';
import 'package:http/http.dart' as http;
import 'package:onneai_app/controllers/notification_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/controllers/report_controller.dart';
import 'package:onneai_app/screens/add_match_user_screen.dart';
import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/screens/chat_detail_screen.dart';
import 'package:onneai_app/screens/followers_following_screen.dart';
import 'package:onneai_app/screens/main_bottom_screen.dart';
import 'package:onneai_app/screens/notification_screen.dart';
import 'package:onneai_app/screens/report_screen.dart';
import 'package:onneai_app/screens/setting_screen.dart';
import 'package:onneai_app/screens/view_photo_screen.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/common_circalavatar.dart';
import 'package:onneai_app/widgets/common_dialog.dart';
import 'package:onneai_app/widgets/common_meet_user_widget.dart';
import 'package:badges/badges.dart' as badges;
import 'package:onneai_app/widgets/common_shadermask_icon.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';
import 'package:onneai_app/widgets/primary_button.dart';

// ignore: must_be_immutable
class ProfileScreen extends StatefulWidget {
  String? name;
  bool? isForAnotherUser;
  int userFK;
  // ProfileScreen({super.key, a, o}) : super(a: a, o: o, r: 'ProfileScreen');
  ProfileScreen({super.key, this.isForAnotherUser, required this.name, required this.userFK});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ColorController colorController = Get.find<ColorController>();
  NotificationController notificationController = Get.find<NotificationController>();
  ProfileController profileController = Get.find<ProfileController>();
  SplashController splashCController = Get.find<SplashController>();
  ChatController chatController = Get.find<ChatController>();
  LifeCycleController lifeCycleController = Get.put(LifeCycleController());
  ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    mainInit();
  }

  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double R = 6371; // Radius of the Earth in kilometers

    double dLat = _toRadians(lat2 - lat1);
    double dLon = _toRadians(lon2 - lon1);

    double a =
        sin(dLat / 2) * sin(dLat / 2) + cos(_toRadians(lat1)) * cos(_toRadians(lat2)) * sin(dLon / 2) * sin(dLon / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return R * c; // Distance in kilometers
  }

  double _toRadians(double degree) {
    return degree * (pi / 180);
  }

  blockConfirmationDialog(String? userName) {
    return showDialog(
      context: context,
      builder: (context) {
        return CommonDialog(
          subTitleText: "Are you sure you want to block $userName?",
          titleText: "Block User",
          primaryButtonText: "Block",
          secondaryButtonText: "Cancel",
          voidCallbackForPrimaryButton: () async {
            Get.back();
            // global.showOnlyLoaderDialog(context);
            profileController.blockUser(widget.userFK, widget.name!);
            // global.hideLoader();
          },
          voidCallbackForSecondayButton: () {
            Get.back();
          },
        );
      },
    );
  }

  double distance = 0;

  mainInit() async {
    if (profileController.isProfileinitcalled == false) {
      print("init call for profile screen");
      profileController.isProfileinitcalled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (colorController.isDarkMode!) {
          Get.find<BottomNavController>().isBottomBgBlack = false;
          Get.find<BottomNavController>().update();
        } else {
          Get.find<BottomNavController>().isBottomBgBlack = true;
          Get.find<BottomNavController>().update();
        }
        // Load current user's profile if not already loaded
        // if (profileController.myUserProfileDetail.userId == null) {
        //   await profileController.getGeneralProfileDetail(global.user!.userId!);
        // }

        if (widget.userFK == global.user!.userId) {
          await profileController.getGeneralProfileDetail(global.user!.userId!);
        }

        // Load the profile being viewed if it's different from current user
        // AND different from already loaded myUserProfileDetail
        else if (widget.userFK != global.user!.userId) {
          global.showOnlyLoaderDialog(Get.context);
          await Get.find<ProfileController>().getGeneralProfileDetail(widget.userFK);
          global.hideLoader();
        }
        if (widget.isForAnotherUser == true) {
          // Only calculate distance if the profile is not private
          bool isPrivate = profileController.userProfileDetail.isPrivate ?? false;
          bool shouldShowLocation = !global.isProfilePrivate(widget.userFK, isPrivate);

          if (shouldShowLocation && profileController.userProfileDetail.placeOfBirthPlaceLatLng != null) {
            // Skip distance calculation if either user has default/placeholder coordinates
            bool otherUserHasDefaultCoords = profileController.userProfileDetail.placeOfBirthPlaceLatLng!['lat'] == 32.2431872 &&
                profileController.userProfileDetail.placeOfBirthPlaceLatLng!['lng'] == 77.1891761;
            bool currentUserHasDefaultCoords = global.user!.placeOfBirthPlaceLatLng != null &&
                global.user!.placeOfBirthPlaceLatLng!["lat"] == 32.2431872 &&
                global.user!.placeOfBirthPlaceLatLng!["lng"] == 77.1891761;

            if (!otherUserHasDefaultCoords && !currentUserHasDefaultCoords) {
              distance = calculateDistance(
                global.user!.placeOfBirthPlaceLatLng!["lat"],
                global.user!.placeOfBirthPlaceLatLng!["lng"],
                profileController.userProfileDetail.placeOfBirthPlaceLatLng!['lat'],
                profileController.userProfileDetail.placeOfBirthPlaceLatLng!['lng'],
              );
              setState(() {});
            }
          }
        }
        init();
        // Ensure allChats is loaded for efficient chat checking
        if (widget.isForAnotherUser == true) {
          chatController.ensureAllChatsLoaded();
        }
        profileController.clearDataForLazyLoadingForFollwees();
        profileController.clearDataForLazyLoadingForFollowers();
        profileController.clearDataForLazyLoadingForFavorites();
        await profileController.getFollowees(false, widget.userFK, isRequiredAllData: true);
        await profileController.getFollowers(false, widget.userFK, isRequiredAllData: true);
        await profileController.getFavorites(false, widget.userFK, isRequiredAllData: true);
        profileController.isProfileinitcalled = false;
      });
    }
  }

  Future<void> showChooseOptionSheet(String userName) async {
    return showModalBottomSheet(
        isScrollControlled: true,
        // constraints: BoxConstraints(maxHeight: 327),
        backgroundColor: Colors.transparent,
        // backgroundColor: colorController.isDarkMode! ? theme.secondaryBlueColor : Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(70), // Specify the desired radius here
          ),
        ),
        context: context,
        builder: (BuildContext context) {
          return GetBuilder<MatchController>(builder: (C) {
            return StatefulBuilder(
              builder: (context, setState1) {
                return Padding(
                  padding: EdgeInsets.only(left: global.commonPadding, right: global.commonPadding, top: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.only(
                            left: global.commonPadding,
                            right: global.commonPadding,
                            top: 10,
                            bottom: global.commonPadding),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(35),
                            color:
                                colorController.isDarkMode! ? Theme.of(context).primaryColorLight : Color(0xFFFAFAFA)),
                        child: Column(
                          children: [
                            Center(
                              child: Container(
                                width: 70,
                                height: 07,
                                color: theme.getCommonGreyBGColor(),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Get.back();
                                if (!profileController.userProfileDetail.isFavourite!) {
                                  profileController.maskAsFavorite(widget.userFK, widget.name!);
                                } else {
                                  profileController.markAsUnfavotite(widget.userFK, widget.name!);
                                }
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 1,
                                      color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                    ),
                                    borderRadius: BorderRadius.circular(15)),
                                padding: EdgeInsets.all(08),
                                margin: EdgeInsets.only(top: 15),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                            height: 25,
                                            width: 25,
                                            child: Center(
                                                child: Image.asset(
                                              "assets/images/star.png",
                                              color: colorController.isDarkMode! ? Colors.white : null,
                                            ))),
                                        // Icon(MdiIcons.star),
                                        Padding(
                                          padding: EdgeInsets.only(left: 15),
                                          child: Text(
                                            profileController.userProfileDetail.isFavourite!
                                                ? "Mark as Unfavorite"
                                                : "Mark as Favorite",
                                            style: TextStyle(
                                                color:
                                                    colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                                fontSize: 17),
                                          ),
                                        )
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(right: 5),
                                      child: Icon(
                                        Icons.keyboard_arrow_right_outlined,
                                        color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                        size: 25,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Get.back();
                                if (profileController.userProfileDetail.isFollowee!) {
                                  profileController.unFollowUser(widget.userFK, widget.name!);
                                } else {
                                  profileController.addFollower(widget.userFK, widget.name!, isFreshOne: true);
                                  if (profileController.userProfileDetail.isMatch != null &&
                                      profileController.userProfileDetail.isMatch == false) {
                                    Get.find<MatchController>().addMatch(widget.userFK, widget.name!);
                                  }
                                }
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 1,
                                      color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                    ),
                                    borderRadius: BorderRadius.circular(15)),
                                padding: EdgeInsets.all(08),
                                margin: EdgeInsets.only(top: 15),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                            height: 25,
                                            width: 25,
                                            child: Center(
                                              //     child: Image.asset(
                                              //   "assets/images/star.png",
                                              //   color: colorController.isDarkMode! ? Colors.white : null,
                                              // )
                                              child: Icon(
                                                profileController.userProfileDetail.isFollowee!
                                                    ? FontAwesomeIcons.userMinus
                                                    : FontAwesomeIcons.userPlus,
                                                size: 18,
                                                color: colorController.isDarkMode! ? Colors.white : null,
                                              ),
                                            )),
                                        // Icon(MdiIcons.star),
                                        Padding(
                                          padding: EdgeInsets.only(left: 15),
                                          child: Text(
                                            profileController.userProfileDetail.isFollowee! ? "Unfollow" : "Follow",
                                            style: TextStyle(
                                                color:
                                                    colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                                fontSize: 17),
                                          ),
                                        )
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(right: 5),
                                      child: Icon(
                                        Icons.keyboard_arrow_right_outlined,
                                        color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                        size: 25,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Get.back();
                                blockConfirmationDialog(widget.name);
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 1,
                                      color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                    ),
                                    borderRadius: BorderRadius.circular(15)),
                                padding: EdgeInsets.all(08),
                                margin: EdgeInsets.only(top: 15),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                            height: 25,
                                            width: 25,
                                            child: Center(
                                                child: Image.asset(
                                              "assets/images/user-circle-red.png",
                                              color: colorController.isDarkMode! ? Colors.white : null,
                                            ))),
                                        Padding(
                                          padding: EdgeInsets.only(left: 15),
                                          child: Text(
                                            "Block $userName",
                                            style: TextStyle(
                                                color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Colors.red,
                                                fontSize: 17),
                                          ),
                                        )
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(right: 5),
                                      child: Icon(
                                        Icons.keyboard_arrow_right_outlined,
                                        color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                        size: 25,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () async {
                                Get.back();
                                // matchController.inviteForOnne();
                                global.showOnlyLoaderDialog(context);
                                await Get.find<ReportController>().getReportTypes();
                                global.hideLoader();
                                // if (Get.find<ReportController>().reportTypes.isEmpty) {
                                // ````````````````````````````````````````````````````}
                                Get.find<ReportController>().clearData();
                                Get.to(() => ReportScreen(
                                      reportUserId: widget.userFK,
                                      reportUserName: widget.name,
                                    ));
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 1,
                                      color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                    ),
                                    borderRadius: BorderRadius.circular(15)),
                                padding: EdgeInsets.all(08),
                                margin: EdgeInsets.only(top: 15),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                            height: 20,
                                            width: 20,
                                            child: Center(
                                                child: Image.asset(
                                              "assets/images/flag.png",
                                              color: colorController.isDarkMode! ? Colors.white : null,
                                            ))),
                                        Padding(
                                          padding: EdgeInsets.only(left: 15),
                                          child: Text(
                                            "Report $userName",
                                            style: TextStyle(
                                                color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Colors.red,
                                                fontSize: 17),
                                          ),
                                        )
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(right: 5),
                                      child: Icon(
                                        Icons.keyboard_arrow_right_outlined,
                                        color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                        size: 25,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Get.back();
                        },
                        child: Container(
                          margin: EdgeInsets.only(top: 10, left: 2, right: 2, bottom: 20),
                          height: 55,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(35), color: Theme.of(context).primaryColorLight),
                          child: Center(
                            child: Text(
                              "Cancel",
                              style: TextStyle(
                                  color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                  fontSize: 17),
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                );
              },
            );
          });
        });
  }

  void init() {
    profileController.lookingForList.map((e) => e['isSelected'] = false).toList();
    for (var i = 0; i < profileController.lookingForList.length; i++) {
      if (widget.isForAnotherUser == true) {
        if (profileController.userProfileDetail.interests!
            .contains(profileController.lookingForList[i]['name'].toUpperCase())) {
          profileController.lookingForList[i]['isSelected'] = true;
        }
      } else {
        if (profileController.myUserProfileDetail.interests!
            .contains(profileController.lookingForList[i]['name'].toUpperCase())) {
          profileController.lookingForList[i]['isSelected'] = true;
        }
      }
    }
    if (widget.isForAnotherUser!) {
      profileController.cAboutMe.text = profileController.userProfileDetail.aboutMe ?? "";
    } else {
      profileController.cAboutMe.text = profileController.myUserProfileDetail.aboutMe ?? "";
    }
    profileController.update();
  }

  Widget _myAstrologyWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 35),
          child: Text(
            "My astrology",
            style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                color: colorController.isDarkMode!
                    ? theme.textBlueColor.withOpacity(0.5)
                    : theme.secondaryBlueColor.withOpacity(0.5)),
          ),
        ),
        widget.isForAnotherUser == false
            ? (profileController.myUserProfileDetail.zodiacSigns != null)
                ? Container(
                    height: 135,
                    padding: EdgeInsets.only(top: 15),
                    child: ListView.builder(
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        itemCount: profileController.myUserProfileDetail.zodiacSigns?.length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: EdgeInsets.only(right: 40),
                            // color: Colors.red,
                            child: Column(
                              children: [
                                Container(
                                  height: 50,
                                  width: 50,
                                  child: Center(
                                    child: profileController.myUserProfileDetail.zodiacSigns?[index].icon3xURL != ""
                                        ? CachedNetworkImage(
                                            height: null,
                                            imageUrl:
                                                profileController.myUserProfileDetail.zodiacSigns![index].icon3xURL!,
                                            progressIndicatorBuilder: (context, url, downloadProgress) => Padding(
                                              padding: const EdgeInsets.all(8.0),
                                              child: Center(
                                                  child: CircularProgressIndicator(value: downloadProgress.progress)),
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
                                Padding(
                                  padding: EdgeInsets.only(top: 10),
                                  child: Text(
                                    "${profileController.myUserProfileDetail.zodiacSigns![index].name}",
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium!
                                        .copyWith(color: colorController.isDarkMode! ? theme.textBlueColor : null),
                                  ),
                                ),
                                Text(
                                  "${profileController.myUserProfileDetail.zodiacSigns![index].zodiacSignType}",
                                  style: Theme.of(context)
                                      .primaryTextTheme
                                      .titleSmall!
                                      .copyWith(fontWeight: FontWeight.w300, fontSize: 12),
                                )
                              ],
                            ),
                          );
                        }),
                  )
                : SizedBox()
            : (profileController.userProfileDetail.zodiacSigns != null)
                ? Container(
                    height: 135,
                    // color: Colors.red,
                    padding: EdgeInsets.only(top: 15),
                    child: ListView.builder(
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        itemCount: profileController.userProfileDetail.zodiacSigns?.length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: EdgeInsets.only(right: 40),
                            // color: Colors.red,
                            child: Column(
                              children: [
                                Container(
                                  height: 50,
                                  width: 50,
                                  child: Center(
                                    child: profileController.userProfileDetail.zodiacSigns?[index].icon3xURL != ""
                                        ? CachedNetworkImage(
                                            height: null,
                                            imageUrl:
                                                profileController.userProfileDetail.zodiacSigns![index].icon3xURL!,
                                            progressIndicatorBuilder: (context, url, downloadProgress) => Padding(
                                              padding: const EdgeInsets.all(8.0),
                                              child: Center(
                                                  child: CircularProgressIndicator(value: downloadProgress.progress)),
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
                                Padding(
                                  padding: EdgeInsets.only(top: 10),
                                  child: Text(
                                    "${profileController.userProfileDetail.zodiacSigns![index].name}",
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium!
                                        .copyWith(color: colorController.isDarkMode! ? theme.textBlueColor : null),
                                  ),
                                ),
                                Text(
                                  "${profileController.userProfileDetail.zodiacSigns![index].zodiacSignType}",
                                  style: Theme.of(context)
                                      .primaryTextTheme
                                      .titleSmall!
                                      .copyWith(fontWeight: FontWeight.w300, fontSize: 12),
                                )
                              ],
                            ),
                          );
                        }),
                  )
                : SizedBox(),
      ],
    );
  }

  Widget _lookingForWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 15),
          child: Text("I’m looking for",
              style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                  color: colorController.isDarkMode!
                      ? theme.textBlueColor.withOpacity(0.5)
                      : theme.secondaryBlueColor.withOpacity(0.5))),
        ),
        Padding(
            padding: EdgeInsets.only(top: 15),
            child: GetBuilder<ProfileController>(builder: (c) {
              return Wrap(
                  children: List.generate(
                profileController.lookingForList.length,
                (index) {
                  return GestureDetector(
                    onTap: () async {
                      if (widget.isForAnotherUser == false) {
                        profileController.lookingForList[index]['isSelected'] =
                            !profileController.lookingForList[index]['isSelected'];
                        profileController.update();
                        setState(() {});
                        if (profileController.lookingForList[index]['isSelected'] == true) {
                          global.showOnlyLoaderDialog(context);
                          await profileController.addInterest(profileController.lookingForList[index]['name']);
                          global.hideLoader();
                        } else {
                          global.showOnlyLoaderDialog(context);
                          await profileController.removeInterest(profileController.lookingForList[index]['name']);
                          global.hideLoader();
                        }
                        profileController.getGeneralProfileDetail(global.user!.userId!);
                      }
                    },
                    child: GetBuilder<ProfileController>(builder: (c) {
                      return Container(
                        margin: EdgeInsets.only(right: 10, bottom: 10),
                        padding: EdgeInsets.only(top: 10, bottom: 10, left: 20, right: 20),
                        decoration: BoxDecoration(
                            gradient: profileController.lookingForList[index]['isSelected']
                                ? global.getCommonGradient()
                                : null,
                            borderRadius: BorderRadius.circular(50),
                            color: profileController.lookingForList[index]['isSelected']
                                ? Theme.of(context).primaryColor
                                : theme.getCommonGreyBGColor()),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${profileController.lookingForList[index]['name']}',
                              style: profileController.lookingForList[index]['isSelected']
                                  ? Theme.of(context).textTheme.titleMedium!.copyWith(color: Colors.white)
                                  : Theme.of(context).textTheme.titleMedium!.copyWith(
                                      color:
                                          colorController.isDarkMode! ? theme.textBlueColor : theme.secondaryBlueColor),
                            ),
                            profileController.lookingForList[index]['isSelected']
                                ? Container(
                                    margin: EdgeInsets.only(left: 10),
                                    height: 08,
                                    child: Center(
                                      child: Image.asset("assets/images/checkWhite.png"),
                                    ),
                                  )
                                : const SizedBox()
                          ],
                        ),
                      );
                    }),
                  );
                },
              ));
            })),
      ],
    );
  }

  Widget _aboutMeWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.max,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 35),
          child: Text("About Me",
              style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                  color: colorController.isDarkMode!
                      ? theme.textBlueColor.withOpacity(0.5)
                      : theme.secondaryBlueColor.withOpacity(0.5))),
        ),

        // Text(
        //     profileController.myUserProfileDetail.aboutMe != "" ? "${profileController.myUserProfileDetail.aboutMe}" : "About me is not mentioned yet",
        //     style: Theme.of(context).primaryTextTheme.labelSmall,
        //   ),
        Container(
          // color: Colors.red,
          margin: const EdgeInsets.only(top: 5),
          child: CommonTextFormField(
            isForProfileAmout: true,
            // height: 90,
            fillColor: Theme.of(context).primaryColorLight,
            readOnly: widget.isForAnotherUser,
            controller: profileController.cAboutMe,
            focusBorderColor: Colors.transparent,
            enableBorderColor: Colors.transparent,
            hintText: widget.isForAnotherUser!
                ? "${widget.name} has not written anything"
                : "Add something about yourself...",
            onFieldSubmitted: (val) async {
              global.showOnlyLoaderDialog(context);
              await profileController.updateAboutMe(profileController.cAboutMe.text);
              profileController.getGeneralProfileDetail(global.user!.userId!);
              global.hideLoader();
            },
            // maxLines: 5,
          ),
        ),
      ],
    );
  }

  Widget _photoWdidget() {
    return Column(
      children: [
        (!widget.isForAnotherUser! ||
                (profileController.userProfileDetail.photos != null &&
                    profileController.userProfileDetail.photos!.photos != null &&
                    profileController.userProfileDetail.photos!.photos!.isNotEmpty))
            ? Padding(
                padding: const EdgeInsets.only(top: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Photos",
                        style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                            color: colorController.isDarkMode!
                                ? theme.textBlueColor.withOpacity(0.5)
                                : theme.secondaryBlueColor.withOpacity(0.5))),
                    ((widget.isForAnotherUser! &&
                                (profileController.userProfileDetail.photos?.photos?.length ?? 0) != 0) ||
                            (((profileController.myUserProfileDetail.photos?.photos?.length ?? 0) != 0) &&
                                !widget.isForAnotherUser!))
                        ? GestureDetector(
                            onTap: () {
                              Get.to(() => ViewPhoto(
                                    indexx: 0,
                                    photos: widget.isForAnotherUser!
                                        ? profileController.userProfileDetail.photos!
                                        : profileController.myUserProfileDetail.photos!,
                                    showDeleteOption: !widget.isForAnotherUser!,
                                  ));
                            },
                            // child: Text(
                            //   "View all",
                            //   style: TextStyle(color: Theme.of(context).primaryColor, fontSize: 14),
                            // ),
                            child: global.getCommonGradientText(
                                "View all", TextStyle(color: Theme.of(context).primaryColor, fontSize: 14)),
                          )
                        : const SizedBox(),
                  ],
                ),
              )
            : SizedBox(),
        (!widget.isForAnotherUser! ||
                (profileController.userProfileDetail.photos != null &&
                    profileController.userProfileDetail.photos!.photos != null &&
                    profileController.userProfileDetail.photos!.photos!.isNotEmpty))
            ? Container(
                height: 90,
                margin: EdgeInsets.only(top: 20),
                width: Get.width,
                child: Row(
                  children: [
                    !widget.isForAnotherUser!
                        ? GestureDetector(
                            onTap: () {
                              if (!widget.isForAnotherUser!) {
                                profileController.imagePickerForAddPhotos(context);
                              }
                            },
                            child: Container(
                                height: 90,
                                width: 90,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: theme.getCommonPrimaryLightColor(),
                                ),
                                margin: EdgeInsets.only(right: 15),
                                child: Center(
                                  child: Image.asset(
                                    colorController.isDarkMode!
                                        ? "assets/images/plusWhite.png"
                                        : "assets/images/plus.png",
                                    height: 25,
                                  ),
                                )),
                          )
                        : SizedBox(),
                    Expanded(
                      child: ListView.builder(
                          controller: !widget.isForAnotherUser! ? profileController.photosScrollController : null,
                          itemCount: widget.isForAnotherUser!
                              ? profileController.userProfileDetail.photos?.photos?.length ?? 0
                              : profileController.myUserProfileDetail.photos?.photos?.length ?? 0,
                          shrinkWrap: true,
                          scrollDirection: Axis.horizontal,
                          itemBuilder: (context, index) {
                            return GestureDetector(
                              onTap: () {
                                profileController.dialogToOpenImage(
                                  context,
                                  index,
                                  widget.isForAnotherUser!
                                      ? profileController.userProfileDetail.photos!
                                      : profileController.myUserProfileDetail.photos!,
                                  showDeleteOption: !widget.isForAnotherUser!,
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  // color: theme.getCommonPrimaryLightColor(),
                                ),
                                width: 90,
                                margin: const EdgeInsets.only(right: 15),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: CachedNetworkImage(
                                    height: null,
                                    imageUrl: widget.isForAnotherUser!
                                        ? profileController.userProfileDetail.photos!.photos![index].url!
                                        : profileController.myUserProfileDetail.photos!.photos![index].url!,
                                    progressIndicatorBuilder: (context, url, downloadProgress) => Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Center(child: CircularProgressIndicator(value: downloadProgress.progress)),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        // Icon(Icons.error,
                                        //     color: Get.find<ColorController>().isDarkMode! ? Colors.white : Colors.black),
                                        Container(
                                            height: 90,
                                            width: 150,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(10),
                                              color: theme.getCommonPrimaryLightColor(),
                                            ),
                                            margin: EdgeInsets.only(right: 15),
                                            // child: Center(
                                            child: Icon(
                                              Icons.error,
                                              //     color: Get.find<ColorController>().isDarkMode! ? Colors.white : Colors.black),
                                            )),
                                  ),
                                ),
                              ),
                              // child: CommonCircalAvatar(image: widget.isForAnotherUser! ? profileController.userProfileDetail.photos!.photos![index].url! : profileController.myUserProfileDetail.photos!.photos![index].url!),
                            );
                          }),
                    ),
                  ],
                ),
              )
            : SizedBox(),
      ],
    );
  }

  /// Returns true if the given lat/lng map contains the backend default
  /// placeholder coordinates assigned to newly registered users.
  bool _isDefaultLocation(Map<String, dynamic>? latLng) {
    if (latLng == null) return true;
    return latLng["lat"] == 32.2431872 && latLng["lng"] == 77.1891761;
  }

  Widget _locationWidget() {
    // Hide the entire location section if the other user has default/placeholder coordinates
    bool hasDefaultCoords = _isDefaultLocation(
        profileController.userProfileDetail.placeOfBirthPlaceLatLng);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        (widget.isForAnotherUser ?? false) && !hasDefaultCoords
            ? Padding(
                padding: EdgeInsets.only(top: 35),
                child: Text("My Location",
                    style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                        color: colorController.isDarkMode!
                            ? theme.textBlueColor.withOpacity(0.5)
                            : theme.secondaryBlueColor.withOpacity(0.5))),
              )
            : const SizedBox(),
        (widget.isForAnotherUser ?? false) && !hasDefaultCoords
            ? Container(
                margin: EdgeInsets.only(top: 20),
                padding: EdgeInsets.only(left: 15, top: 13, bottom: 13),
                decoration: BoxDecoration(
                  color: theme.getCommonPrimaryLightColor(),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Center(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Theme.of(context).primaryColor,
                        child: Center(
                          child: Image.asset(
                            "assets/images/location.png",
                            height: 25,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              constraints: BoxConstraints(maxWidth: Get.width - 150),
                              child: Text(
                                profileController.userProfileDetail.placeOfBirthPlaceName ?? "",
                                style: TextStyle(
                                    color: colorController.isDarkMode! ? Colors.white : Color(0xFF201913),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700),
                              ),
                            ),
                            if (!_isDefaultLocation(global.user!.placeOfBirthPlaceLatLng))
                              Text(
                                "${distance.toStringAsFixed(2)} Km from you",
                                style: TextStyle(color: Color(0xFF979491), fontSize: 12),
                              )
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              )
            : const SizedBox()
      ],
    );
  }

  Widget _myFolloweesWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Text(widget.isForAnotherUser! ? "${widget.name} is following" : "I am following",
              style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                  color: colorController.isDarkMode!
                      ? theme.textBlueColor.withOpacity(0.5)
                      : theme.secondaryBlueColor.withOpacity(0.5))),
        ),
        GetBuilder<ProfileController>(builder: (c) {
          return profileController.isFolloweesLoaded
              ? profileController.followees.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: 15),
                      // child: Wrap(
                      //     children: List.generate(
                      //   profileController.followees.length,
                      //   (index) {
                      //     return GestureDetector(
                      //       onTap: () async {
                      //         // Get.to(()=>);
                      //         if (profileController.followees[index].followeeFk != global.user!.userId) {
                      //           global.showOnlyLoaderDialog(context);
                      //           await profileController.getGeneralProfileDetail(profileController.followees[index].followeeFk!);
                      //           global.hideLoader();
                      //           Navigator.of(context)
                      //               .push(MaterialPageRoute(
                      //                   builder: (context) => ProfileScreen(
                      //                         isForAnotherUser: true,
                      //                         name: profileController.followees[index].name != "" ? profileController.followees[index].name : profileController.followees[index].firstName,
                      //                         userFK: profileController.followees[index].followeeFk!,
                      //                       )))
                      //               .then(
                      //             (value) async {
                      //               global.showOnlyLoaderDialog(context);
                      //               await profileController.getGeneralProfileDetail(widget.userFK);
                      //               global.hideLoader();
                      //               init();
                      //               profileController.clearDataForLazyLoadingForFollwees();
                      //               profileController.getFollowees(false, widget.userFK, isRequiredAllData: true);
                      //               profileController.clearDataForLazyLoadingForFollowers();
                      //               profileController.getFollowers(false, widget.userFK, isRequiredAllData: true);
                      //             },
                      //           );
                      //         } else {
                      //           Navigator.of(context)
                      //               .push(MaterialPageRoute(
                      //                   builder: (context) => ProfileScreen(
                      //                         name: global.user!.name,
                      //                         isForAnotherUser: false,
                      //                         userFK: global.user!.userId!,
                      //                       )))
                      //               .then(
                      //             (value) async {
                      //               global.showOnlyLoaderDialog(context);
                      //               await profileController.getGeneralProfileDetail(widget.userFK);
                      //               global.hideLoader();
                      //               init();
                      //               profileController.clearDataForLazyLoadingForFollwees();
                      //               profileController.getFollowees(false, widget.userFK, isRequiredAllData: true);
                      //               profileController.clearDataForLazyLoadingForFollowers();
                      //               profileController.getFollowers(false, widget.userFK, isRequiredAllData: true);
                      //             },
                      //           );
                      //         }
                      //       },
                      //       child: Padding(
                      //         padding: const EdgeInsets.only(right: 15, bottom: 20),
                      //         child: CommonMeetUserWidget(
                      //           percentage: profileController.followees[index].compatibilityPercentage,
                      //           radius: 35,
                      //           isFromMeet: false,
                      //           imageUrl: profileController.followees[index].profilePhotoUrl,
                      //         ),
                      //       ),
                      //     );
                      //   },
                      // )),
                      child: Container(
                        margin: EdgeInsets.only(top: 05),
                        // color: Colors.red,
                        // width: Get.width,
                        // height: 150,
                        child: GridView.builder(
                            padding: EdgeInsets.zero,
                            itemCount: profileController.followees.length,
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              childAspectRatio: 0.95,
                              // crossAxisSpacing: 15,
                              // mainAxisExtent: 80,
                              mainAxisSpacing: 15,
                            ),
                            itemBuilder: (BuildContext context, int index) {
                              return GestureDetector(
                                onTap: () async {
                                  // Get.to(()=>);
                                  if (profileController.followees[index].followeeFk != global.user!.userId) {
                                    // global.showOnlyLoaderDialog(context);
                                    // await profileController
                                    //     .getGeneralProfileDetail(profileController.followees[index].followeeFk!);
                                    // global.hideLoader();

                                    Get.to(
                                            () => ProfileScreen(
                                                  isForAnotherUser: true,
                                                  name: (profileController.followees[index].name != "" &&
                                                          profileController.followees[index].name != null)
                                                      ? profileController.followees[index].name
                                                      : profileController.followees[index].firstName,
                                                  userFK: profileController.followees[index].followeeFk!,
                                                ),
                                            preventDuplicates: false)!
                                        .then(
                                      (value) async {
                                        profileController.currentProfileFk = widget.userFK;
                                        profileController.update();
                                        // global.showOnlyLoaderDialog(context);
                                        await profileController.getGeneralProfileDetail(widget.userFK);
                                        // global.hideLoader();
                                        init();
                                        profileController.clearDataForLazyLoadingForFollwees();
                                        profileController.clearDataForLazyLoadingForFollowers();

                                        profileController.clearDataForLazyLoadingForFavorites();
                                        await profileController.getFollowees(false, widget.userFK,
                                            isRequiredAllData: true);
                                        await profileController.getFollowers(false, widget.userFK,
                                            isRequiredAllData: true);
                                        await profileController.getFavorites(false, widget.userFK,
                                            isRequiredAllData: true);
                                        profileController.currentProfileFk = null;
                                        profileController.update();
                                      },
                                    );
                                    // Navigator.of(context)
                                    //     .push(MaterialPageRoute(
                                    //         builder: (context) => ProfileScreen(
                                    //               isForAnotherUser: true,
                                    //               name: profileController.followees[index].name != "" ? profileController.followees[index].name : profileController.followees[index].firstName,
                                    //               userFK: profileController.followees[index].followeeFk!,
                                    //             )))
                                    //     .then(
                                    //   (value) async {
                                    //     global.showOnlyLoaderDialog(context);
                                    //     await profileController.getGeneralProfileDetail(widget.userFK);
                                    //     global.hideLoader();
                                    //     init();
                                    //     profileController.clearDataForLazyLoadingForFollwees();
                                    //     profileController.clearDataForLazyLoadingForFollowers();
                                    //     profileController.getFollowees(false, widget.userFK, isRequiredAllData: true);
                                    //     profileController.getFollowers(false, widget.userFK, isRequiredAllData: true);
                                    //   },
                                    // );
                                  } else {
                                    int index = global.getPageIndex(ProfileScreen);
                                    if (index != -1) {
                                      Get.find<BottomNavController>().currentIndex = index;
                                    }
                                    Get.to(() => const MainBottomScreen());

                                    // Navigator.of(context)
                                    //     .push(MaterialPageRoute(
                                    //         builder: (context) => ProfileScreen(
                                    //               name: global.user!.name,
                                    //               isForAnotherUser: false,
                                    //               userFK: global.user!.userId!,
                                    //             )))
                                    //     .then(
                                    //   (value) async {
                                    //     global.showOnlyLoaderDialog(context);
                                    //     await profileController.getGeneralProfileDetail(widget.userFK);
                                    //     global.hideLoader();
                                    //     init();
                                    //     profileController.clearDataForLazyLoadingForFollwees();
                                    //     profileController.clearDataForLazyLoadingForFollowers();
                                    //     profileController.getFollowees(false, widget.userFK, isRequiredAllData: true);
                                    //     profileController.getFollowers(false, widget.userFK, isRequiredAllData: true);
                                    //   },
                                    // );
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.only(right: 15, bottom: 0),
                                  child: Column(
                                    children: [
                                      CommonMeetUserWidget(
                                        percentage: profileController.followees[index].compatibilityPercentage,
                                        radius: 35,
                                        isFromMeet: false,
                                        imageUrl: profileController.followees[index].profilePhotoUrl,
                                        isOnline: profileController.followees[index].isOnline,
                                      ),
                                      Container(
                                        // color: Colors.red,
                                        // height: 60,
                                        width: 100,
                                        margin: const EdgeInsets.only(top: 15),
                                        child: Text(
                                          (profileController.followees[index].name != "" &&
                                                  profileController.followees[index].name != null)
                                              ? "${profileController.followees[index].name}"
                                              : "${profileController.followees[index].firstName}",
                                          //   "dduhudh uihuu",
                                          style: Theme.of(context).textTheme.displayMedium,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              );
                            }),
                      ),
                    )
                  : Container(
                      height: 70,
                      child: Center(
                        child: Text(
                          widget.isForAnotherUser!
                              ? "${widget.name} is not following anyone."
                              : "You are not following anyone.",
                          style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                              color: colorController.isDarkMode!
                                  ? theme.textBlueColor.withOpacity(0.5)
                                  : theme.secondaryBlueColor.withOpacity(0.5),
                              fontSize: 11),
                        ),
                      ),
                    )
              : Center(
                  child: CircularProgressIndicator(),
                );
        }),
      ],
    );
  }

  Widget _myFavoriteWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 35),
          child: Text(widget.isForAnotherUser! ? "${widget.name}'s Favorites" : "My Favorites",
              style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                  color: colorController.isDarkMode!
                      ? theme.textBlueColor.withOpacity(0.5)
                      : theme.secondaryBlueColor.withOpacity(0.5))),
        ),
        GetBuilder<ProfileController>(builder: (c) {
          return profileController.isFavoritesLoaded
              ? profileController.favorites.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: 15),
                      child: GridView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: profileController.favorites.length,
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          // crossAxisSpacing: 15,
                          // mainAxisExtent: 80,
                          mainAxisSpacing: 15,
                        ),
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () async {
                              // global.showOnlyLoaderDialog(context);
                              // await profileController.getGeneralProfileDetail(profileController.favorites[index].favouriteFk!);
                              // global.hideLoader();
                              // Navigator.of(context).push(MaterialPageRoute(
                              //     builder: (context) => ProfileScreen(
                              //           isForAnotherUser: true,
                              //           name: profileController.favorites[index].name != "" ? profileController.favorites[index].name : profileController.favorites[index].firstName,
                              //           userFK: profileController.favorites[index].favouriteFk!,
                              //         )));
                              if (profileController.favorites[index].favouriteFk != global.user!.userId) {
                                // global.showOnlyLoaderDialog(context);
                                // await profileController
                                //     .getGeneralProfileDetail(profileController.favorites[index].favouriteFk!);
                                // global.hideLoader();
                                if (profileController.favorites.isNotEmpty) {
                                  Get.to(
                                          () => ProfileScreen(
                                                isForAnotherUser: true,
                                                name: profileController.favorites[index].name != ""
                                                    ? profileController.favorites[index].name
                                                    : profileController.favorites[index].firstName,
                                                userFK: profileController.favorites[index].favouriteFk!,
                                              ),
                                          preventDuplicates: false)!
                                      .then(
                                    (value) async {
                                      profileController.currentProfileFk = widget.userFK;
                                      profileController.update();
                                      // global.showOnlyLoaderDialog(context);
                                      await profileController.getGeneralProfileDetail(widget.userFK);
                                      // global.hideLoader();
                                      init();
                                      profileController.clearDataForLazyLoadingForFollwees();
                                      profileController.clearDataForLazyLoadingForFollowers();
                                      profileController.clearDataForLazyLoadingForFavorites();
                                      await profileController.getFollowers(false, widget.userFK,
                                          isRequiredAllData: true);
                                      await profileController.getFollowees(false, widget.userFK,
                                          isRequiredAllData: true);
                                      await profileController.getFavorites(false, widget.userFK,
                                          isRequiredAllData: true);
                                      profileController.currentProfileFk = null;
                                      profileController.update();
                                    },
                                  );
                                  // Navigator.of(context)
                                  //     .push(MaterialPageRoute(
                                  //         builder: (context) => profileController.favorites.isNotEmpty
                                  //             ? ProfileScreen(
                                  //                 isForAnotherUser: true,
                                  //                 name: profileController.favorites[index].name != "" ? profileController.favorites[index].name : profileController.favorites[index].firstName,
                                  //                 userFK: profileController.favorites[index].favouriteFk!,
                                  //               )
                                  //             : SizedBox()))
                                  //     .then(
                                  //   (value) async {
                                  //     global.showOnlyLoaderDialog(context);
                                  //     await profileController.getGeneralProfileDetail(widget.userFK);
                                  //     global.hideLoader();
                                  //     init();
                                  //     profileController.clearDataForLazyLoadingForFollwees();
                                  //     profileController.clearDataForLazyLoadingForfavorites();
                                  //     profileController.getfavorites(false, widget.userFK, isRequiredAllData: true);
                                  //     profileController.getFollowees(false, widget.userFK, isRequiredAllData: true);
                                  //   },
                                  // );
                                }
                              } else {
                                int index = global.getPageIndex(ProfileScreen);
                                if (index != -1) {
                                  Get.find<BottomNavController>().currentIndex = index;
                                }
                                Get.to(() => const MainBottomScreen());
                                // Navigator.of(context)
                                //     .push(MaterialPageRoute(
                                //         builder: (context) => ProfileScreen(
                                //               name: global.user!.name,
                                //               isForAnotherUser: false,
                                //               userFK: global.user!.userId!,
                                //             )))
                                //     .then(
                                //   (value) async {
                                //     global.showOnlyLoaderDialog(context);
                                //     await profileController.getGeneralProfileDetail(widget.userFK);
                                //     global.hideLoader();
                                //     init();
                                //     profileController.clearDataForLazyLoadingForFollwees();
                                //     profileController.clearDataForLazyLoadingForfavorites();
                                //     profileController.getfavorites(false, widget.userFK, isRequiredAllData: true);
                                //     profileController.getFollowees(false, widget.userFK, isRequiredAllData: true);
                                //   },
                                // );
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(right: 15, bottom: 0),
                              child: Column(
                                children: [
                                  CommonMeetUserWidget(
                                    percentage: profileController.favorites[index].compatibilityPercentage,
                                    // height: 150,
                                    // width: 150,
                                    radius: 35,
                                    isFromMeet: false,
                                    imageUrl: profileController.favorites[index].profilePhotoUrl,
                                    isOnline: profileController.favorites[index].isOnline,
                                  ),
                                  Expanded(
                                    child: Container(
                                      // color: Colors.red,
                                      // constraints: BoxConstraints(maxWidth: 100),
                                      padding: const EdgeInsets.only(top: 20),
                                      child: Text(
                                        (profileController.favorites[index].name != "" &&
                                                profileController.favorites[index].name != null)
                                            ? "${profileController.favorites[index].name}"
                                            : "${profileController.favorites[index].firstName}",
                                        style: Theme.of(context).textTheme.displayMedium,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        // maxLines: 2,
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  : Container(
                      height: 70,
                      child: Center(
                        child: Text(
                          widget.isForAnotherUser!
                              ? "${widget.name} does not have any favorites."
                              : "You currently do not have any favorites.",
                          style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                              color: colorController.isDarkMode!
                                  ? theme.textBlueColor.withOpacity(0.5)
                                  : theme.secondaryBlueColor.withOpacity(0.5),
                              fontSize: 11),
                        ),
                      ),
                    )
              : const Center(
                  child: CircularProgressIndicator(),
                );
        }),
      ],
    );
  }

  Widget _myFollowersWidget() {
    return Container(
      // color: Colors.yellow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 15),
            child: Text(widget.isForAnotherUser! ? "${widget.name}'s Followers" : "My Followers",
                style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                    color: colorController.isDarkMode!
                        ? theme.textBlueColor.withOpacity(0.5)
                        : theme.secondaryBlueColor.withOpacity(0.5))),
          ),
          GetBuilder<ProfileController>(builder: (c) {
            return profileController.isFollowersLoaded
                ? profileController.followers.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(top: 15),
                        child: GridView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: profileController.followers.length,
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 0.95,
                            // crossAxisSpacing: 15,
                            // mainAxisExtent: 80,
                            mainAxisSpacing: 15,
                          ),
                          itemBuilder: (context, index) {
                            return GestureDetector(
                              onTap: () async {
                                // global.showOnlyLoaderDialog(context);
                                // await profileController.getGeneralProfileDetail(profileController.followers[index].followerFk!);
                                // global.hideLoader();
                                // Navigator.of(context).push(MaterialPageRoute(
                                //     builder: (context) => ProfileScreen(
                                //           isForAnotherUser: true,
                                //           name: profileController.followers[index].name != "" ? profileController.followers[index].name : profileController.followers[index].firstName,
                                //           userFK: profileController.followers[index].followerFk!,
                                //         )));
                                if (profileController.followers[index].followerFk != global.user!.userId) {
                                  // global.showOnlyLoaderDialog(context);
                                  // await profileController
                                  //     .getGeneralProfileDetail(profileController.followers[index].followerFk!);
                                  // global.hideLoader();
                                  if (profileController.followers.isNotEmpty) {
                                    Get.to(
                                            () => ProfileScreen(
                                                  isForAnotherUser: true,
                                                  name: (profileController.followers[index].name != "" &&
                                                          profileController.followers[index].name != null)
                                                      ? profileController.followers[index].name
                                                      : profileController.followers[index].firstName,
                                                  userFK: profileController.followers[index].followerFk!,
                                                ),
                                            preventDuplicates: false)!
                                        .then(
                                      (value) async {
                                        profileController.currentProfileFk = widget.userFK;
                                        profileController.update();
                                        // global.showOnlyLoaderDialog(context);
                                        await profileController.getGeneralProfileDetail(widget.userFK);
                                        // global.hideLoader();
                                        init();
                                        profileController.clearDataForLazyLoadingForFollwees();
                                        profileController.clearDataForLazyLoadingForFollowers();
                                        profileController.clearDataForLazyLoadingForFavorites();
                                        await profileController.getFollowers(false, widget.userFK,
                                            isRequiredAllData: true);
                                        await profileController.getFollowees(false, widget.userFK,
                                            isRequiredAllData: true);
                                        await profileController.getFavorites(false, widget.userFK,
                                            isRequiredAllData: true);
                                        profileController.currentProfileFk = null;
                                        profileController.update();
                                      },
                                    );
                                    // Navigator.of(context)
                                    //     .push(MaterialPageRoute(
                                    //         builder: (context) => profileController.followers.isNotEmpty
                                    //             ? ProfileScreen(
                                    //                 isForAnotherUser: true,
                                    //                 name: profileController.followers[index].name != "" ? profileController.followers[index].name : profileController.followers[index].firstName,
                                    //                 userFK: profileController.followers[index].followerFk!,
                                    //               )
                                    //             : SizedBox()))
                                    //     .then(
                                    //   (value) async {
                                    //     global.showOnlyLoaderDialog(context);
                                    //     await profileController.getGeneralProfileDetail(widget.userFK);
                                    //     global.hideLoader();
                                    //     init();
                                    //     profileController.clearDataForLazyLoadingForFollwees();
                                    //     profileController.clearDataForLazyLoadingForFollowers();
                                    //     profileController.getFollowers(false, widget.userFK, isRequiredAllData: true);
                                    //     profileController.getFollowees(false, widget.userFK, isRequiredAllData: true);
                                    //   },
                                    // );
                                  }
                                } else {
                                  int index = global.getPageIndex(ProfileScreen);
                                  if (index != -1) {
                                    Get.find<BottomNavController>().currentIndex = index;
                                  }
                                  Get.to(() => const MainBottomScreen());
                                  // Navigator.of(context)
                                  //     .push(MaterialPageRoute(
                                  //         builder: (context) => ProfileScreen(
                                  //               name: global.user!.name,
                                  //               isForAnotherUser: false,
                                  //               userFK: global.user!.userId!,
                                  //             )))
                                  //     .then(
                                  //   (value) async {
                                  //     global.showOnlyLoaderDialog(context);
                                  //     await profileController.getGeneralProfileDetail(widget.userFK);
                                  //     global.hideLoader();
                                  //     init();
                                  //     profileController.clearDataForLazyLoadingForFollwees();
                                  //     profileController.clearDataForLazyLoadingForFollowers();
                                  //     profileController.getFollowers(false, widget.userFK, isRequiredAllData: true);
                                  //     profileController.getFollowees(false, widget.userFK, isRequiredAllData: true);
                                  //   },
                                  // );
                                }
                              },
                              child: Container(
                                // color: Colors.red,
                                margin: const EdgeInsets.only(right: 15, bottom: 0),
                                child: Column(
                                  children: [
                                    Center(
                                      child: CommonMeetUserWidget(
                                        percentage: profileController.followers[index].compatibilityPercentage,
                                        // height: 150,
                                        // width: 150,
                                        radius: 35,
                                        isFromMeet: false,
                                        imageUrl: profileController.followers[index].profilePhotoUrl,
                                        isOnline: profileController.followers[index].isOnline,
                                      ),
                                    ),
                                    Container(
                                      width: 100,
                                      padding: const EdgeInsets.only(top: 15),
                                      child: Text(
                                        // "ddwdwdw ed dfdfdf",
                                        (profileController.followers[index].name != "" &&
                                                profileController.followers[index].name != null)
                                            ? "${profileController.followers[index].name}"
                                            : "${profileController.followers[index].firstName}",
                                        style: Theme.of(context).textTheme.displayMedium,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    : Container(
                        height: 70,
                        child: Center(
                          child: Text(
                            widget.isForAnotherUser!
                                ? "${widget.name} does not have any followers."
                                : "You currently do not have any followers.",
                            style: Theme.of(context).primaryTextTheme.headlineSmall!.copyWith(
                                color: colorController.isDarkMode!
                                    ? theme.textBlueColor.withOpacity(0.5)
                                    : theme.secondaryBlueColor.withOpacity(0.5),
                                fontSize: 11),
                          ),
                        ),
                      )
                : const Center(
                    child: CircularProgressIndicator(),
                  );
          }),
        ],
      ),
    );
  }

  Widget _profileWidget() {
    List<Widget> _widgetList = [];
    try {
      if (splashCController.assetData.userProfile.contains('PHOTOS')) {
        _widgetList.add(
          Expanded(
            child: GestureDetector(
              onTap: () {
                scrollController.animateTo(scrollController.position.maxScrollExtent,
                    duration: Duration(milliseconds: 500), curve: Curves.ease);
              },
              child: Container(
                height: 85,
                margin: EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: theme.getCommonGreyBGColor(),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.isForAnotherUser!
                            ? "${profileController.userProfileDetail.photos?.photos?.length ?? "0"}  "
                            : "${profileController.myUserProfileDetail.photos?.photos?.length ?? "0"}",
                        style: Theme.of(context)
                            .primaryTextTheme
                            .titleMedium!
                            .copyWith(color: colorController.isDarkMode! ? theme.textBlueColor : null),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          "Photos",
                          style: Theme.of(context).primaryTextTheme.displaySmall!.copyWith(
                              color: colorController.isDarkMode! ? theme.textBlueColor.withOpacity(0.7) : null),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }
      if (splashCController.assetData.userProfile.contains('FOLLOWINGS')) {
        _widgetList.add(Expanded(
          child: GestureDetector(
            onTap: () {
              Get.to(() => FollowersFollowingScreen(
                        name: widget.name!,
                        userFK: widget.userFK,
                        selectedTab: 0,
                      ))!
                  .then(
                (value) async {
                  await profileController.getGeneralProfileDetail(widget.userFK);
                  init();
                  profileController.clearDataForLazyLoadingForFollwees();
                  profileController.clearDataForLazyLoadingForFollowers();
                  await profileController.getFollowers(false, widget.userFK, isRequiredAllData: true);
                  await profileController.getFollowees(false, widget.userFK, isRequiredAllData: true);
                },
              );
            },
            child: Container(
              height: 85,
              margin: EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: theme.getCommonGreyBGColor(),
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.isForAnotherUser!
                          ? "${profileController.userProfileDetail.followeesCount ?? "0"}"
                          : "${profileController.myUserProfileDetail.followeesCount ?? "0"}",
                      style: Theme.of(context)
                          .primaryTextTheme
                          .titleMedium!
                          .copyWith(color: colorController.isDarkMode! ? theme.textBlueColor : null),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 5),
                      child: Text(
                        "Following",
                        style: Theme.of(context)
                            .primaryTextTheme
                            .displaySmall!
                            .copyWith(color: colorController.isDarkMode! ? theme.textBlueColor.withOpacity(0.7) : null),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ));
      }
      if (splashCController.assetData.userProfile.contains('FOLLOWERS')) {
        _widgetList.add(
          Expanded(
            child: GestureDetector(
              onTap: () {
                Get.to(() => FollowersFollowingScreen(
                          name: widget.name!,
                          userFK: widget.userFK,
                          selectedTab: 1,
                        ))!
                    .then(
                  (value) async {
                    await profileController.getGeneralProfileDetail(widget.userFK);
                    init(); //  this is for update about me,looking for
                    profileController.clearDataForLazyLoadingForFollwees();
                    profileController.clearDataForLazyLoadingForFollowers();
                    await profileController.getFollowers(false, widget.userFK, isRequiredAllData: true);
                    await profileController.getFollowees(false, widget.userFK, isRequiredAllData: true);
                  },
                );
              },
              child: Container(
                height: 85,
                margin: EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: theme.getCommonGreyBGColor(),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.isForAnotherUser!
                            ? "${profileController.userProfileDetail.followersCount ?? "0"}"
                            : "${profileController.myUserProfileDetail.followersCount ?? "0"}",
                        style: Theme.of(context)
                            .primaryTextTheme
                            .titleMedium!
                            .copyWith(color: colorController.isDarkMode! ? theme.textBlueColor : null),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 5),
                        child: Text(
                          "Followers",
                          style: Theme.of(context).primaryTextTheme.displaySmall!.copyWith(
                              color: colorController.isDarkMode! ? theme.textBlueColor.withOpacity(0.7) : null),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: _widgetList,
      );
    } catch (e) {
      print("Error in _profileWidget" + e.toString());
      return SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: widget.isForAnotherUser ?? false ? true : false,
      onPopInvoked: (didPop) {
        if (widget.isForAnotherUser != true) {
          // global.exitAppConfirmationDialog();
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).primaryColorLight,
        body: IntrinsicHeight(
          child: Column(
            children: [
              SizedBox(
                height: 180,
                child: Stack(
                  children: [
                    Container(
                      color: Theme.of(context).primaryColorLight,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: theme.secondaryBlueColor,
                        borderRadius: const BorderRadius.only(bottomRight: Radius.circular(80)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 33, left: 25, right: 25, bottom: 50),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              widget.isForAnotherUser == false
                                  ? GestureDetector(
                                      onTap: () async {
                                        // var accountCredentials = await global.loadCredentials();
                                        // var scopes = ['https://www.googleapis.com/auth/androidpublisher'];

                                        // var client = http.Client();
                                        // var credentials = await obtainAccessCredentialsViaServiceAccount(ServiceAccountCredentials.fromJson(accountCredentials), scopes, client);
                                        // Load the Service Account credentials from the JSON file

                                        // print("access_token : " + credentials2.accessToken.data);
                                        // Get.put(SplashController())
                                        //     .updateCurrentLocation(
                                        //         19.24382628051696,
                                        //         72.98347229385237);
                                        Get.to(() => const SettingScreen());
                                      },
                                      child: CircleAvatar(
                                        backgroundColor: const Color(0xFF242548),
                                        // backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                        radius: 22,
                                        child: Center(
                                          child: Image.asset(
                                            "assets/images/setting.png",
                                            height: 21,
                                          ),
                                        ),
                                      ),
                                    )
                                  : GestureDetector(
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
                              Row(
                                children: [
                                  widget.isForAnotherUser ?? false
                                      ? GestureDetector(
                                          onTap: () async {
                                            // Check if chat exists using allChats list (no API call needed)
                                            // Ensure allChats is loaded
                                            await chatController.ensureAllChatsLoaded();

                                            // Find existing chat between users
                                            final existingChat = chatController.findChatBetweenUsers(
                                                global.user!.userId!, widget.userFK);

                                            if (existingChat != null) {
                                              // Chat exists, navigate to it
                                              Get.to(() => ChatDetailScreen(
                                                    userFk: widget.userFK,
                                                    userName: widget.name!,
                                                    userProfile: existingChat.profilePhotoUrl,
                                                    chatFk: existingChat.chatId,
                                                    compatibilityPercentage: existingChat.compatibilityPercentage,
                                                    isMatch: existingChat.isMatch,
                                                  ));
                                            } else {
                                              // No chat exists, create one first
                                              global.showOnlyLoaderDialog(context);
                                              await chatController.addChat(widget.userFK);
                                              global.hideLoader();

                                              if (chatController.singleChatUser.chatId != null) {
                                                Get.to(() => ChatDetailScreen(
                                                      userFk: widget.userFK,
                                                      userName: widget.name!,
                                                      userProfile: chatController.singleChatUser.profilePhotoUrl,
                                                      chatFk: chatController.singleChatUser.chatId,
                                                      compatibilityPercentage:
                                                          chatController.singleChatUser.compatibilityPercentage,
                                                      isMatch: chatController.singleChatUser.isMatch,
                                                    ));
                                              }
                                            }
                                          },
                                          child: CircleAvatar(
                                            radius: 21,
                                            backgroundColor: theme.secondaryLightBlackColor,
                                            child: Padding(
                                              padding: const EdgeInsets.only(right: 0),
                                              child: Center(
                                                child: Image.asset(
                                                  "assets/images/chat.png",
                                                  height: 19,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ))
                                      : SizedBox(),
                                  GestureDetector(
                                    onTap: () {
                                      if (colorController.isDarkMode!) {
                                        Get.find<BottomNavController>().isBottomBgBlack = false;
                                        Get.find<BottomNavController>().update();
                                      } else {
                                        Get.find<BottomNavController>().isBottomBgBlack = true;
                                        Get.find<BottomNavController>().update();
                                      }
                                      Get.to(() => const NotificationScreen());
                                    },
                                    child: Container(
                                      // color: Colors.red,
                                      margin: EdgeInsets.only(right: 5, left: 10),
                                      child: badges.Badge(
                                        showBadge: (notificationController.notificationCount != 0 &&
                                                notificationController.notificationCount != null)
                                            ? true
                                            : false,
                                        position: badges.BadgePosition.topEnd(top: -08, end: -4),
                                        badgeStyle: badges.BadgeStyle(
                                            padding: EdgeInsets.all(05), badgeColor: Theme.of(context).primaryColor),
                                        badgeContent: GetBuilder<NotificationController>(builder: (c) {
                                          return Padding(
                                            padding: const EdgeInsets.all(1.0),
                                            child: Text(
                                              "${notificationController.notificationCount}",
                                              style: TextStyle(
                                                  fontSize: 08, color: Colors.white, fontWeight: FontWeight.w600),
                                            ),
                                          );
                                        }),
                                        child: CircleAvatar(
                                          radius: 21,
                                          backgroundColor: theme.secondaryLightBlackColor,
                                          child: Padding(
                                            padding: const EdgeInsets.only(right: 0),
                                            child: Center(
                                              child: Image.asset(
                                                "assets/images/notification-white.png",
                                                height: 22,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  widget.isForAnotherUser!
                                      ? GestureDetector(
                                          onTap: () {
                                            showChooseOptionSheet(widget.name!);
                                          },
                                          child: CircleAvatar(
                                            backgroundColor: const Color(0xFF242548),
                                            // backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                            radius: 22,
                                            child: Center(
                                              child: Image.asset(
                                                "assets/images/moreHorizontalWhite.png",
                                                height: 21,
                                              ),
                                            ),
                                          ),
                                        )
                                      : const SizedBox(),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                  child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Container(
                    color: theme.secondaryBlueColor,
                  ),
                  Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColorLight,
                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(80)),
                      ),
                      child: GetBuilder<ChatController>(
                        builder: (C) {
                          return GetBuilder<ProfileController>(builder: (c) {
                            return Container(
                                width: Get.width,
                                height: Get.height,
                                padding: EdgeInsets.only(
                                    bottom: global.commonPadding,
                                    left: global.commonPadding,
                                    right: global.commonPadding,
                                    top: ((widget.isForAnotherUser! &&
                                                (profileController.userProfileDetail.isPremiumUser ?? false)) ||
                                            (!widget.isForAnotherUser! &&
                                                (profileController.myUserProfileDetail.isPremiumUser ?? false)))
                                        ? 80
                                        : 50),
                                child: SingleChildScrollView(
                                  controller: scrollController,
                                  // physics: NeverScrollableScrollPhysics(),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    // mainAxisAlignment: MainAxisAlignment.spa,
                                    children: [
                                      Center(
                                        child: Padding(
                                          padding: const EdgeInsets.only(top: 20),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              GetBuilder<SplashController>(builder: (c) {
                                                return Container(
                                                  // color: Colors.red,
                                                  constraints: BoxConstraints(maxWidth: Get.width - 100),
                                                  child: Text(
                                                    widget.isForAnotherUser!
                                                        ? "${widget.name}"
                                                        : "${global.user!.name}",
                                                    style: Theme.of(context).primaryTextTheme.displayLarge,
                                                    textAlign: TextAlign.center,
                                                  ),
                                                );
                                              }),
                                              // (((profileController.userProfileDetail.isPrivate ?? false)) || ((!widget.isForAnotherUser! && (profileController.myUserProfileDetail.isPrivate ?? false))))
                                              widget.isForAnotherUser == false
                                                  ? GetBuilder<SplashController>(builder: (c) {
                                                      return global.user?.isPremiumUser ?? false
                                                          ? Padding(
                                                              padding: EdgeInsets.only(left: 10),
                                                              child: Stack(
                                                                alignment: Alignment.center,
                                                                children: [
                                                                  CommonShaderMaskIcon(
                                                                    hasFocus: true,
                                                                    child: Image.asset(
                                                                      "assets/images/premiumCheck.png", //
                                                                      height: 25,
                                                                      // color: Theme.of(context).primaryColor,
                                                                    ),
                                                                  ),
                                                                  Padding(
                                                                    padding: const EdgeInsets.only(top: 1),
                                                                    child: Icon(
                                                                      FontAwesomeIcons.check,
                                                                      size: 11,
                                                                      color: Colors.white,
                                                                    ),
                                                                  )
                                                                ],
                                                              ),
                                                            )
                                                          : const SizedBox();
                                                    })
                                                  : profileController.userProfileDetail.isPremiumUser ?? false
                                                      ? Padding(
                                                          padding: EdgeInsets.only(left: 10),
                                                          child: Stack(
                                                            alignment: Alignment.center,
                                                            children: [
                                                              CommonShaderMaskIcon(
                                                                hasFocus: true,
                                                                child: Image.asset(
                                                                  "assets/images/premiumCheck.png", //
                                                                  height: 25,
                                                                  // color: Theme.of(context).primaryColor,
                                                                ),
                                                              ),
                                                              Padding(
                                                                padding: const EdgeInsets.only(top: 1),
                                                                child: Icon(
                                                                  FontAwesomeIcons.check,
                                                                  size: 11,
                                                                  color: Colors.white,
                                                                ),
                                                              )
                                                            ],
                                                          ),
                                                        )
                                                      : const SizedBox()
                                            ],
                                          ),
                                        ),
                                      ),
                                      GetBuilder<SplashController>(builder: (c) {
                                        return Padding(
                                          padding: const EdgeInsets.only(top: 10),
                                          child: Center(
                                            child: Builder(builder: (context) {
                                              String ageStr = "";
                                              String? locationStr;
                                              String? gender = widget.isForAnotherUser!
                                                  ? profileController.userProfileDetail.gender
                                                  : global.user!.gender;

                                              if (widget.isForAnotherUser!) {
                                                if (profileController.userProfileDetail.dateOfBirth != null) {
                                                  ageStr = profileController
                                                      .getAgeString(profileController.userProfileDetail.dateOfBirth!);
                                                  bool isPrivate =
                                                      profileController.userProfileDetail.isPrivate ?? false;
                                                  bool isProfilePrivate =
                                                      global.isProfilePrivate(widget.userFK, isPrivate);
                                                  if (!isProfilePrivate && global.user!.role == "Admin" &&
                                                      !_isDefaultLocation(profileController.userProfileDetail.placeOfBirthPlaceLatLng)) {
                                                    locationStr =
                                                        profileController.userProfileDetail.placeOfBirthPlaceName;
                                                  }
                                                }
                                              } else {
                                                if (global.user!.dateOfBirth != null) {
                                                  ageStr = profileController.getAgeString(global.user!.dateOfBirth!);
                                                  if (!_isDefaultLocation(global.user!.placeOfBirthPlaceLatLng)) {
                                                    locationStr = global.user!.placeOfBirthPlaceName;
                                                  }
                                                }
                                              }

                                              return Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      Text(
                                                        ageStr,
                                                        style: Theme.of(context).primaryTextTheme.titleSmall,
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Icon(
                                                        profileController.getGenderIcon(gender),
                                                        size: 18,
                                                        color: colorController.isDarkMode!
                                                            ? Colors.white.withOpacity(0.8)
                                                            : theme.secondaryBlueColor.withOpacity(0.8),
                                                      ),
                                                    ],
                                                  ),
                                                  if (locationStr != null && locationStr.isNotEmpty)
                                                    Padding(
                                                      padding: const EdgeInsets.only(top: 4),
                                                      child: Text(
                                                        locationStr,
                                                        style: Theme.of(context).primaryTextTheme.titleSmall,
                                                        textAlign: TextAlign.center,
                                                      ),
                                                    ),
                                                ],
                                              );
                                            }),
                                          ),
                                        );
                                      }),
                                      Padding(padding: EdgeInsets.only(top: 25), child: _profileWidget()),
                                      widget.isForAnotherUser ?? false
                                          ? PrimaryButton(
                                              margine: EdgeInsets.only(top: 20),
                                              text: (profileController.userProfileDetail.isMatch != null &&
                                                      profileController.userProfileDetail.isMatch!)
                                                  ? "Remove Match"
                                                  : "Add Match",
                                              voidCallback: () {
                                                if ((profileController.userProfileDetail.isMatch != null &&
                                                    profileController.userProfileDetail.isMatch!)) {
                                                  Get.find<MatchController>().removeMatch(widget.userFK, widget.name!);
                                                } else {
                                                  Get.find<MatchController>()
                                                      .addMatch(widget.userFK, widget.name!, isFreshOne: true);
                                                  Get.find<ProfileController>()
                                                      .addFollower(widget.userFK, widget.name!);
                                                }
                                              },
                                            )
                                          : const SizedBox(),
                                      global.isProfilePrivate(
                                                  widget.userFK,
                                                  widget.isForAnotherUser ?? false
                                                      ? profileController.userProfileDetail.isPrivate ?? false
                                                      : profileController.myUserProfileDetail.isPrivate ?? false) ==
                                              false
                                          ? splashCController.assetData.userProfile.contains('ASPECTS')
                                              ? _myAstrologyWidget()
                                              : const SizedBox()
                                          : const SizedBox(),
                                      global.isProfilePrivate(
                                                  widget.userFK,
                                                  widget.isForAnotherUser ?? false
                                                      ? profileController.userProfileDetail.isPrivate ?? false
                                                      : profileController.myUserProfileDetail.isPrivate ?? false) ==
                                              false
                                          ? splashCController.assetData.userProfile.contains('ACTIVITY')
                                              ? _lookingForWidget()
                                              : const SizedBox()
                                          : const SizedBox(),
                                      global.isProfilePrivate(
                                                  widget.userFK,
                                                  widget.isForAnotherUser ?? false
                                                      ? profileController.userProfileDetail.isPrivate ?? false
                                                      : profileController.myUserProfileDetail.isPrivate ?? false) ==
                                              false
                                          ? splashCController.assetData.userProfile.contains('POSTS')
                                              ? _aboutMeWidget()
                                              : const SizedBox()
                                          : SizedBox(),
                                      global.isProfilePrivate(
                                                  widget.userFK,
                                                  widget.isForAnotherUser ?? false
                                                      ? profileController.userProfileDetail.isPrivate ?? false
                                                      : profileController.myUserProfileDetail.isPrivate ?? false) ==
                                              false
                                          ? _myFollowersWidget()
                                          : SizedBox(),
                                      global.isProfilePrivate(
                                                  widget.userFK,
                                                  widget.isForAnotherUser ?? false
                                                      ? profileController.userProfileDetail.isPrivate ?? false
                                                      : profileController.myUserProfileDetail.isPrivate ?? false) ==
                                              false
                                          ? _myFolloweesWidget()
                                          : SizedBox(),
                                      global.isProfilePrivate(
                                                  widget.userFK,
                                                  widget.isForAnotherUser ?? false
                                                      ? profileController.userProfileDetail.isPrivate ?? false
                                                      : profileController.myUserProfileDetail.isPrivate ?? false) ==
                                              false
                                          ? _myFavoriteWidget()
                                          : SizedBox(),
                                      global.isProfilePrivate(
                                                  widget.userFK,
                                                  widget.isForAnotherUser ?? false
                                                      ? profileController.userProfileDetail.isPrivate ?? false
                                                      : profileController.myUserProfileDetail.isPrivate ?? false) ==
                                              false
                                          ? splashCController.assetData.userProfile.contains('PHOTOS')
                                              ? _photoWdidget()
                                              : const SizedBox()
                                          : SizedBox(),
                                      global.isProfilePrivate(
                                                  widget.userFK,
                                                  widget.isForAnotherUser ?? false
                                                      ? profileController.userProfileDetail.isPrivate ?? false
                                                      : profileController.myUserProfileDetail.isPrivate ?? false) ==
                                              false
                                          ? _locationWidget()
                                          : SizedBox(),
                                      global.isProfilePrivate(
                                                  widget.userFK,
                                                  widget.isForAnotherUser ?? false
                                                      ? profileController.userProfileDetail.isPrivate ?? false
                                                      : profileController.myUserProfileDetail.isPrivate ?? false) ==
                                              true
                                          ? Container(
                                              // color: Colors.red,
                                              alignment: Alignment.center,
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Container(
                                                    margin: EdgeInsets.only(bottom: 20, top: 70),
                                                    height: 80,
                                                    width: 80,
                                                    decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        color: Theme.of(context).primaryColor.withOpacity(0.1)),
                                                    child: Center(
                                                      child: CommonShaderMaskIcon(
                                                        hasFocus: true,
                                                        child: Icon(
                                                          Icons.lock_outline_rounded,
                                                          color: Colors.white,
                                                          size: 40,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets.only(top: 0),
                                                    child: Center(
                                                        child: Text(
                                                      "This account is private.",
                                                      style: Theme.of(context).primaryTextTheme.titleSmall,
                                                    )),
                                                  ),
                                                  // SizedBox(
                                                  //   height: 500,
                                                  // )
                                                ],
                                              ),
                                            )
                                          : SizedBox()
                                    ],
                                  ),
                                ));
                          });
                        },
                      )),
                  Positioned(
                    top: -50,
                    child: SizedBox(
                      width: 150,
                      height: 130,
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          Positioned(
                            top: 0,
                            child: GestureDetector(
                              onTap: () {
                                if (!widget.isForAnotherUser!) {
                                  profileController.imagePickerForAddProfilePhoto(context);
                                }
                              },
                              child: GetBuilder<ProfileController>(builder: (c) {
                                return Stack(
                                  alignment: Alignment.bottomRight,
                                  children: [
                                    CommonCircalAvatar(
                                        height: 95,
                                        width: 95,
                                        personIconSize: 50,
                                        image: widget.isForAnotherUser == true
                                            ? profileController.userProfileDetail.profilePictureUrl ?? ""
                                            : profileController.myUserProfileDetail.profilePictureUrl ?? "",
                                        isOnline: widget.isForAnotherUser == true
                                            ? profileController.userProfileDetail.isOnline ?? false
                                            : false),
                                    // if (!widget.isForAnotherUser!)
                                    //   CircleAvatar(
                                    //     backgroundColor: Theme.of(context).primaryColor,
                                    //     radius: 15,
                                    //     child: Center(
                                    //       child: Icon(
                                    //         Icons.edit,
                                    //         size: 15,
                                    //         color: Colors.white,
                                    //       ),
                                    //     ),
                                    //   )
                                  ],
                                );
                              }),
                            ),
                          ),
                          GetBuilder<SplashController>(builder: (C) {
                            return ((widget.isForAnotherUser! &&
                                        (profileController.userProfileDetail.isPremiumUser ?? false)) ||
                                    (!widget.isForAnotherUser! && (global.user!.isPremiumUser ?? false)))
                                ? Positioned(
                                    top: 88,
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: widget.isForAnotherUser == false
                                          ? () {
                                              global.showSubscriptionDetailsDialog(context);
                                            }
                                          : null,
                                      child: Container(
                                        decoration: BoxDecoration(
                                            color: Theme.of(context).primaryColorLight,
                                            borderRadius: BorderRadius.circular(25)),
                                        child: Container(
                                          padding: EdgeInsets.only(top: 2),
                                          color: Colors.transparent,
                                          child: Container(
                                            padding: EdgeInsets.all(07),
                                            decoration: BoxDecoration(
                                                color: Color(0xFFFFC641), borderRadius: BorderRadius.circular(25)),
                                            child: Row(
                                              children: [
                                                Container(
                                                  height: 20,
                                                  width: 20,
                                                  child: Image.asset("assets/images/diamond.png"),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets.only(left: 5, right: 5),
                                                  child: Text(
                                                    "Premium",
                                                    style: TextStyle(
                                                        color: Color(0xFF6E4E02),
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.w700),
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox();
                          })
                        ],
                      ),
                    ),
                    // child: CircleAvatar(
                    //     radius: 50,
                    //     backgroundColor: Theme.of(context).primaryColor,
                    //     child: widget.isForAnotherUser == true
                    //         ? (profileController.userProfileDetail.profilePictureUrl != "" && profileController.userProfileDetail.profilePictureUrl != null)
                    //             ? ClipRRect(
                    //                 borderRadius: const BorderRadius.only(
                    //                   topLeft: Radius.circular(100),
                    //                   bottomLeft: Radius.circular(100),
                    //                   bottomRight: Radius.circular(100),
                    //                   topRight: Radius.circular(100),
                    //                 ),
                    //                 child: CachedNetworkImage(
                    //                   height: null,
                    //                   imageUrl: profileController.userProfileDetail.profilePictureUrl!,
                    //                   progressIndicatorBuilder: (context, url, downloadProgress) => Padding(
                    //                     padding: const EdgeInsets.all(8.0),
                    //                     child: Center(child: CircularProgressIndicator(value: downloadProgress.progress)),
                    //                   ),
                    //                   errorWidget: (context, url, error) => const Icon(Icons.error),
                    //                 ),
                    //               )
                    //             : Icon(
                    //                 Icons.person,
                    //                 size: 50,
                    //                 color: Colors.white,
                    //               )
                    //         : GetBuilder<ProfileController>(builder: (c) {
                    //             return GestureDetector(
                    //               onTap: () {
                    //                 profileController.imagePickerForAddProfilePhoto(context);
                    //               },
                    //               child: (profileController.myUserProfileDetail.profilePictureUrl != "" && profileController.myUserProfileDetail.profilePictureUrl != null)
                    //                   ? ClipRRect(
                    //                       borderRadius: const BorderRadius.only(
                    //                         topLeft: Radius.circular(100),
                    //                         bottomLeft: Radius.circular(100),
                    //                         bottomRight: Radius.circular(100),
                    //                         topRight: Radius.circular(100),
                    //                       ),
                    //                       child: CachedNetworkImage(
                    //                         height: null,
                    //                         imageUrl: profileController.myUserProfileDetail.profilePictureUrl!,
                    //                         progressIndicatorBuilder: (context, url, downloadProgress) => Padding(
                    //                           padding: const EdgeInsets.all(8.0),
                    //                           child: Center(child: CircularProgressIndicator(value: downloadProgress.progress)),
                    //                         ),
                    //                         errorWidget: (context, url, error) => const Icon(Icons.error),
                    //                       ),
                    //                     )
                    //                   : Icon(
                    //                       Icons.person,
                    //                       size: 50,
                    //                       color: Colors.white,
                    //                     ),
                    //             );
                    //           })),
                  ),
                ],
              ))
            ],
          ),
        ),
        bottomNavigationBar: widget.isForAnotherUser!
            ? BottomNavScreen(
                currentIndex: Get.find<BottomNavController>().currentIndex,
              )
            : null,
      ),
    );
  }
}
