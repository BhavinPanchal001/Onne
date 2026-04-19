import 'dart:io';

import 'package:appinio_swiper/appinio_swiper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/inapp_purchase_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/meet_controller.dart';
import 'package:onneai_app/controllers/notification_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/models/meet_filter_model.dart';
import 'package:onneai_app/models/data_model.dart';
import 'package:onneai_app/models/place_sugesssion_model.dart';
import 'package:onneai_app/screens/add_match_user_screen.dart';
import 'package:onneai_app/screens/bottom_nav_screen.dart';
import 'package:onneai_app/screens/compatibility_screen.dart';
import 'package:onneai_app/screens/invitation_successfull_screen.dart';
import 'package:onneai_app/screens/notification_screen.dart';
import 'package:onneai_app/screens/profile_screen.dart';
import 'package:onneai_app/screens/search_user_screen.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/widgets/common_drop_down_widget.dart';
import 'package:onneai_app/widgets/subscription_button.dart';
import 'package:onneai_app/widgets/common_gradient_switch.dart';
import 'package:screenshot/screenshot.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/widgets/common_curve.dart';
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/common_match_user_widget.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/widgets/common_meet_user_widget.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';
import 'package:onneai_app/widgets/primary_secondary_button.dart';
import 'package:onneai_app/widgets/common_dialog2.dart';
import 'package:badges/badges.dart' as badges;
import 'package:syncfusion_flutter_sliders/sliders.dart';

import '../controllers/chat_controller.dart';
import '../controllers/home_controller.dart';
import '../models/date_time_model.dart';
import '../widgets/common_shadermask_icon.dart';
import '../widgets/secondary_button.dart';
import '../widgets/expand_search_button.dart';
import '../widgets/radius_indicator.dart';
import 'chat_detail_screen.dart';

// ignore: must_be_immutable
class MeetScreen extends StatefulWidget {
  // MeetScreen({super.key, a, o}) : super(a: a, o: o, r: 'MeetScreen');
  const MeetScreen({super.key});

  @override
  State<MeetScreen> createState() => _MeetScreenState();
}

class _MeetScreenState extends State<MeetScreen> with TickerProviderStateMixin {
  SplashController splashController = Get.put(SplashController());
  ColorController colorController = Get.find<ColorController>();
  APIHelper apiHelper = APIHelper();
  MeetController meetController = Get.find<MeetController>();
  int initialIndexForTodayOnne = 0;
  int currentCardIndex = 0;
  NotificationController notificationController = Get.find<NotificationController>();
  LifeCycleController lifeCycleController = Get.put(LifeCycleController());
  bool _hasFocusForLocation = false;
  final AppinioSwiperController controllerForTodayOnne = AppinioSwiperController();
  late TabController tabController;
  String selectedPlaceText = '';
  ChatController chatController = Get.put(ChatController());

  double start = 30.0;
  double end = 50.0;
  ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<ChatController>()) {
      Get.lazyPut(() => ChatController());
    }
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      meetController.currentTabIndex = tabController.index;
      meetController.update();
    });

    init();
  }

  void showMatchDialog({
    required BuildContext context,
    required String otherUserName,
    required String otherUserImage,
    required double compatibilityPercent,
    required VoidCallback onSendMessage,
    required VoidCallback onKeepExploring,
    required bool isOnline,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          insetPadding: EdgeInsets.only(left: 15, right: 15),
          // contentPadding: EdgeInsets.only(bottom: 20, left: 0, right: 0),
          backgroundColor: colorController.isDarkMode! ? Theme.of(context).primaryColorLight : Color(0xFFFAFAFA),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          content: Container(
            // margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 32),
            // height: 65,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 5),
                      width: Get.width,
                      // color: Colors.red,
                      // width: Get.width,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Center(
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 15),
                              height: 80,
                              width: 80,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle, color: Theme.of(context).primaryColor.withOpacity(0.1)),
                              child: Center(
                                child: Stack(children: [
                                  CommonShaderMaskIcon(
                                      hasFocus: true,
                                      child: Image.asset(
                                        "assets/images/matchUserTransparentImage.png",
                                        height: 42,
                                        // color: Theme.of(context).primaryColor,
                                      ))
                                ]),
                              ),
                            ),
                          ),
                          // GestureDetector(
                          //   onTap: () {
                          //     Get.back();ƒ
                          //   },
                          //   child: CircleAvatar(
                          //     backgroundColor: colorController.isDarkMode == true ? Color(0xFF242548) : Colors.transparent,
                          //     radius: 18,
                          //     child: Center(
                          //       child: Image.asset(
                          //         "assets/images/closeImage.png",
                          //         height: 15,
                          //         color: colorController.isDarkMode == true ? Colors.white : Colors.black,
                          //       ),
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Get.back();
                      },
                      child: CircleAvatar(
                        backgroundColor: colorController.isDarkMode == true ? Color(0xFF242548) : Colors.transparent,
                        radius: 18,
                        child: Center(
                          child: Image.asset(
                            "assets/images/closeImage.png",
                            height: 15,
                            color: colorController.isDarkMode == true ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  "It's a Match!",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colorController.isDarkMode! ? Colors.white : theme.secondaryBlueColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "You and $otherUserName have liked each other",
                  style: TextStyle(
                    fontSize: 15,
                    color: colorController.isDarkMode! ? Colors.white : theme.secondaryBlueColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Center(
                  child: CommonMatchUserWidget(
                    radius: 50,
                    percentage: double.parse(compatibilityPercent.round().toString()),
                    width: 240,
                    otherUserImageUrl: otherUserImage,
                    otherUserName: otherUserName,
                    isOnline: isOnline,
                    isFromCompatibility: false,
                  ),
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  voidCallback: onSendMessage,
                  text: "Send a Message",
                ),
                const SizedBox(height: 12),
                SecondaryButton(
                  width: Get.width,
                  text: "Keep Exploring",
                  // backgroundColor: secondaryButtonBgColor,
                  voidCallback: onKeepExploring,
                  // textColor: secondaryButtonTextColor,
                )
              ],
            ),
          ),
        );
      },
    );
  }

  showInvitationDialog() {
    return showDialog(
      context: context,
      builder: (context) {
        Get.find<MatchController>().selectedOptionForInvitation = 1;
        return CommonDialog2(
          secondaryPadding: EdgeInsets.only(left: 15, right: 15),
          titleText: "Invite a User",
          subTitleText: "Choose how you want to send the invitation link:",
          primaryButtonText: "Continue",
          secondaryButtonText: "Cancel",
          voidCallbackForPrimaryButton: null,
          voidCallbackForSecondayButton: null,
          closeButton: GestureDetector(
            onTap: () {
              Get.back();
            },
            child: CircleAvatar(
              backgroundColor: colorController.isDarkMode == true ? Color(0xFF242548) : Colors.transparent,
              radius: 18,
              child: Center(
                child: Image.asset(
                  "assets/images/closeImage.png",
                  height: 15,
                  color: colorController.isDarkMode == true ? Colors.white : Colors.black,
                ),
              ),
            ),
          ),
          secondaryWidget: GetBuilder<MatchController>(builder: (c) {
            return Padding(
              padding: const EdgeInsets.only(top: 00),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Get.back();
                        Get.find<MatchController>().inviteForOnne();
                      },
                      child: Container(
                        width: Get.width,
                        padding: EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: colorController.isDarkMode! ? Color(0xFF242548) : Colors.transparent,
                          border: Border.all(
                            color: colorController.isDarkMode! ? Colors.transparent : Color(0xFFDFE0E1),
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Container(
                              margin: const EdgeInsets.only(bottom: 20, top: 20),
                              height: 45,
                              width: 45,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle, color: Theme.of(context).primaryColor.withOpacity(0.1)),
                              child: Center(
                                child: Stack(children: [
                                  CommonShaderMaskIcon(
                                      hasFocus: true,
                                      child: Image.asset(
                                        "assets/images/copyImageTransparent-removebg-preview.png",
                                        height: 42,
                                      ))
                                ]),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 15),
                              child: Text(
                                "Copy invite link",
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: colorController.isDarkMode! ? Colors.white : theme.secondaryBlueColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Get.back();
                        Get.find<MatchController>().showMultiInviteCommonDialog(
                            context, "Add Invitees", "Enter details for one or more people you want to invite:", false);
                      },
                      child: Container(
                        width: Get.width,
                        padding: EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: colorController.isDarkMode! ? Color(0xFF242548) : Colors.transparent,
                          border: Border.all(
                            color: colorController.isDarkMode! ? Colors.transparent : Color(0xFFDFE0E1),
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Container(
                              margin: const EdgeInsets.only(bottom: 20, top: 20),
                              height: 45,
                              width: 45,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle, color: Theme.of(context).primaryColor.withOpacity(0.1)),
                              child: Center(
                                child: Stack(children: [
                                  CommonShaderMaskIcon(
                                      hasFocus: true,
                                      child: Image.asset(
                                        "assets/images/shareEmailImage.png",
                                        height: 42,
                                      ))
                                ]),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 15),
                              child: Text(
                                "Share via email",
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: colorController.isDarkMode! ? Colors.white : theme.secondaryBlueColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }

  init() async {
    print("init call for meet screen");
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      paginateTask();
      meetController.fLocation
          .addListener(() => setState(() => _hasFocusForLocation = meetController.fLocation.hasFocus));
      meetController.getCurrentLocation();

      // Check if preloading is in progress
      if (meetController.isPreloadingInProgress) {
        print("⏳ Preloading in progress, waiting for completion...");
        // Wait for preloading to complete
        while (meetController.isPreloadingInProgress) {
          await Future.delayed(Duration(milliseconds: 100));
        }
        print("✅ Preloading completed, using preloaded data");
      }

      // Check if data already exists and no filters/sorting applied
      bool hasGridData = meetController.gridViewData != null &&
          meetController.gridViewData!.userList != null &&
          meetController.gridViewData!.userList!.isNotEmpty;
      bool hasCardData = meetController.cardViewData != null &&
          meetController.cardViewData!.userList != null &&
          meetController.cardViewData!.userList!.isNotEmpty;
      bool hasFiltersOrSorting = meetController.isFiltered == true || meetController.isSorted == true;

      // Case 1: Filters/sorting applied AND we have existing data
      // Show existing data immediately and load new data in background
      if (hasFiltersOrSorting && hasGridData) {
        print("🔄 Filters applied with existing data - showing cached data, loading new data in background");

        // Show existing data immediately (don't show loader)
        meetController.isGridViewLoaded = true;
        meetController.isCardViewLoaded = hasCardData;
        meetController.switchToGridView();
        meetController.update();

        // Clear lazy loading state but keep existing data
        meetController.isAllDataLoaded = false;
        meetController.isAllDataLoadedGridView = false;
        meetController.isAllDataLoadedCardView = false;
        meetController.gridViewPageNumber = 1;
        meetController.cardViewPageNumber = 1;

        // Load new data in background (non-blocking)
        _loadDataInBackground();

        // Reset filter/sort flags
        meetController.isFiltered = false;
        meetController.isSorted = false;
        return;
      }

      // Case 2: No data exists - load fresh data with loader
      if (!hasGridData || hasFiltersOrSorting) {
        print("🔄 Loading Grid View data (hasGridData: $hasGridData, hasFilters: $hasFiltersOrSorting)");

        meetController.clearDataForLazyLoading();
        meetController.clearFilter();
        meetController.clearSort();
        meetController.isGridViewLoaded = false;
        meetController.update();

        final gridStartTime = DateTime.now();
        print("🟢 GRID VIEW API STARTED at: $gridStartTime");
        await meetController.getMeetUsersGridView(false);
        final gridEndTime = DateTime.now();
        final gridDuration = gridEndTime.difference(gridStartTime).inMilliseconds;
        print("✅ GRID VIEW LOADED at: $gridEndTime (Duration: ${gridDuration}ms)");
      } else {
        meetController.isGridViewLoaded = true;
        meetController.update();
        print("✅ Grid View data already cached (${meetController.gridViewData!.userList!.length} users)");
      }

      meetController.switchToGridView();

      // Load Card View independently if data doesn't exist or filters/sorting applied
      if (!hasCardData || hasFiltersOrSorting) {
        print("🔄 Loading Card View data (hasCardData: $hasCardData, hasFilters: $hasFiltersOrSorting)");

        meetController.isCardViewLoaded = false;
        meetController.update();

        final cardStartTime = DateTime.now();
        print("🟡 CARD VIEW API STARTED at: $cardStartTime");
        await meetController.getMeetUsersCardView(false);
        final cardEndTime = DateTime.now();
        final cardDuration = cardEndTime.difference(cardStartTime).inMilliseconds;
        print("✅ CARD VIEW LOADED at: $cardEndTime (Duration: ${cardDuration}ms)");
      } else {
        meetController.isCardViewLoaded = true;
        meetController.update();
        print("✅ Card View data already cached (${meetController.cardViewData!.userList!.length} users)");
      }

      // Reset filter/sort flags after loading or using cache
      meetController.update();
      meetController.isFiltered = false;
      meetController.isSorted = false;
    });
  }

  /// Helper method to load new data in background without blocking UI
  void _loadDataInBackground() async {
    print("🔄 Starting background data refresh...");

    // Set background refresh flag to show indicator
    meetController.isBackgroundRefreshing = true;
    meetController.update();

    // Clear data for fresh load but don't update UI yet
    meetController.gridViewData = DataModel(userList: []);
    meetController.cardViewData = DataModel(userList: []);
    meetController.clearFilter();
    meetController.clearSort();

    // Reset page numbers for fresh load
    meetController.gridViewPageNumber = 1;
    meetController.cardViewPageNumber = 1;

    final gridStartTime = DateTime.now();
    print("🟢 BACKGROUND GRID VIEW API STARTED at: $gridStartTime");

    // Load grid view data in background
    // Pass true for isForLazyloading to prevent loader from showing
    await meetController.getMeetUsersGridView(true);

    final gridEndTime = DateTime.now();
    final gridDuration = gridEndTime.difference(gridStartTime).inMilliseconds;
    print("✅ BACKGROUND GRID VIEW LOADED at: $gridEndTime (Duration: ${gridDuration}ms)");

    // Update the current view with new data
    meetController.isGridViewLoaded = true;
    meetController.switchToGridView();
    meetController.update();

    // Load card view data in background
    final cardStartTime = DateTime.now();
    print("🟡 BACKGROUND CARD VIEW API STARTED at: $cardStartTime");

    // Pass true for isForLazyloading to prevent loader from showing
    await meetController.getMeetUsersCardView(true);

    final cardEndTime = DateTime.now();
    final cardDuration = cardEndTime.difference(cardStartTime).inMilliseconds;
    print("✅ BACKGROUND CARD VIEW LOADED at: $cardEndTime (Duration: ${cardDuration}ms)");

    // Mark card view as loaded and clear background refresh flag
    meetController.isCardViewLoaded = true;
    meetController.isBackgroundRefreshing = false;
    meetController.update();

    print("✅ Background data refresh completed");
  }

  /// Helper method to apply filter with background refresh
  /// Shows existing data while loading new filtered data in background
  void _applyFilterInBackground() async {
    print("🔄 Starting background filter apply...");

    // Set background refresh flag to show indicator
    meetController.isBackgroundRefreshing = true;
    meetController.update();

    // IMPORTANT: Save reference to current onneMeet data (what the UI is displaying)
    // This keeps the existing data visible while we load new data
    final oldOnneMeet = meetController.onneMeet;

    // Reset page numbers for fresh load
    meetController.gridViewPageNumber = 1;
    meetController.cardViewPageNumber = 1;
    meetController.isAllDataLoaded = false;
    meetController.isAllDataLoadedGridView = false;
    meetController.isAllDataLoadedCardView = false;

    // Clear liked/disliked tracking for new filter
    meetController.likedProfiles.clear();
    meetController.dislikedProfiles.clear();

    // Prepare empty data models for new data (don't touch onneMeet yet)
    meetController.gridViewData = DataModel(userList: []);
    meetController.cardViewData = DataModel(userList: []);

    // Keep the old onneMeet reference so UI still shows old data
    meetController.onneMeet = oldOnneMeet;

    try {
      if (meetController.isGridView) {
        // Load grid view first
        await meetController.getMeetUsersGridView(true);

        // NOW update onneMeet with new grid data (this updates the UI)
        meetController.onneMeet = meetController.gridViewData;
        meetController.isGridViewLoaded = true;
        meetController.update();

        // Load card view in background
        await meetController.getMeetUsersCardView(true);
        meetController.isCardViewLoaded = true;
      } else {
        // Load card view first
        await meetController.getMeetUsersCardView(true);

        // NOW update onneMeet with new card data (this updates the UI)
        meetController.onneMeet = meetController.cardViewData;
        meetController.isCardViewLoaded = true;
        meetController.update();

        // Load grid view in background
        await meetController.getMeetUsersGridView(true);
        meetController.isGridViewLoaded = true;
      }
    } catch (e) {
      print("Error in background filter apply: $e");
    }

    // Clear background refresh flag
    meetController.isBackgroundRefreshing = false;
    meetController.update();

    print("✅ Background filter apply completed");
  }

  String getAgeString(DateTimeModel birthDate) {
    final currentDate = DateTime.now();

    int age = currentDate.year - birthDate.year!;

    // If the birth date hasn't occurred yet this year, subtract 1 from the age
    if (currentDate.month < birthDate.month! ||
        (currentDate.month == birthDate.month && currentDate.day < birthDate.day!)) {
      age--;
    }

    return '$age';
  }

  Widget getCardViewWidget() {
    return Column(
      children: [
        // Background refresh indicator for card view
        GetBuilder<MeetController>(
          builder: (controller) {
            return controller.isBackgroundRefreshing
                ? Container(
                    width: 250,
                    margin: EdgeInsets.only(
                      left: global.commonPadding,
                      right: global.commonPadding,
                      top: 20,
                      bottom: 5,
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).primaryColor.withOpacity(0.1),
                          Theme.of(context).primaryColor.withOpacity(0.05),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).primaryColor.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Theme.of(context).primaryColor,
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          "Refreshing data...",
                          style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                : SizedBox.shrink();
          },
        ),
        // RadiusIndicator at the top for card view - only show on step 0
        GetBuilder<MeetController>(
          builder: (controller) {
            return controller.currentCardStep == 0 &&
                    controller.meetFilter.placeId != null &&
                    controller.meetFilter.placeId!.isNotEmpty
                ? Padding(
                    padding: EdgeInsets.only(
                      left: global.commonPadding,
                      right: global.commonPadding,
                      top: 8,
                      bottom: 0,
                    ),
                    child: RadiusIndicator(
                      currentRadius: controller.meetFilter.radius ?? 50.0, // Use default if null
                      resultCount: controller.currentRadiusResultCountCardView,
                      margin: EdgeInsets.zero,
                      forceShow: true, // Always show when location filter is applied
                      isLoading: controller.isExpandingRadius, // Show loading during expansion
                    ),
                  )
                : const SizedBox();
          },
        ),
        // Main card content
        Expanded(
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.hardEdge, // Clip to prevent cards from overflowing into indicator
            children: [
              GetBuilder<MeetController>(builder: (c) {
                return meetController.currentCardStep == 0
                    ? (meetController.isCardViewLoaded)
                        ? (meetController.onneMeet?.userList?.isNotEmpty == true
                            ? Container(
                                // height: Get.height * 0.52,
                                width: Get.width,
                                margin: EdgeInsets.only(
                                    left: global.commonPadding + 10,
                                    right: global.commonPadding + 10,
                                    top: 50, // Increased to prevent overlap with RadiusIndicator
                                    bottom: 35),
                                clipBehavior: Clip.none,
                                child: AppinioSwiper(
                                  onEnd: () {
                                    print("OnEnd Called");
                                    // Check if we should show expand search card or load more card
                                    // Note: If user is blocked on last card (all data loaded + can't expand),
                                    // swiping is disabled so onEnd won't be called
                                    if (meetController.shouldShowExpandButton()) {
                                      // Show expand search card for users with location filter who can expand radius
                                      meetController.currentCardStep = 3; // Expand search card
                                    } else {
                                      // Show load more card for free users or premium users who can still load more data
                                      meetController.currentCardStep = 1; // Load more card
                                    }
                                    meetController.update();
                                  },
                                  backgroundCardOffset: const Offset(0, -35),
                                  backgroundCardCount: 2,
                                  allowUnSwipe: true,
                                  controller: controllerForTodayOnne,
                                  allowUnlimitedUnSwipe: true,
                                  initialIndex: initialIndexForTodayOnne,
                                  swipeOptions: SwipeOptions.only(
                                      up: false,
                                      // Block swiping on last card only when: premium user + all data loaded + cannot expand radius (at 500 miles)
                                      right: !((currentCardIndex == (meetController.onneMeet!.userList!.length) - 1) &&
                                          global.user!.isPremiumUser! &&
                                          meetController.isAllDataLoadedCardView &&
                                          !meetController.meetFilter.canExpandRadius()),
                                      down: false,
                                      left: !((currentCardIndex == (meetController.onneMeet!.userList!.length) - 1) &&
                                          global.user!.isPremiumUser! &&
                                          meetController.isAllDataLoadedCardView &&
                                          !meetController.meetFilter.canExpandRadius())),
                                  invertAngleOnBottomDrag: true,
                                  // onSwipeBegin:
                                  //     (previousIndex,
                                  //         targetIndex,
                                  //         activity) {
                                  //   if (activity is Swipe) {
                                  //     if (activity
                                  //             .direction ==
                                  //         AxisDirection
                                  //             .left) {
                                  //       // 4. If swiped left, call unswipe() to go back
                                  //       print(
                                  //           "Swiped Left - Going back");
                                  //       controllerForTodayOnne
                                  //           .unswipe();
                                  //     } else {
                                  //       // Handle right swipe (or up/down if enabled)
                                  //       print(
                                  //           "Swiped Right/Up/Down - Next card");
                                  //     }d
                                  //   }
                                  // },
                                  onSwipeEnd: (previousIndex, targetIndex, activity) async {
                                    currentCardIndex = targetIndex;
                                    if (activity is Swipe && meetController.onneMeet!.userList!.isNotEmpty) {
                                      if (previousIndex < meetController.onneMeet!.userList!.length) {
                                        int userFk = meetController.onneMeet!.userList![previousIndex].userFk!;
                                        if (activity.direction == AxisDirection.right) {
                                          meetController.likeProfile(userFk);
                                          // if (targetIndex % 2 == 0) {
                                          if (meetController.onneMeet!.userList![previousIndex].meetUserLikesMe ==
                                              true) {
                                            // here before adding match check if whether this is already available in the matches list
                                            // if match is empty in case then call get matches
                                            if (Get.find<MatchController>().onneMatch!.userList!.isEmpty) {
                                              await Get.find<MatchController>().getMatches(false);
                                            }
                                            if (!Get.find<MatchController>()
                                                .onneMatch!
                                                .userList!
                                                .any((element) => element.userFk == userFk)) {
                                              if (global.user!.isPremiumUser! == false &&
                                                  Get.find<MatchController>().onneMatch!.userList!.length < 5) {
                                                Get.find<MatchController>().addMatch(
                                                  userFk,
                                                  meetController.onneMeet!.userList![previousIndex].name!,
                                                );
                                              }
                                            }
                                            showMatchDialog(
                                              context: context,
                                              otherUserName: meetController.onneMeet!.userList![previousIndex].name!,
                                              otherUserImage: "assets/images/userImage.jpg",
                                              isOnline: meetController.onneMeet!.userList![previousIndex].isOnline!,
                                              compatibilityPercent: meetController
                                                  .onneMeet!.userList![previousIndex].compatibilityPercentage!,
                                              onSendMessage: () async {
                                                Navigator.of(context).pop(); // Close the dialog
                                                // Get.to(() => BottomNavScreen(initialIndex: 1));
                                                global.showOnlyLoaderDialog(context);
                                                await chatController.getChatByUsers(global.user!.userId!,
                                                    meetController.onneMeet!.userList![previousIndex].userFk!);
                                                global.hideLoader();
                                                if (chatController.singleChatUser.chatId != null) {
                                                  Get.to(() => ChatDetailScreen(
                                                        userFk:
                                                            chatController.singleChatUser.user2Fk != global.user!.userId
                                                                ? chatController.singleChatUser.user2Fk
                                                                : chatController.singleChatUser.user1Fk,
                                                        userName: chatController.singleChatUser.firstName,
                                                        userProfile: chatController.singleChatUser.profilePhotoUrl,
                                                        chatFk: chatController.singleChatUser.chatId,
                                                        compatibilityPercentage:
                                                            chatController.singleChatUser.compatibilityPercentage,
                                                      ));
                                                } else {
                                                  global.showOnlyLoaderDialog(context);
                                                  await chatController.addChat(
                                                      meetController.onneMeet!.userList![previousIndex].userFk!);
                                                  global.hideLoader();
                                                  if (chatController.singleChatUser.chatId != null) {
                                                    Get.to(() => ChatDetailScreen(
                                                          userFk: chatController.singleChatUser.user2Fk !=
                                                                  global.user!.userId
                                                              ? chatController.singleChatUser.user2Fk
                                                              : chatController.singleChatUser.user1Fk,
                                                          userName: chatController.singleChatUser.firstName,
                                                          userProfile: chatController.singleChatUser.profilePhotoUrl,
                                                          chatFk: chatController.singleChatUser.chatId,
                                                          compatibilityPercentage:
                                                              chatController.singleChatUser.compatibilityPercentage,
                                                        ));
                                                  }
                                                }
                                              },
                                              onKeepExploring: () {
                                                Navigator.of(context).pop(); // Close the dialog
                                              },
                                            );
                                          }
                                        } else if (activity.direction == AxisDirection.left) {
                                          meetController.dislikeProfile(userFk);
                                        }
                                      }
                                    }
                                    // Lazy loading: Load more data when user is near the end
                                    if (targetIndex >= meetController.onneMeet!.userList!.length / 2 &&
                                        !meetController.isDataActuallyLoadingForFirstTimeCardView &&
                                        !meetController.isAllDataLoadedCardView &&
                                        global.user!.isPremiumUser!) {
                                      meetController.isDataActuallyLoadingForFirstTimeCardView = true;
                                      meetController.cardViewPageNumber++;
                                      meetController.getMeetUsersCardView(true).then((_) {
                                        meetController.isDataActuallyLoadingForFirstTimeCardView = false;
                                        meetController.update();
                                      });
                                    }

                                    setState(() {});
                                  },
                                  cardBuilder: (BuildContext context, int index) {
                                    if (index < meetController.onneMeet!.userList!.length) {
                                      bool isBackgroundCard = index > currentCardIndex;
                                      return Stack(
                                        alignment: Alignment.center,
                                        clipBehavior: Clip.none,
                                        children: [
                                          CustomPaint(
                                            painter: RPSCustomPainter(color: Colors.transparent),
                                            child: Container(
                                              width: Get.width,
                                              decoration: BoxDecoration(
                                                  color: theme.getAppinioFirstBGColor(),
                                                  borderRadius: BorderRadius.all(Radius.circular(25)),
                                                  image: DecorationImage(
                                                      image: meetController
                                                                      .onneMeet!.userList![index].profilePhotoUrl !=
                                                                  null &&
                                                              meetController
                                                                      .onneMeet!.userList![index].profilePhotoUrl !=
                                                                  ""
                                                          ? NetworkImage(meetController
                                                              .onneMeet!.userList![index].profilePhotoUrl!)
                                                          : AssetImage(colorController.selectedColor == 'Green'
                                                              ? "assets/images/noUserImageGreen.png"
                                                              : "assets/images/noUserImageOrange.png") as ImageProvider,
                                                      fit: BoxFit.cover),
                                                  // Add subtle shadows for background cards
                                                  boxShadow: true
                                                      ? [
                                                          BoxShadow(
                                                            color: Colors.black.withOpacity(0.10),
                                                            blurRadius: 10,
                                                            spreadRadius: 1,
                                                            offset: Offset(0, -3),
                                                          ),
                                                          BoxShadow(
                                                            color: Theme.of(context).primaryColor.withOpacity(0.06),
                                                            blurRadius: 25,
                                                            spreadRadius: 0,
                                                            offset: Offset(0, 0),
                                                          ),
                                                        ]
                                                      : []),
                                              child: Stack(
                                                children: [
                                                  Container(
                                                      decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.all(Radius.circular(25)),
                                                    gradient: LinearGradient(
                                                      begin: Alignment.topCenter,
                                                      end: Alignment.bottomCenter,
                                                      stops: [0.5, 1.0],
                                                      colors: [Colors.transparent, Colors.black],
                                                    ),
                                                  )),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(left: 15, right: 15, top: 15, bottom: 15),
                                                    child: Column(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                      children: [
                                                        Padding(
                                                          padding: const EdgeInsets.only(),
                                                          child: Row(
                                                            mainAxisAlignment: MainAxisAlignment.end,
                                                            children: [
                                                              CircleAvatar(
                                                                backgroundColor: Colors.white,
                                                                radius: 24,
                                                                child: CircleAvatar(
                                                                  radius: 21,
                                                                  backgroundColor: Color(0xFF3FDD78),
                                                                  child: Center(
                                                                    child: Text(
                                                                      "${meetController.onneMeet!.userList![index].compatibilityPercentage?.round().toString()}%",
                                                                      style: TextStyle(
                                                                          color: Colors.white,
                                                                          fontSize: 10,
                                                                          fontWeight: FontWeight.bold),
                                                                    ),
                                                                  ),
                                                                ),
                                                              )
                                                            ],
                                                          ),
                                                        ),
                                                        Padding(
                                                          padding: const EdgeInsets.only(bottom: 30),
                                                          child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            children: [
                                                              Container(
                                                                // color: Colors.red,
                                                                padding: const EdgeInsets.only(top: 20),
                                                                child: Row(
                                                                  children: [
                                                                    GestureDetector(
                                                                      onTap: () {
                                                                        Get.to(() => ProfileScreen(
                                                                              isForAnotherUser: true,
                                                                              name: (meetController.onneMeet!
                                                                                              .userList![index].name !=
                                                                                          "" &&
                                                                                      meetController.onneMeet!
                                                                                              .userList![index].name !=
                                                                                          null)
                                                                                  ? meetController
                                                                                      .onneMeet!.userList![index].name
                                                                                  : meetController.onneMeet!
                                                                                      .userList![index].firstName,
                                                                              userFK: meetController
                                                                                  .onneMeet!.userList![index].userFk!,
                                                                            ));
                                                                      },
                                                                      child: Container(
                                                                        // color: Colors.red,
                                                                        constraints:
                                                                            BoxConstraints(maxWidth: Get.width - 140),
                                                                        padding: const EdgeInsets.only(left: 2),
                                                                        child: Text(
                                                                          "${meetController.onneMeet!.userList![index].name}",
                                                                          style: TextStyle(
                                                                              color: Colors.white,
                                                                              fontSize: 26,
                                                                              fontWeight: FontWeight.bold,
                                                                              height: 1.2),
                                                                          textAlign: TextAlign.start,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    Text(
                                                                      "  ${getAgeString(meetController.onneMeet!.userList![index].dateOfBirth ?? DateTimeModel(year: 2000, month: 1))}",
                                                                      style: TextStyle(
                                                                          color: Colors.white,
                                                                          fontSize: 18,
                                                                          height: 1.2),
                                                                      textAlign: TextAlign.center,
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                              (meetController.onneMeet!.userList![index].zodiacSigns !=
                                                                      null)
                                                                  ? Container(
                                                                      // color: Colors.yellow,
                                                                      height: 30,
                                                                      padding: EdgeInsets.only(top: 0),
                                                                      margin: EdgeInsets.only(left: 2),
                                                                      child: Center(
                                                                        child: ListView.builder(
                                                                            shrinkWrap: true,
                                                                            scrollDirection: Axis.horizontal,
                                                                            itemCount: meetController.onneMeet!
                                                                                .userList![index].zodiacSigns?.length,
                                                                            itemBuilder: (context, index1) {
                                                                              return Container(
                                                                                margin: EdgeInsets.only(right: 010),
                                                                                // color: Colors.red,
                                                                                child: Row(
                                                                                  mainAxisAlignment:
                                                                                      MainAxisAlignment.center,
                                                                                  crossAxisAlignment:
                                                                                      CrossAxisAlignment.center,
                                                                                  children: [
                                                                                    Container(
                                                                                      height: 15,
                                                                                      width: 15,
                                                                                      child: Center(
                                                                                        child: meetController
                                                                                                    .onneMeet!
                                                                                                    .userList![index]
                                                                                                    .zodiacSigns?[
                                                                                                        index1]
                                                                                                    .icon3xURL !=
                                                                                                ""
                                                                                            ? CachedNetworkImage(
                                                                                                height: null,
                                                                                                color: Colors.white,
                                                                                                imageUrl: meetController
                                                                                                    .onneMeet!
                                                                                                    .userList![index]
                                                                                                    .zodiacSigns![
                                                                                                        index1]
                                                                                                    .icon3xURL!,
                                                                                                progressIndicatorBuilder:
                                                                                                    (context, url,
                                                                                                            downloadProgress) =>
                                                                                                        Padding(
                                                                                                  padding:
                                                                                                      const EdgeInsets
                                                                                                          .all(8.0),
                                                                                                  child: Center(
                                                                                                      child: CircularProgressIndicator(
                                                                                                          value: downloadProgress
                                                                                                              .progress)),
                                                                                                ),
                                                                                                // errorWidget: (context, url, error) => const Icon(Icons.error),
                                                                                                errorWidget: (context,
                                                                                                        url, error) =>
                                                                                                    Image.asset(
                                                                                                  "assets/images/Aries.png",
                                                                                                  color:
                                                                                                      Theme.of(context)
                                                                                                          .primaryColor,
                                                                                                ),
                                                                                              )
                                                                                            : Image.asset(
                                                                                                "assets/images/Aries.png",
                                                                                                color: Theme.of(context)
                                                                                                    .primaryColor,
                                                                                              ),
                                                                                      ),
                                                                                    ),
                                                                                    Padding(
                                                                                      padding: EdgeInsets.only(left: 5),
                                                                                      child: Text(
                                                                                          "${meetController.onneMeet!.userList![index].zodiacSigns![index1].name}",
                                                                                          style: TextStyle(
                                                                                              color: Colors.white,
                                                                                              fontSize: 15,
                                                                                              height: 1.2)),
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                              );
                                                                            }),
                                                                      ),
                                                                    )
                                                                  : SizedBox(),
                                                              Padding(
                                                                padding: const EdgeInsets.only(top: 0),
                                                                child: Row(
                                                                  children: [
                                                                    Icon(Icons.location_on,
                                                                        color: Colors.white, size: 17),
                                                                    Padding(
                                                                      padding: const EdgeInsets.only(left: 3),
                                                                      child: Text(
                                                                        meetController.onneMeet!.userList![index]
                                                                                    .distanceInKm !=
                                                                                null
                                                                            ? "${meetController.onneMeet!.userList![index].distanceInKm} miles away"
                                                                            : "0 miles away",
                                                                        style: TextStyle(
                                                                            color: Colors.white,
                                                                            fontSize: 15,
                                                                            height: 1.2),
                                                                        textAlign: TextAlign.center,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              )
                                                            ],
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    }
                                    return Container();
                                  },
                                  cardCount: meetController.onneMeet!.userList!.length,
                                ),
                              )
                            : Container(
                                // height: Get.height * 0.52,
                                width: Get.width,
                                margin: EdgeInsets.only(
                                    left: global.commonPadding + 10,
                                    right: global.commonPadding + 10,
                                    top: 60,
                                    bottom: 35),
                                child: CustomPaint(
                                  painter: RPSCustomPainter(color: theme.getAppinioFirstBGColor()),
                                  child: Container(
                                    width: Get.width,
                                    padding: const EdgeInsets.all(20),
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Image.asset(
                                            colorController.isDarkMode!
                                                ? "assets/images/meetWhite.png"
                                                : "assets/images/meetBlack.png",
                                            height: 70,
                                            color: Colors.grey.withOpacity(0.4),
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            "No users available.",
                                            style: Theme.of(context).primaryTextTheme.bodyMedium!.copyWith(
                                                  fontSize: 16,
                                                  color: Colors.grey,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                          const SizedBox(height: 16),
                                          // Show expand search button if location filter is applied
                                          GetBuilder<MeetController>(
                                            builder: (controller) {
                                              final hasLocationFilter = controller.meetFilter.placeId != null &&
                                                  controller.meetFilter.placeId!.isNotEmpty;
                                              final canExpand = controller.meetFilter.canExpandRadius();

                                              if (hasLocationFilter && canExpand) {
                                                return Column(
                                                  children: [
                                                    Text(
                                                      "Try expanding your search to find more people.",
                                                      style:
                                                          TextStyle(color: Colors.grey.withOpacity(0.7), fontSize: 12),
                                                      textAlign: TextAlign.center,
                                                    ),
                                                    const SizedBox(height: 12),
                                                    ExpandSearchButton(
                                                      currentRadius: controller.meetFilter.radius ?? 50.0,
                                                      nextRadius: controller.meetFilter.getNextRadius(),
                                                      onTap: () => controller.expandSearchRadius(),
                                                      isLoading: controller.isExpandingRadius,
                                                      margin: EdgeInsets.zero,
                                                    ),
                                                    const SizedBox(height: 16),
                                                  ],
                                                );
                                              }
                                              return const SizedBox(height: 16);
                                            },
                                          ),
                                          PrimaryButton(
                                            text: "Invite Friends",
                                            voidCallback: () {
                                              showInvitationDialog();
                                            },
                                            width: double.infinity,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ))
                        : Container(
                            // height: Get.height * 0.52,
                            width: Get.width,
                            margin: EdgeInsets.only(
                                left: global.commonPadding + 10, right: global.commonPadding + 10, top: 60, bottom: 35),
                            child: CustomPaint(
                              painter: RPSCustomPainter(color: theme.getAppinioFirstBGColor()),
                              child: Container(
                                width: Get.width,
                                padding: const EdgeInsets.all(20),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                            ),
                          )
                    : meetController.currentCardStep == 1
                        ? Stack(
                            children: [
                              Container(
                                margin: const EdgeInsets.only(left: 20, right: 20, top: 30, bottom: 15),
                                height: Get.height * 0.6,
                                width: Get.width,
                                padding: EdgeInsets.only(left: 50, right: 50),
                                decoration: BoxDecoration(
                                    image: DecorationImage(
                                        image: AssetImage(colorController.selectedColor == "Green"
                                            ? 'assets/images/gradientGreenBG.png'
                                            : "assets/images/gredientOrangeBG.png"),
                                        fit: BoxFit.fill),
                                    borderRadius: BorderRadius.circular(25)),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "We have lots more people for you to meet.",
                                      style: Theme.of(context).primaryTextTheme.bodyLarge,
                                      textAlign: TextAlign.center,
                                    ),
                                    PrimaryButton(
                                      voidCallback: () {
                                        if (global.user!.isPremiumUser!) {
                                          meetController.currentCardStep = 0;
                                          currentCardIndex = 0;
                                          meetController.update();
                                        } else {
                                          meetController.currentCardStep = 2;
                                          meetController.update();
                                        }
                                      },
                                      width: Get.width - 190,
                                      margine: EdgeInsets.only(top: 15),
                                      text: "Load more profiles",
                                    )
                                  ],
                                ),
                              ),
                              Positioned(
                                top: 18,
                                right: 13,
                                child: InkWell(
                                  onTap: () {
                                    meetController.currentCardStep = 0;
                                    currentCardIndex = 0;
                                    meetController.update();
                                    setState(() {});
                                  },
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: global.getCommonGradient(),
                                      color: global.getCommonGradient() == null ? Theme.of(context).primaryColor : null,
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : meetController.currentCardStep == 3
                            ? // Expand Search Card (Step 3)
                            Stack(
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(left: 20, right: 20, top: 30, bottom: 15),
                                    height: Get.height * 0.6,
                                    width: Get.width,
                                    padding: EdgeInsets.only(left: 40, right: 40),
                                    decoration: BoxDecoration(
                                        image: DecorationImage(
                                            image: AssetImage(colorController.selectedColor == "Green"
                                                ? 'assets/images/gradientGreenBG.png'
                                                : "assets/images/gredientOrangeBG.png"),
                                            fit: BoxFit.fill),
                                        borderRadius: BorderRadius.circular(25)),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.location_on_outlined,
                                          color: Colors.white,
                                          size: 48,
                                        ),
                                        SizedBox(height: 16),
                                        Text(
                                          "Expand your search",
                                          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                          textAlign: TextAlign.center,
                                        ),
                                        SizedBox(height: 12),
                                        Text(
                                          "Find more people by expanding your search radius from ${meetController.meetFilter.getEffectiveRadius()} to ${meetController.meetFilter.getNextRadius().toInt()} miles.",
                                          style: Theme.of(context).primaryTextTheme.bodyMedium,
                                          textAlign: TextAlign.center,
                                        ),
                                        SizedBox(height: 24),
                                        meetController.isExpandingRadius
                                            ? Padding(
                                                padding: const EdgeInsets.all(15),
                                                child: CircularProgressIndicator(
                                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                                ),
                                              )
                                            : PrimaryButton(
                                                voidCallback: () async {
                                                  await meetController.expandSearchRadius();
                                                  meetController.currentCardStep = 0;
                                                  currentCardIndex = 0;
                                                  meetController.update();
                                                  setState(() {});
                                                },
                                                width: Get.width - 160,
                                                margine: EdgeInsets.only(top: 0),
                                                text:
                                                    "Expand to ${meetController.meetFilter.getNextRadius().toInt()} miles",
                                              ),
                                        SizedBox(height: 12),
                                        TextButton(
                                          onPressed: () {
                                            meetController.currentCardStep = 1; // Go to load more card
                                            meetController.update();
                                          },
                                          child: Text(
                                            "Skip for now",
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.8),
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Positioned(
                                    top: 18,
                                    right: 13,
                                    child: InkWell(
                                      onTap: () {
                                        meetController.currentCardStep = 0;
                                        currentCardIndex = 0;
                                        meetController.update();
                                        setState(() {});
                                      },
                                      child: Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: global.getCommonGradient(),
                                          color: global.getCommonGradient() == null
                                              ? Theme.of(context).primaryColor
                                              : null,
                                        ),
                                        child: Center(
                                          child: Icon(
                                            Icons.close,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(left: 20, right: 20, top: 30, bottom: 15),
                                    height: Get.height * 0.6,
                                    width: Get.width,
                                    padding: EdgeInsets.only(left: 25, right: 25, top: 0, bottom: 0),
                                    decoration: BoxDecoration(
                                        image: DecorationImage(
                                            image: AssetImage(colorController.selectedColor == "Green"
                                                ? 'assets/images/gradientGreenBG.png'
                                                : "assets/images/gredientOrangeBG.png"),
                                            fit: BoxFit.fill),
                                        color: const Color(0xFFC9E9E7).withOpacity(0.99),
                                        borderRadius: BorderRadius.circular(25)),
                                    child: Center(
                                      child: SingleChildScrollView(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(),
                                              child: Stack(
                                                alignment: Alignment.centerRight,
                                                children: [
                                                  Padding(
                                                    padding: const EdgeInsets.only(left: 15),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                      children: [
                                                        Text(
                                                          "Upgrade to premium",
                                                          style: Theme.of(context).primaryTextTheme.bodyLarge,
                                                        ),
                                                        Padding(
                                                          padding: const EdgeInsets.only(top: 0),
                                                          child: Text(
                                                            "Discover deeper connections and cosmic insights, without limits.",
                                                            style: Theme.of(context)
                                                                .primaryTextTheme
                                                                .displaySmall!
                                                                .copyWith(
                                                                    fontSize: 14,
                                                                    color: theme.secondaryBlueColor.withOpacity(0.5)),
                                                            textAlign: TextAlign.center,
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.only(bottom: 20, top: 30),
                                              child: Column(
                                                children: [
                                                  Padding(
                                                      padding: EdgeInsets.only(left: 25, right: 25),
                                                      child: Row(
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        children: [
                                                          Column(
                                                            children: [
                                                              CircleAvatar(
                                                                radius: 30,
                                                                backgroundColor: Colors.white,
                                                                child: Center(
                                                                  child: Image.asset(
                                                                    "assets/images/cards.png",
                                                                    height: 27,
                                                                  ),
                                                                ),
                                                              ),
                                                              Padding(
                                                                padding: EdgeInsets.only(top: 10),
                                                                child: Text("Unlimited Cards",
                                                                    style: Theme.of(context).textTheme.labelSmall),
                                                              )
                                                            ],
                                                          ),
                                                          Column(
                                                            children: [
                                                              CircleAvatar(
                                                                radius: 30,
                                                                backgroundColor: Colors.white,
                                                                child: Center(
                                                                  child: Image.asset(
                                                                    "assets/images/userGroup.png",
                                                                    height: 27,
                                                                  ),
                                                                ),
                                                              ),
                                                              Padding(
                                                                padding: EdgeInsets.only(top: 10),
                                                                child: Text(
                                                                  "Unlimited Meets",
                                                                  style: Theme.of(context).textTheme.labelSmall,
                                                                ),
                                                              )
                                                            ],
                                                          ),
                                                        ],
                                                      )),
                                                  Padding(
                                                      padding: EdgeInsets.only(left: 25, right: 25, top: 20),
                                                      child: Row(
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        children: [
                                                          Column(
                                                            children: [
                                                              Padding(
                                                                padding: const EdgeInsets.only(right: 15),
                                                                child: CircleAvatar(
                                                                  radius: 30,
                                                                  backgroundColor: Colors.white,
                                                                  child: Center(
                                                                    child: Image.asset(
                                                                      "assets/images/community.png",
                                                                      height: 27,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              Padding(
                                                                padding: EdgeInsets.only(top: 10),
                                                                child: Text(
                                                                  "Unlimited Matches",
                                                                  style: Theme.of(context).textTheme.labelSmall,
                                                                ),
                                                              )
                                                            ],
                                                          ),
                                                          Column(
                                                            children: [
                                                              CircleAvatar(
                                                                radius: 30,
                                                                backgroundColor: Colors.white,
                                                                child: Center(
                                                                  child: Image.asset(
                                                                    "assets/images/chatImage.png",
                                                                    height: 27,
                                                                  ),
                                                                ),
                                                              ),
                                                              Padding(
                                                                padding: EdgeInsets.only(top: 10),
                                                                child: Text(
                                                                  "Unlimited Chats",
                                                                  style: Theme.of(context).textTheme.labelSmall,
                                                                ),
                                                              )
                                                            ],
                                                          ),
                                                        ],
                                                      )),
                                                ],
                                              ),
                                            ),
                                            Padding(
                                                padding: const EdgeInsets.only(bottom: 10),
                                                child: Column(
                                                  children: [
                                                    SubscriptionButton(
                                                      width: Get.width - 80,
                                                      onUpgradePressed: () {
                                                        Get.find<InAppPurchaseController>().requestSubscription();
                                                      },
                                                    ),
                                                    Padding(
                                                      padding: EdgeInsets.only(top: 08),
                                                      child: GestureDetector(
                                                        onTap: () {
                                                          Get.find<InAppPurchaseController>().openRedeemCodeSheet();
                                                        },
                                                        child: Text(
                                                          "I have a promo code that I’d like to use",
                                                          style: Theme.of(context).textTheme.bodySmall,
                                                        ),
                                                      ),
                                                    )
                                                  ],
                                                ))
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    // top: 40,
                                    // left: 30,
                                    top: 18,
                                    right: 13,
                                    child: InkWell(
                                      // The child that doesn't get rebuilt
                                      onTap: () {
                                        meetController.currentCardStep = 0;
                                        currentCardIndex = 0;
                                        meetController.update();
                                        setState(() {});
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            // BoxShadow(
                                            //   color: Colors.black
                                            //       .withOpacity(
                                            //           0.12), // A subtle shadow color
                                            //   spreadRadius: 3.5,
                                            //   blurRadius: 5,
                                            // ),
                                          ],
                                        ),
                                        child: CircleAvatar(
                                          backgroundColor: Theme.of(context).primaryColor,
                                          radius: 17,
                                          child: Center(
                                            child: Icon(
                                              Icons.close,
                                              color: Colors.white,
                                              size: 20,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
              }),
              // ExpandSearchButton removed for card view - using dedicated card (step 3) instead
              // RadiusIndicator for maximum radius removed for card view - using dedicated card instead
              GetBuilder<MeetController>(builder: (c) {
                return
                    // !(!global.user!.isPremiumUser! &&
                    //         currentCardIndex >= meetController.onneMeet!.userList!.length)
                    meetController.currentCardStep == 0 && meetController.onneMeet!.userList!.length > 0
                        ? Positioned(
                            bottom: 20,
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: () async {
                                    // Check if user should be blocked on last card (no more data, can't expand)
                                    bool isBlockedOnLastCard =
                                        (currentCardIndex == (meetController.onneMeet!.userList!.length) - 1) &&
                                            global.user!.isPremiumUser! &&
                                            meetController.isAllDataLoadedCardView &&
                                            !meetController.meetFilter.canExpandRadius();

                                    if (isBlockedOnLastCard) {
                                      // User is stuck on last card - just dislike without swiping
                                      meetController
                                          .dislikeProfile(meetController.onneMeet!.userList![currentCardIndex].userFk!);
                                    } else {
                                      // Allow swiping
                                      controllerForTodayOnne.swipeLeft();
                                    }
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.12),
                                          spreadRadius: 3.5,
                                          blurRadius: 5,
                                        ),
                                      ],
                                    ),
                                    child: CircleAvatar(
                                      backgroundColor: Colors.white,
                                      radius: 25,
                                      child: Center(
                                        child: Image.asset("assets/images/dislikeImage.png", height: 15),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 15),
                                  child: InkWell(
                                    onTap: () async {
                                      // Check if user should be blocked on last card (no more data, can't expand)
                                      bool isBlockedOnLastCard =
                                          (currentCardIndex == (meetController.onneMeet!.userList!.length) - 1) &&
                                              global.user!.isPremiumUser! &&
                                              meetController.isAllDataLoadedCardView &&
                                              !meetController.meetFilter.canExpandRadius();

                                      if (isBlockedOnLastCard) {
                                        // User is stuck on last card - just like without swiping
                                        meetController
                                            .likeProfile(meetController.onneMeet!.userList![currentCardIndex].userFk!);
                                      } else {
                                        // Allow swiping
                                        controllerForTodayOnne.swipeRight();
                                      }
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.12),
                                            spreadRadius: 3.5,
                                            blurRadius: 5,
                                          ),
                                        ],
                                      ),
                                      child: CircleAvatar(
                                        backgroundColor: Colors.white,
                                        radius: 25,
                                        child: Center(
                                          child: Image.asset("assets/images/likeImage.png", height: 20),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : SizedBox();
              })
            ],
          ),
        ),
      ],
    );
  }

  Widget getGridViewWidget() {
    return Padding(
      padding: EdgeInsets.only(top: global.commonPadding),
      child: Stack(
        children: [
          Container(
            margin: EdgeInsets.only(top: 100),
            color: Theme.of(context).primaryColorLight,
            // color: Colors.white,
          ),
          GetBuilder<MeetController>(
            builder: (C) {
              return (meetController.isGridViewLoaded)
                  ? meetController.onneMeet!.userList!.isNotEmpty
                      ? SingleChildScrollView(
                          controller: scrollController,
                          child: Column(
                            children: [
                              // Background refresh indicator
                              GetBuilder<MeetController>(
                                builder: (controller) {
                                  return controller.isBackgroundRefreshing
                                      ? Container(
                                          margin: EdgeInsets.only(
                                            left: global.commonPadding,
                                            right: global.commonPadding,
                                            top: 10,
                                            bottom: 5,
                                          ),
                                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                Theme.of(context).primaryColor.withOpacity(0.1),
                                                Theme.of(context).primaryColor.withOpacity(0.05),
                                              ],
                                              begin: Alignment.centerLeft,
                                              end: Alignment.centerRight,
                                            ),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: Theme.of(context).primaryColor.withOpacity(0.2),
                                              width: 1,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              SizedBox(
                                                height: 16,
                                                width: 16,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor: AlwaysStoppedAnimation<Color>(
                                                    Theme.of(context).primaryColor,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 10),
                                              Text(
                                                "Refreshing data...",
                                                style: TextStyle(
                                                  color: Theme.of(context).primaryColor,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      : SizedBox.shrink();
                                },
                              ),
                              // Add RadiusIndicator at the top
                              GetBuilder<MeetController>(
                                builder: (controller) {
                                  return RadiusIndicator(
                                    currentRadius: controller.meetFilter.radius,
                                    resultCount: controller.currentRadiusResultCountGridView,
                                    margin: EdgeInsets.only(
                                      left: global.commonPadding,
                                      right: global.commonPadding,
                                      top: 10,
                                      bottom: 10,
                                    ),
                                    isLoading: controller.isExpandingRadius, // Show loading during expansion
                                  );
                                },
                              ),
                              Container(
                                  // color: Colors.red,
                                  padding: EdgeInsets.zero,
                                  margin: EdgeInsets.only(
                                      bottom: 10, left: global.commonPadding, right: global.commonPadding, top: 0),
                                  child: RefreshIndicator(
                                    onRefresh: () async {
                                      if (meetController.isGridView) {
                                        meetController.isGridViewLoaded = false;
                                      } else {
                                        meetController.isCardViewLoaded = false;
                                      }
                                      meetController.clearDataForLazyLoading();
                                      meetController.getMeetUsersGridView(false);
                                      meetController.switchToGridView();
                                      meetController.getMeetUsersCardView(false);
                                    },
                                    child: GridView.builder(
                                        // controller: scrollController,
                                        physics: NeverScrollableScrollPhysics(),
                                        padding: EdgeInsets.zero,
                                        shrinkWrap: true,
                                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 3,
                                          crossAxisSpacing: 10,
                                          mainAxisExtent: 150,
                                          // mainAxisSpacing: 15,
                                        ),
                                        itemCount: meetController.onneMeet!.userList!.length,
                                        itemBuilder: (BuildContext context, int index) {
                                          // return Container(color: Colors.yellow, child: CommonMeetUserWidget(percentage: 25, radius: 40));
                                          // return Container(
                                          //   height: 15,
                                          //   width: 15,
                                          //   color: Colors.yellow,
                                          //   child: Center(
                                          //     child: Text("Hello"),
                                          //   ),
                                          // );
                                          return GestureDetector(
                                            onTap: () async {
                                              Get.to(() => ProfileScreen(
                                                        isForAnotherUser: true,
                                                        name: (meetController.onneMeet!.userList![index].name != "" &&
                                                                meetController.onneMeet!.userList![index].name != null)
                                                            ? meetController.onneMeet!.userList![index].name
                                                            : meetController.onneMeet!.userList![index].firstName,
                                                        userFK: meetController.onneMeet!.userList![index].userFk!,
                                                      ))!
                                                  .then(
                                                (value) {
                                                  // Get.find<BottomNavController>().currentIndex = 2;
                                                  // Get.find<BottomNavController>().update();
                                                  // meetController.isMeetLoaded = false;
                                                  // meetController.clearDataForLazyLoading();
                                                  // meetController.getMeetUsers(false);
                                                },
                                              );
                                              // global.showOnlyLoaderDialog(Get.context);
                                              // await Get.find<ProfileController>().getGeneralProfileDetail(
                                              //     meetController.onneMeet!.userList![index].userFk!);
                                              // global.hideLoader();
                                            },
                                            child: Container(
                                                // color: Colors.yellow,
                                                child: Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Center(
                                                    child: CommonMeetUserWidget(
                                                  percentage: meetController
                                                          .onneMeet!.userList![index].compatibilityPercentage ??
                                                      0,
                                                  radius: 45,
                                                  isFromMeet: true,
                                                  imageUrl: meetController.onneMeet!.userList![index].profilePhotoUrl,
                                                  isOnline: meetController.onneMeet!.userList![index].isOnline ?? false,
                                                )),
                                                Padding(
                                                  padding: const EdgeInsets.only(top: 20),
                                                  child: Text(
                                                    (meetController.onneMeet!.userList![index].name != "" &&
                                                            meetController.onneMeet!.userList![index].name != null)
                                                        ? "${meetController.onneMeet!.userList![index].name!.split(" ")[0]}"
                                                        : "${meetController.onneMeet!.userList![index].firstName!.split(" ")[0]}",
                                                    style: Theme.of(context).textTheme.displayMedium,
                                                    textAlign: TextAlign.center,
                                                  ),
                                                )
                                              ],
                                            )),
                                          );
                                        }),
                                  )),
                              (meetController.isGridView
                                      ? (meetController.isMoreDataAvailableGridView == true &&
                                          !meetController.isAllDataLoadedGridView)
                                      : (meetController.isMoreDataAvailableCardView == true &&
                                          !meetController.isAllDataLoadedCardView))
                                  ? Center(
                                      child: Container(
                                        margin: const EdgeInsets.only(bottom: 10),
                                        height: 20,
                                        width: 20,
                                        child: const CircularProgressIndicator(),
                                      ),
                                    )
                                  : const SizedBox(),
                              // Add ExpandSearchButton when needed
                              GetBuilder<MeetController>(
                                builder: (controller) {
                                  return (controller.showExpandSearchButton || controller.isExpandingRadius)
                                      ? ExpandSearchButton(
                                          currentRadius: controller.meetFilter.radius ?? 50.0,
                                          nextRadius: controller.meetFilter.getNextRadius(),
                                          onTap: () => controller.expandSearchRadius(),
                                          isLoading: controller.isExpandingRadius,
                                          margin: EdgeInsets.only(
                                            left: global.commonPadding,
                                            right: global.commonPadding,
                                            top: 10,
                                            bottom: 20,
                                          ),
                                        )
                                      : const SizedBox();
                                },
                              ),
                              // meetController.onneMeet!.isPremiumAccount == false
                              //     ? PrimaryButton(
                              //         height: 40,
                              //         margine: EdgeInsets.only(bottom: 10, left: global.commonPadding, right: global.commonPadding),
                              //         text: "Unlock Unlimited for \$2.99 / month",
                              //         voidCallback: () {
                              //           Get.find<InAppPurchaseController>().requestSubscription();
                              //         },
                              //       )
                              //     : const SizedBox()
                            ],
                          ),
                        )
                      : Column(
                          children: [
                            // Show RadiusIndicator at top for empty state
                            GetBuilder<MeetController>(
                              builder: (controller) {
                                final hasLocationFilter =
                                    controller.meetFilter.placeId != null && controller.meetFilter.placeId!.isNotEmpty;
                                if (hasLocationFilter) {
                                  return RadiusIndicator(
                                    currentRadius: controller.meetFilter.radius ?? 50.0,
                                    resultCount: 0,
                                    margin: EdgeInsets.only(
                                      left: global.commonPadding,
                                      right: global.commonPadding,
                                      top: 10,
                                      bottom: 10,
                                    ),
                                    forceShow: true,
                                    isLoading: controller.isExpandingRadius, // Show loading during expansion
                                  );
                                }
                                return const SizedBox();
                              },
                            ),
                            Expanded(
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 40),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        colorController.isDarkMode!
                                            ? "assets/images/meetWhite.png"
                                            : "assets/images/meetBlack.png",
                                        height: 70,
                                        color: Get.find<ColorController>().isDarkMode == true
                                            ? Colors.white70
                                            : Colors.black54,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        "No users available.",
                                        style: TextStyle(
                                            color: Get.find<ColorController>().isDarkMode == true
                                                ? Colors.white70
                                                : Colors.black),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 20),
                                      // Show expand search button if location filter is applied
                                      GetBuilder<MeetController>(
                                        builder: (controller) {
                                          final hasLocationFilter = controller.meetFilter.placeId != null &&
                                              controller.meetFilter.placeId!.isNotEmpty;
                                          final canExpand = controller.meetFilter.canExpandRadius();

                                          if (hasLocationFilter && canExpand) {
                                            return Column(
                                              children: [
                                                Text(
                                                  "Try expanding your search to find more people.",
                                                  style: TextStyle(
                                                      color: Get.find<ColorController>().isDarkMode == true
                                                          ? Colors.white54
                                                          : Colors.black54,
                                                      fontSize: 13),
                                                  textAlign: TextAlign.center,
                                                ),
                                                const SizedBox(height: 16),
                                                ExpandSearchButton(
                                                  currentRadius: controller.meetFilter.radius ?? 50.0,
                                                  nextRadius: controller.meetFilter.getNextRadius(),
                                                  onTap: () => controller.expandSearchRadius(),
                                                  isLoading: controller.isExpandingRadius,
                                                  margin: EdgeInsets.zero,
                                                ),
                                                const SizedBox(height: 20),
                                              ],
                                            );
                                          }
                                          return const SizedBox(height: 20);
                                        },
                                      ),
                                      PrimaryButton(
                                        text: "Invite Friends",
                                        voidCallback: () {
                                          showInvitationDialog();
                                        },
                                        width: double.infinity,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                  : Center(
                      child: CircularProgressIndicator(),
                    );
            },
          ),
        ],
      ),
    );
  }

  Future<void> sortSheet() async {
    return showModalBottomSheet(
        isScrollControlled: true,
        // constraints: BoxConstraints(minHeight: 100),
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
                  child: SingleChildScrollView(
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
                              color: colorController.isDarkMode!
                                  ? Theme.of(context).primaryColorLight
                                  : Color(0xFFFAFAFA)),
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
                                  meetController.meetFilter.sortColumn = 'Name';
                                  meetController.meetFilter.sortOrder = 'ASC';
                                  Get.back(result: meetController.meetFilter);
                                },
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    top: 20,
                                    bottom: 10,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "By Name (A-Z)",
                                        style: TextStyle(
                                            color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                            fontSize: 17),
                                      ),
                                      meetController.meetFilter.sortColumn == 'Name' &&
                                              meetController.meetFilter.sortOrder == 'ASC'
                                          ? Padding(
                                              padding: const EdgeInsets.only(left: 5),
                                              child: Icon(
                                                Icons.check,
                                                color: colorController.isDarkMode! ? Colors.white : Colors.black,
                                              ),
                                            )
                                          : SizedBox()
                                    ],
                                  ),
                                ),
                              ),
                              Divider(),
                              GestureDetector(
                                onTap: () {
                                  meetController.meetFilter.sortColumn = 'Name';
                                  meetController.meetFilter.sortOrder = 'DESC';
                                  Get.back(result: meetController.meetFilter);
                                },
                                child: Padding(
                                  padding: EdgeInsets.only(top: 10, bottom: 10),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "By Name (Z-A)",
                                        style: TextStyle(
                                            color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                            fontSize: 17),
                                      ),
                                      meetController.meetFilter.sortColumn == 'Name' &&
                                              meetController.meetFilter.sortOrder == 'DESC'
                                          ? Padding(
                                              padding: const EdgeInsets.only(left: 5),
                                              child: Icon(
                                                Icons.check,
                                                color: colorController.isDarkMode! ? Colors.white : Colors.black,
                                              ),
                                            )
                                          : SizedBox()
                                    ],
                                  ),
                                ),
                              ),
                              Divider(),
                              GestureDetector(
                                onTap: () {
                                  meetController.meetFilter.sortColumn = 'Compatibility';
                                  meetController.meetFilter.sortOrder = 'DESC';
                                  Get.back(result: meetController.meetFilter);
                                },
                                child: Padding(
                                  padding: EdgeInsets.only(top: 10, bottom: 10),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "By Compatibility (100-0%)",
                                        style: TextStyle(
                                            color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                            fontSize: 17),
                                      ),
                                      meetController.meetFilter.sortColumn == 'Compatibility' &&
                                              meetController.meetFilter.sortOrder == 'DESC'
                                          ? Padding(
                                              padding: const EdgeInsets.only(left: 5),
                                              child: Icon(
                                                Icons.check,
                                                color: colorController.isDarkMode! ? Colors.white : Colors.black,
                                              ),
                                            )
                                          : SizedBox()
                                    ],
                                  ),
                                ),
                              ),
                              Divider(),
                              GestureDetector(
                                onTap: () {
                                  meetController.meetFilter.sortColumn = 'Compatibility';
                                  meetController.meetFilter.sortOrder = 'ASC';
                                  Get.back(result: meetController.meetFilter);
                                },
                                child: Padding(
                                  padding: EdgeInsets.only(top: 10, bottom: 10),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "By Compatibility (0-100%)",
                                        style: TextStyle(
                                            color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                            fontSize: 17),
                                      ),
                                      meetController.meetFilter.sortColumn == 'Compatibility' &&
                                              meetController.meetFilter.sortOrder == 'ASC'
                                          ? Padding(
                                              padding: const EdgeInsets.only(left: 5),
                                              child: Icon(
                                                Icons.check,
                                                color: colorController.isDarkMode! ? Colors.white : Colors.black,
                                              ),
                                            )
                                          : SizedBox()
                                    ],
                                  ),
                                ),
                              ),
                              Divider(),
                              GestureDetector(
                                onTap: () {
                                  meetController.meetFilter.sortColumn = 'Distance';
                                  meetController.meetFilter.sortOrder = 'ASC';
                                  Get.back(result: meetController.meetFilter);
                                },
                                child: Padding(
                                  padding: EdgeInsets.only(top: 10, bottom: 10),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "By Distance (Ascending)",
                                        style: TextStyle(
                                            color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                            fontSize: 17),
                                      ),
                                      meetController.meetFilter.sortColumn == 'Distance' &&
                                              meetController.meetFilter.sortOrder == 'ASC'
                                          ? Padding(
                                              padding: const EdgeInsets.only(left: 5),
                                              child: Icon(
                                                Icons.check,
                                                color: colorController.isDarkMode! ? Colors.white : Colors.black,
                                              ),
                                            )
                                          : SizedBox()
                                    ],
                                  ),
                                ),
                              ),
                              Divider(),
                              GestureDetector(
                                onTap: () {
                                  meetController.meetFilter.sortColumn = 'Distance';
                                  meetController.meetFilter.sortOrder = 'DESC';
                                  Get.back(result: meetController.meetFilter);
                                },
                                child: Padding(
                                  padding: EdgeInsets.only(top: 10, bottom: 0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "By Distance (Descending)",
                                        style: TextStyle(
                                            color: colorController.isDarkMode! ? Color(0xFFFFFFFF) : Color(0xFF000000),
                                            fontSize: 17),
                                      ),
                                      meetController.meetFilter.sortColumn == 'Distance' &&
                                              meetController.meetFilter.sortOrder == 'DESC'
                                          ? Padding(
                                              padding: const EdgeInsets.only(left: 5),
                                              child: Icon(
                                                Icons.check,
                                                color: colorController.isDarkMode! ? Colors.white : Colors.black,
                                              ),
                                            )
                                          : SizedBox()
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.back();
                          },
                          child: Container(
                            margin: EdgeInsets.only(top: 10, left: 2, right: 2, bottom: Platform.isIOS ? 25 : 15),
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
                  ),
                );
              },
            );
          });
        }).then(
      (value) async {
        // if (value != null) {
        //   meetController.clearDataForLazyLoading();
        //   await meetController.getMeetUsersGridView(false);
        //   meetController.getMeetUsersCardView(false);
        //   if (meetController.isGridView) {
        //     meetController.switchToGridView();
        //   } else {
        //     meetController.switchToCardView();
        //   }
        //   meetController.isSorted = true;
        // }
        if (value != null) {
          // Apply sort in background (non-blocking)
          // This shows existing data while loading new sorted data
          meetController.isSorted = true;
          _applyFilterInBackground();
        }
      },
    );
  }

  void paginateTask() {
    scrollController.addListener(() async {
      if (global.user!.isPremiumUser!) {
        if (scrollController.position.pixels == scrollController.position.maxScrollExtent &&
            !meetController.isDataActuallyLoadingForFirstTime &&
            !meetController.isAllDataLoaded) {
          if (meetController.isGridView) {
            // Grid view logic
            meetController.isMoreDataAvailableGridView = true;
            meetController.isDataActuallyLoadingForFirstTimeGridView = true;
            meetController.update();
            meetController.pageNumber++;
            meetController.gridViewPageNumber++;
            await meetController.getMeetUsersGridView(true);
            meetController.isMoreDataAvailableGridView = false;
            meetController.isDataActuallyLoadingForFirstTimeGridView = false;
          } else {
            // Card view logic
            meetController.isMoreDataAvailableCardView = true;
            meetController.isDataActuallyLoadingForFirstTimeCardView = true;
            meetController.update();
            meetController.pageNumber++;
            meetController.cardViewPageNumber++;
            await meetController.getMeetUsersCardView(true);
            meetController.isMoreDataAvailableCardView = false;
            meetController.isDataActuallyLoadingForFirstTimeCardView = false;
          }
          meetController.update();
        }
      }
    });
  }

  Future<void> filterSheetForMeet() async {
    return showModalBottomSheet(
        isScrollControlled: true,
        constraints: BoxConstraints(maxHeight: Get.height - 100),
        backgroundColor: colorController.isDarkMode! ? theme.secondaryBlueColor : Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(70), // Specify the desired radius here
          ),
        ),
        context: context,
        builder: (BuildContext context) {
          return GetBuilder<MeetController>(builder: (C) {
            return StatefulBuilder(
              builder: (context, setState1) {
                return Padding(
                  padding: EdgeInsets.only(left: global.commonPadding, right: global.commonPadding, top: 20),
                  child: Column(
                    // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    // alignment: Alignment.bottomCenter,
                    children: [
                      // Positioned(
                      //   top: 0,
                      //   child: Container(
                      //     color: Colors.white,
                      //     padding: const EdgeInsets.only(top: 20, bottom: 20),
                      //     child: PrimarySecondaryButton(
                      //       primaryText: "Apply Filters",
                      //       secondaryText: "Cancel",
                      //     ),
                      //   ),
                      // ),
                      Column(
                        children: [
                          Center(
                            child: Container(
                              margin: EdgeInsets.only(bottom: 20),
                              width: 70,
                              height: 05,
                              color: theme.getCommonGreyBGColor(),
                            ),
                          ),
                          Stack(
                            alignment: Alignment.centerRight,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Filters",
                                    style: Theme.of(context).primaryTextTheme.titleMedium!.copyWith(fontSize: 24),
                                  )
                                ],
                              ),
                              GestureDetector(
                                onTap: () {
                                  Get.back();
                                },
                                child: Container(
                                  padding: EdgeInsets.all(08),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: colorController.isDarkMode! ? const Color(0xFF242548) : Colors.transparent,
                                  ),
                                  height: 35,
                                  width: 35,
                                  margin: EdgeInsets.only(right: 15),
                                  child: Center(
                                      child: Image.asset(
                                    "assets/images/icon-close.png",
                                    height: 25,
                                  )),
                                ),
                              )
                            ],
                          ),
                        ],
                      ),
                      Expanded(
                        // color: Colors.red,
                        // height: Get.height - 300,
                        child: Container(
                          // color: Colors.red,
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 15, bottom: 10),
                                  child: Text(
                                    "Location",
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                meetController.isCurrentLocationEnabled == true
                                    ? Padding(
                                        padding: const EdgeInsets.only(top: 0),
                                        child: CommonTextFormField(
                                          enabled: false,
                                          // enableBorderColor: colorController.isDarkMode == false ? Color.fromARGB(255, 12, 13, 14) : Color(0xFF474767),
                                          prefixIcon: Container(
                                            height: 18,
                                            width: 18,
                                            child: Center(
                                              child: Image.asset(
                                                "assets/images/location-add.png",
                                                height: 20,
                                              ),
                                            ),
                                          ),
                                          hintText:
                                              "Current location (${meetController.currentLocation?.locality ?? ""})",
                                        ),
                                      )
                                    : GetBuilder<MeetController>(builder: (c) {
                                        // loginController.cTypeAhead = loginController.cTypeAhead;
                                        return TypeAheadField<Suggestion>(
                                          // hideOnUnfocus: false,
                                          // controller: loginController.cTypeAhead,
                                          // focusNode: loginController.fTypeAhead,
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
                                                hintText: "Enter your location",
                                                // prefixIcon: Padding(
                                                //   padding: const EdgeInsets.all(0.0),
                                                //   child: Icon(
                                                //     Icons.lock_outline_rounded,
                                                //     size: 18,
                                                //     color: focusNode.hasFocus
                                                //         ? Theme.of(context).primaryColor
                                                //         : colorController.isDarkMode == false
                                                //             ? const Color(0xFF8A8D90)
                                                //             : const Color(0xFF8A8D90),
                                                //   ),
                                                // ),
                                                prefixIcon: Container(
                                                  height: 18,
                                                  width: 18,
                                                  child: Center(
                                                    child: Image.asset("assets/images/location-add.png",
                                                        height: 20,
                                                        color: focusNode.hasFocus
                                                            ? Theme.of(context).primaryColor
                                                            : const Color(0xFF8A8D90)),
                                                  ),
                                                ),
                                                // Add clear button when there's text
                                                suffixIcon: selectedPlaceText.isNotEmpty
                                                    ? IconButton(
                                                        icon: Icon(
                                                          Icons.close,
                                                          size: 20,
                                                          color: const Color(0xFF8A8D90),
                                                        ),
                                                        onPressed: () {
                                                          // Clear the location selection
                                                          selectedPlaceText = "";
                                                          meetController.selectedLocationPlaceId = null;
                                                          controller.clear();
                                                          setState1(() {});
                                                          meetController.update();
                                                        },
                                                      )
                                                    : null,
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
                                            // meetController.cTypeAhead.text = city.description;
                                            meetController.update();
                                            selectedPlaceText = city.description;
                                            meetController.selectedLocationPlaceId = city.placeId;
                                            setState(() {});
                                            setState1(() {});
                                            // FocusScope.of(context).unfocus();
                                            // searchAndNavigate2(city.name!, city.locationGeoPoint!);
                                            // FocusScope.of(context).unfocus();
                                          },
                                        );
                                      }),
                                Padding(
                                  padding: EdgeInsets.only(top: 25),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Use Current Location",
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                      // Stack(
                                      //   alignment: Alignment.center,
                                      //   children: [
                                      //     // meetController.isCurrentLocationEnabled == true
                                      //     //     ?
                                      //     Container(
                                      //       width: 55, // Adjust size accordingly
                                      //       height: 32,
                                      //       decoration: BoxDecoration(
                                      //         borderRadius: BorderRadius.circular(20),
                                      //         gradient: meetController.isCurrentLocationEnabled == true
                                      //             ? LinearGradient(
                                      //                 colors: theme.availableColors.where((element) => element['colorName'] == colorController.selectedColor).first['gradientColors'].isNotEmpty ? theme.availableColors.where((element) => element['colorName'] == colorController.selectedColor).first['gradientColors'] : [theme.availableColors.where((element) => element['colorName'] == colorController.selectedColor).first['colorCode'], theme.availableColors.where((element) => element['colorName'] == colorController.selectedColor).first['colorCode']],
                                      //                 // : [const Color(0xFF8A8D90), const Color(0xFF8A8D90)],
                                      //                 begin: Alignment(1.0, -0.3), // This both are accoring to the figma
                                      //                 end: Alignment(-1.0, 1.0),
                                      //                 stops: [0.1621, 1.0],
                                      //               )
                                      //             : null,
                                      //         color: theme.getCommonGreyBGColor(),
                                      //       ),
                                      //     ),
                                      //     // : Container(
                                      //     //     width: 55, // Adjust size accordingly
                                      //     //     height: 32,
                                      //     //     decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: theme.getCommonGreyBGColor()),
                                      //     //   ),
                                      //     Container(
                                      //         child: CupertinoSwitch(
                                      //       thumbColor: colorController.isDarkMode! ? theme.secondaryBlueColor : null,
                                      //       value: meetController.isCurrentLocationEnabled!,
                                      //       onChanged: (val) {
                                      //         meetController.isCurrentLocationEnabled = val;
                                      //         meetController.update();
                                      //         if (val == true && meetController.currentLocation == null) {
                                      //           meetController.getCurrentLocation();
                                      //         }
                                      //       },
                                      //       activeColor: Colors.transparent,
                                      //       trackColor: Colors.transparent,
                                      //     )),
                                      //   ],
                                      // )
                                      GetBuilder<MeetController>(builder: (c) {
                                        return CommonGradientSwitch(
                                            isEnable: meetController.isCurrentLocationEnabled,
                                            voidCallback: (val) async {
                                              meetController.isCurrentLocationEnabled = val;
                                              meetController.update();
                                              setState1(() {});
                                              if (val == true && meetController.currentLocation == null) {
                                                meetController.getCurrentLocation();
                                              } else if (meetController.currentLocation != null && val == true) {
                                                List<Suggestion>? suggestions = await apiHelper.getPlaceSuggestions(
                                                    meetController.currentLocation!.locality!, global.googleAPIKey);
                                                if (suggestions != null) {
                                                  meetController.selectedLocationPlaceId = suggestions[0].placeId;
                                                }
                                                meetController.isCurrentLocationEnabled = true;
                                                meetController.update();
                                                print("currentLocation " + meetController.currentLocation.toString());
                                              } else if (val == false) {
                                                // Only clear location if it was current location (no custom text)
                                                if (selectedPlaceText.isEmpty) {
                                                  meetController.selectedLocationPlaceId = null;
                                                }
                                                // Note: we don't clear selectedPlaceText here because user might have typed a custom location
                                                meetController.update();
                                              }
                                              meetController.update();
                                              setState1(() {});
                                            });
                                      })
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 25),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        " Min. Compatibility Percentage",
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                      // SizedBox(
                                      //   width: 120,
                                      //   child: CommonDropDown(
                                      //     suggestionList: meetController.percentageList,
                                      //     hint: Text("Choose"),
                                      //     selectedValue: meetController.selectedCompatibilityPercentage,
                                      //     focusBorderColor: Colors.transparent,
                                      //     enableBorderColor: Colors.transparent,
                                      //     onChanged: (p0) {
                                      //       meetController.selectedCompatibilityPercentage = p0;

                                      //       meetController.update();
                                      //       setState1(
                                      //         () {},
                                      //       );
                                      //     },
                                      //   ),
                                      // )
                                    ],
                                  ),
                                ),
                                Padding(
                                    padding: EdgeInsets.only(top: 10),
                                    child: SfSliderTheme(
                                      data: SfSliderThemeData(
                                          tooltipBackgroundColor:
                                              colorController.isDarkMode! ? Colors.white : theme.secondaryBlueColor,
                                          tooltipTextStyle: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14,
                                            color:
                                                colorController.isDarkMode! ? theme.secondaryBlueColor : Colors.white,
                                          ),
                                          inactiveLabelStyle: Theme.of(context).textTheme.titleMedium),
                                      child: SfSlider(
                                        min: 0.0,
                                        stepSize: 10,
                                        max: 100.0,
                                        interval: 10,
                                        inactiveColor: theme.getCommonGreyBGColor(),
                                        activeColor: Theme.of(context).primaryColor,
                                        thumbIcon: colorController.isDarkMode!
                                            ? CircleAvatar(
                                                backgroundColor: Colors.white,
                                                radius: 25,
                                                child: Padding(
                                                  padding: const EdgeInsets.all(5.5),
                                                  child: Center(
                                                    child: CircleAvatar(
                                                      backgroundColor: theme.secondaryBlueColor,
                                                    ),
                                                  ),
                                                ),
                                              )
                                            : CircleAvatar(
                                                backgroundColor: theme.secondaryBlueColor,
                                                radius: 25,
                                                child: Padding(
                                                  padding: const EdgeInsets.all(5.0),
                                                  child: Center(
                                                    child: CircleAvatar(
                                                      backgroundColor: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                        showLabels: true,
                                        enableTooltip: true,
                                        value: meetController.compatibilityValue,
                                        onChanged: (value) {
                                          setState1(() {
                                            // meetController.compatibilityValue =
                                            //     (value / 10).round() * 10;
                                            meetController.compatibilityValue = value;
                                            // meetController.compatibilityValue =
                                            //     ((value / 10).round() * 10).toDouble();
                                          });
                                        },
                                      ),
                                    )),
                                Padding(
                                  padding: const EdgeInsets.only(top: 25),
                                  child: Text(
                                    "Gender",
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                Padding(
                                    padding: EdgeInsets.only(top: 15),
                                    child: GetBuilder<MatchController>(builder: (c) {
                                      return Wrap(
                                          children: List.generate(
                                        splashController.genderTypes.length,
                                        (index) {
                                          return GestureDetector(
                                            onTap: () {
                                              // splashController.genderTypes.map(
                                              //   (e) {
                                              //     e.isSelected = false;
                                              //   },
                                              // ).toList();
                                              // splashController
                                              //     .genderTypes[index]
                                              //     .isSelected = true;
                                              // splashController.genderTypes.map(
                                              //   (e) {
                                              //     e.isSelected =
                                              //         !splashController
                                              //             .genderTypes[index]
                                              //             .isSelected!;
                                              //   },
                                              // ).toList();
                                              splashController.genderTypes[index].isSelected =
                                                  !splashController.genderTypes[index].isSelected!;

                                              splashController.update();
                                              setState1(
                                                () {},
                                              );
                                            },
                                            child: GetBuilder<MatchController>(builder: (c) {
                                              return Container(
                                                margin: EdgeInsets.only(right: 10, bottom: 10),
                                                padding: EdgeInsets.only(top: 10, bottom: 10, left: 20, right: 20),
                                                decoration: BoxDecoration(
                                                  gradient: splashController.genderTypes[index].isSelected!
                                                      ? global.getCommonGradient()
                                                      : null,
                                                  borderRadius: BorderRadius.circular(50),
                                                  color: splashController.genderTypes[index].isSelected!
                                                      ? Theme.of(context).primaryColor
                                                      : theme.getCommonGreyBGColor(),
                                                ),
                                                child: Text('${splashController.genderTypes[index].text}',
                                                    style: splashController.genderTypes[index].isSelected!
                                                        ? Theme.of(context)
                                                            .textTheme
                                                            .titleMedium!
                                                            .copyWith(color: Colors.white)
                                                        : Theme.of(context).textTheme.titleMedium!.copyWith(
                                                            color: colorController.isDarkMode!
                                                                ? Colors.white
                                                                : Colors.black)),
                                              );
                                            }),
                                          );
                                        },
                                      ));
                                    })),
                                Padding(
                                  padding: EdgeInsets.only(top: 25),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Favorite",
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                      CommonGradientSwitch(
                                          isEnable: meetController.isFavorite,
                                          voidCallback: (val) {
                                            meetController.isFavorite = val;
                                            meetController.update();
                                            setState1(() {});
                                          })

                                      // Container(
                                      //     child: CupertinoSwitch(
                                      //   thumbColor: colorController.isDarkMode! ? theme.secondaryBlueColor : null,
                                      //   activeColor: Theme.of(context).primaryColor,
                                      //   value: meetController.isFavorite!,
                                      //   onChanged: (val) {
                                      //     meetController.isFavorite = val;
                                      //     meetController.update();
                                      //   },
                                      // ))
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 25),
                                  child: Text(
                                    "Age",
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 10),
                                  child: SfRangeSliderTheme(
                                    data: SfRangeSliderThemeData(
                                        tooltipBackgroundColor:
                                            colorController.isDarkMode! ? Colors.white : theme.secondaryBlueColor,
                                        tooltipTextStyle: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14,
                                          color: colorController.isDarkMode! ? theme.secondaryBlueColor : Colors.white,
                                        ),
                                        inactiveLabelStyle: Theme.of(context).textTheme.titleMedium),
                                    child: SfRangeSlider(
                                      min: 10,
                                      max: 100,
                                      // interval: 20,
                                      showTicks: false,
                                      tooltipTextFormatterCallback: (actualValue, formattedText) {
                                        // return int.parse(actualValue.toString()).toString();
                                        return actualValue.toInt().toString();
                                      },
                                      // tooltipShape: SfPaddleTooltipShape(),
                                      showLabels: true,
                                      enableTooltip: true,
                                      minorTicksPerInterval: 1,
                                      inactiveColor: theme.getCommonGreyBGColor(),
                                      showDividers: false,
                                      endThumbIcon: colorController.isDarkMode!
                                          ? CircleAvatar(
                                              backgroundColor: Colors.white,
                                              radius: 25,
                                              child: Padding(
                                                padding: const EdgeInsets.all(5.5),
                                                child: Center(
                                                  child: CircleAvatar(
                                                    backgroundColor: theme.secondaryBlueColor,
                                                  ),
                                                ),
                                              ),
                                            )
                                          : CircleAvatar(
                                              backgroundColor: theme.secondaryBlueColor,
                                              radius: 25,
                                              child: Padding(
                                                padding: const EdgeInsets.all(5.0),
                                                child: Center(
                                                  child: CircleAvatar(
                                                    backgroundColor: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                      // startThumbIcon: ,
                                      startThumbIcon: colorController.isDarkMode!
                                          ? CircleAvatar(
                                              backgroundColor: Colors.white,
                                              radius: 25,
                                              child: Padding(
                                                padding: const EdgeInsets.all(5.5),
                                                child: Center(
                                                  child: CircleAvatar(
                                                    backgroundColor: theme.secondaryBlueColor,
                                                  ),
                                                ),
                                              ),
                                            )
                                          : CircleAvatar(
                                              backgroundColor: theme.secondaryBlueColor,
                                              radius: 25,
                                              child: Padding(
                                                padding: const EdgeInsets.all(5.0),
                                                child: Center(
                                                  child: CircleAvatar(
                                                    backgroundColor: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                      activeColor: Theme.of(context).primaryColor,

                                      // thumbShape: SfThumbShape(),
                                      onChanged: (dynamic value) {
                                        setState1(() {
                                          meetController.values = value;
                                        });
                                      },
                                      values: meetController.values,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 25),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Show online only",
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                      CommonGradientSwitch(
                                          isEnable: meetController.isShowOnlineOnly,
                                          voidCallback: (val) {
                                            meetController.isShowOnlineOnly = val;
                                            meetController.update();
                                            setState1(() {});
                                          })
                                      // Container(
                                      //     child: CupertinoSwitch(
                                      //   thumbColor: colorController.isDarkMode! ? theme.secondaryBlueColor : null,
                                      //   value: meetController.isShowOnlineOnly!,
                                      //   onChanged: (val) {
                                      //     meetController.isShowOnlineOnly = val;
                                      //     meetController.update();
                                      //   },
                                      //   activeColor: Theme.of(context).primaryColor,
                                      // ))
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 15),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Profiles with photos only",
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                      CommonGradientSwitch(
                                          isEnable: meetController.isProfileWithPhoto,
                                          voidCallback: (val) {
                                            meetController.isProfileWithPhoto = val;
                                            meetController.update();
                                            setState1(() {});
                                          })
                                      // Container(
                                      //     child: CupertinoSwitch(
                                      //   thumbColor: colorController.isDarkMode! ? theme.secondaryBlueColor : null,
                                      //   value: meetController.isProfileWithPhoto ?? true,
                                      //   onChanged: (val) {
                                      //     meetController.isProfileWithPhoto = val;
                                      //     meetController.update();
                                      //   },
                                      //   activeColor: Theme.of(context).primaryColor,
                                      // ))
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 25),
                                  child: Text(
                                    "Only show people who are looking for:",
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                Padding(
                                    padding: EdgeInsets.only(top: 15),
                                    child: GetBuilder<MeetController>(builder: (c) {
                                      return Wrap(
                                          children: List.generate(
                                        meetController.lookingForList.length,
                                        (index) {
                                          return GestureDetector(
                                            onTap: () {
                                              // meetController.lookingForList.map(
                                              //   (e) {
                                              //     e['isSelected'] = false;
                                              //   },
                                              // ).toList();
                                              meetController.lookingForList[index]['isSelected'] =
                                                  !meetController.lookingForList[index]['isSelected'];
                                              meetController.update();
                                              setState1(
                                                () {},
                                              );
                                            },
                                            child: GetBuilder<MeetController>(builder: (c) {
                                              return Container(
                                                margin: EdgeInsets.only(right: 10, bottom: 10),
                                                padding: EdgeInsets.only(top: 10, bottom: 10, left: 20, right: 20),
                                                decoration: BoxDecoration(
                                                    gradient: meetController.lookingForList[index]['isSelected']
                                                        ? global.getCommonGradient()
                                                        : null,
                                                    borderRadius: BorderRadius.circular(50),
                                                    color: meetController.lookingForList[index]['isSelected']
                                                        ? Theme.of(context).primaryColor
                                                        : theme.getCommonGreyBGColor()),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Text('${meetController.lookingForList[index]['name']}',
                                                        style: meetController.lookingForList[index]['isSelected']
                                                            ? Theme.of(context)
                                                                .textTheme
                                                                .titleMedium!
                                                                .copyWith(color: Colors.white)
                                                            : Theme.of(context).textTheme.titleMedium!.copyWith(
                                                                color: colorController.isDarkMode!
                                                                    ? Colors.white
                                                                    : Colors.black)),
                                                    meetController.lookingForList[index]['isSelected']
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
                            ),
                          ),
                        ),
                      ),
                      Container(
                        color: colorController.isDarkMode! ? theme.secondaryBlueColor : Colors.white,
                        padding: EdgeInsets.only(top: 20, bottom: Platform.isIOS ? 30 : 20),
                        child: PrimarySecondaryButton(
                          primaryText: "Apply Filters",
                          secondaryText: "Reset",
                          voidCallbackForSecondaryButton: () {
                            Get.back();
                            meetController.clearFilter();
                            meetController.isFiltered = false;

                            // Apply reset in background (non-blocking)
                            // This shows existing data while loading fresh unfiltered data
                            _applyFilterInBackground();
                          },
                          voidCallbackForPrimaryButton: () async {
                            try {
                              Get.back();
                              meetController.currentCardStep = 0;
                              currentCardIndex = 0;
                              meetController.update();
                              setState(() {});
                              meetController.isFiltered = true;
                              meetController.update();
                              // if (meetController.selectedCompatibilityPercentage != null) {
                              //   meetController.meetFilter.minCompatibilityPercentage = int.parse(meetController.selectedCompatibilityPercentage!.split(" ")[1].split("%")[0]);
                              // }
                              meetController.meetFilter.minCompatibilityPercentage =
                                  meetController.compatibilityValue.toInt();
                              if (splashController.genderTypes.indexWhere((element) => element.isSelected == true) !=
                                  -1) {
                                // meetController.meetFilter.gender =
                                //     meetController.genderList.firstWhere(
                                //         (element) =>
                                //             element['isSelected'] ==
                                //             true)['name'];
                                // Check if at least one gender is selected

                                // Get all selected gender names and join them with commas
                                meetController.meetFilter.gender = splashController.genderTypes
                                    .where((element) => element.isSelected == true)
                                    .map((element) => element.code!)
                                    .join(',');
                              }
                              meetController.meetFilter.getFavoritesOnly = meetController.isFavorite;
                              meetController.meetFilter.minAge = meetController.values.start.toInt();
                              meetController.meetFilter.maxAge = meetController.values.end.toInt();
                              meetController.meetFilter.isOnline = meetController.isShowOnlineOnly;
                              // Note: Radius is reset when location filter is applied (see below)
                              // to ensure search starts fresh from the new location
                              // meetController.meetFilter.hasProfilePhoto = meetController.isProfileWithPhoto;
                              meetController.meetFilter.hasProfilePhoto = meetController.isProfileWithPhoto;
                              if (meetController.lookingForList
                                      .indexWhere((element) => element['isSelected'] == true) !=
                                  -1) {
                                String interests = "";
                                for (var i = 0; i < meetController.lookingForList.length; i++) {
                                  // meetController.meetFilter.interests += "";
                                  if (meetController.lookingForList[i]['isSelected'] == true) {
                                    interests += meetController.lookingForList[i]['name'] + ",";
                                  }
                                }
                                meetController.meetFilter.interests = interests;
                              } else {
                                meetController.meetFilter.interests = null;
                              }

                              // Handle location filtering:
                              // - Custom location (selectedPlaceText not empty): Always apply
                              // - Current location (selectedPlaceText empty): Only apply if switch is ON
                              if (meetController.selectedLocationPlaceId != null) {
                                bool isCustomLocation = selectedPlaceText.isNotEmpty;
                                bool isCurrentLocationWithSwitch =
                                    selectedPlaceText.isEmpty && meetController.isCurrentLocationEnabled == true;

                                if (isCustomLocation || isCurrentLocationWithSwitch) {
                                  meetController.meetFilter.placeId = meetController.selectedLocationPlaceId;
                                  // Reset radius to default (50 miles) when location filter is applied
                                  meetController.meetFilter.resetRadius();
                                } else {
                                  // Current location switch is OFF - don't apply location filter
                                  meetController.meetFilter.placeId = null;
                                }
                              } else {
                                // No location selected at all
                                meetController.meetFilter.placeId = null;
                              }

                              // Apply filter in background (non-blocking)
                              // This shows existing data while loading new filtered data
                              _applyFilterInBackground();
                            } catch (e) {
                              print("Error in Apply filter : " + e.toString());
                            }
                          },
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

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        // global.exitAppConfirmationDialog();
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).primaryColorLight,
        body: CommonCurve(
            height: 200,
            appbarWidget: Padding(
              padding: EdgeInsets.only(top: 15, left: global.commonPadding, right: global.commonPadding),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () {
                            sortSheet();
                          },
                          child: Stack(
                            alignment: Alignment.topRight,
                            children: [
                              CircleAvatar(
                                backgroundColor: const Color(0xFF242548),
                                // backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                radius: 22,
                                child: Center(
                                  child: Image.asset(
                                    "assets/images/sort-arrow-down.png",
                                    height: 24,
                                  ),
                                ),
                              ),
                              GetBuilder<MeetController>(builder: (c) {
                                return meetController.isSorted!
                                    ? Container(
                                        height: 12,
                                        width: 12,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Theme.of(context).primaryColor,
                                        ),
                                      )
                                    : const SizedBox();
                              })
                            ],
                          ),
                        ),
                        Text(
                          "ONNE MEET",
                          style: Theme.of(context).appBarTheme.titleTextStyle!.copyWith(color: Colors.white),
                        ),

                        // GestureDetector(
                        //   onTap: () {
                        //     if (colorController.isDarkMode!) {
                        //       Get.find<BottomNavController>().isBottomBgBlack = false;
                        //       Get.find<BottomNavController>().update();
                        //     } else {
                        //       Get.find<BottomNavController>().isBottomBgBlack = true;
                        //       Get.find<BottomNavController>().update();
                        //     }
                        //     Get.to(() => const NotificationScreen());
                        //   },
                        //   child: Container(
                        //     // color: Colors.red,
                        //     margin: EdgeInsets.only(right: 5),
                        //     child: badges.Badge(
                        //       showBadge: (notificationController.notificationCount != 0 &&  notificationController.notificationCount != null) ? true : false,
                        //       position: badges.BadgePosition.topEnd(top: -08, end: -4),
                        //       badgeStyle: badges.BadgeStyle(padding: EdgeInsets.all(05), badgeColor: Theme.of(context).primaryColor),
                        //       badgeContent: GetBuilder<NotificationController>(builder: (c) {
                        //         return Padding(
                        //           padding: const EdgeInsets.all(1.0),
                        //           child: Text(
                        //             "${notificationController.notificationCount}",
                        //             style: TextStyle(fontSize: 08, color: Colors.white, fontWeight: FontWeight.w600),
                        //           ),
                        //         );
                        //       }),
                        //       child: CircleAvatar(
                        //         radius: 21,
                        //         backgroundColor: theme.secondaryLightBlackColor,
                        //         child: Padding(
                        //           padding: const EdgeInsets.only(right: 0),
                        //           child: Center(
                        //             child: Image.asset(
                        //               "assets/images/notification-white.png",
                        //               height: 22,
                        //             ),
                        //           ),
                        //         ),
                        //       ),
                        //     ),
                        //   ),
                        // )

                        GestureDetector(
                          onTap: () {
                            filterSheetForMeet();
                          },
                          child: Stack(
                            alignment: Alignment.topRight,
                            children: [
                              CircleAvatar(
                                backgroundColor: const Color(0xFF242548),
                                // backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                radius: 22,
                                child: Center(
                                  child: Image.asset(
                                    "assets/images/sort.png",
                                    height: 24,
                                  ),
                                ),
                              ),
                              GetBuilder<MeetController>(builder: (c) {
                                return meetController.isFiltered!
                                    ? Container(
                                        height: 12,
                                        width: 12,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Theme.of(context).primaryColor,
                                        ),
                                      )
                                    : const SizedBox();
                              })
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 45, // Set a fixed height for the tab bar container
                    margin: EdgeInsets.only(top: 25, left: global.commonPadding, right: global.commonPadding),
                    decoration: BoxDecoration(
                      // Changed color to match the dark navy blue in the image
                      color: const Color(0xFF242548),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: TabBar(
                      onTap: (value) {
                        if (value == 1) {
                          meetController.switchToCardView();
                          meetController.currentCardStep = 0;
                          currentCardIndex = 0;
                          meetController.update();
                          setState(() {});
                        } else {
                          meetController.switchToGridView();
                          meetController.update();
                          setState(() {});
                        }
                      },
                      controller: tabController,
                      // The indicator is what colors the selected tab's background
                      indicator: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          color: Theme.of(context).primaryColor,
                          // Using gradient instead of solid color
                          gradient: global.getCommonGradient()),
                      dividerColor: Colors.transparent,
                      indicatorPadding: EdgeInsets.zero,
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.white, // Unselected label is plain white
                      labelStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      tabs: [
                        const Tab(text: "Grid View"),
                        // NEW: Added a Row to include the notification badge
                        const Tab(text: "Card View"),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            child: Column(
              children: [
                Expanded(
                  child: TabBarView(
                    physics: const NeverScrollableScrollPhysics(),
                    controller: tabController,
                    children: [
                      // First tab content
                      getGridViewWidget(),
                      // Second tab content
                      getCardViewWidget(),
                    ],
                  ),
                ),
              ],
            )),
        // bottomNavigationBar: BottomNavScreen(2),
      ),
    );
  }
}

class RPSCustomPainter extends CustomPainter {
  RPSCustomPainter({this.color});
  Color? color;
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint_fill_0 = Paint()
      ..color = color!
      ..style = PaintingStyle.fill
      ..strokeWidth = size.width * 0.01
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;

    Path path_0 = Path();
    path_0.moveTo(size.width * 0.0733333, 0);
    path_0.quadraticBezierTo(size.width * -0.0104667, size.height * 0.0068293, 0, size.height * 0.1024390);
    path_0.quadraticBezierTo(
        size.width * 0.0066667, size.height * 0.3036585, size.width * 0.0266667, size.height * 0.9073171);
    path_0.quadraticBezierTo(
        size.width * 0.0292000, size.height * 0.9650732, size.width * 0.1133333, size.height * 0.9756098);
    path_0.cubicTo(size.width * 0.3066667, size.height * 0.9756098, size.width * 0.6933333, size.height * 0.9756098,
        size.width * 0.8866667, size.height * 0.9756098);
    path_0.quadraticBezierTo(
        size.width * 0.9619333, size.height * 0.9650732, size.width * 0.9733333, size.height * 0.9073171);
    path_0.quadraticBezierTo(
        size.width * 1.0033333, size.height * 0.3036585, size.width * 1.0133333, size.height * 0.1024390);
    path_0.quadraticBezierTo(
        size.width * 1.0184667, size.height * 0.0167805, size.width * 0.9266667, size.height * -0.0048780);
    path_0.lineTo(size.width * 0.0733333, 0);
    path_0.close();

    canvas.drawPath(path_0, paint_fill_0);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
