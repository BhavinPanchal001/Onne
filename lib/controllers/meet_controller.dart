//flutter
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/models/data_model.dart';
import 'package:onneai_app/models/meet_filter_model.dart';
import 'package:onneai_app/models/other_user_model.dart';
import 'package:onneai_app/models/place_sugesssion_model.dart';
import 'package:onneai_app/screens/login_screen.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:syncfusion_flutter_sliders/sliders.dart';

class MeetController extends GetxController {
  @override
  void onInit() async {
    super.onInit();
  }

  bool isDataActuallyLoadingForFirstTime = false;
  Placemark? currentLocation;

  int pageNumber = 1;
  int gridViewPageNumber = 1;
  int cardViewPageNumber = 1;
  bool? isFavorite = false;
  int? selectedMinAge;
  int? selectedMaxAge;
  int currentCardStep = 0;
  int pageSize = 300;
  bool? isShowOnlineOnly = false;
  bool? isCurrentLocationEnabled = false;
  var fLocation = FocusNode();
  int currentTabIndex = 0;
  bool isGridView = true; // false = card view, true = grid view
  String? selectedLocationPlaceId;
  bool? isMeetinitcalled = false;

  bool? isFiltered = false;
  bool? isSorted = false;
  int currentSwipePageIndexForTodayOnne = 0;
  String? selectedCompatibilityPercentage;

  // Card View specific variables
  bool isMoreDataAvailableCardView = false;
  bool isDataActuallyLoadingForFirstTimeCardView = false;
  bool isAllDataLoadedCardView = false;

  // Grid View specific variables
  bool isMoreDataAvailableGridView = false;
  bool isDataActuallyLoadingForFirstTimeGridView = false;
  bool isAllDataLoadedGridView = false;
  List<String> percentageList = [
    "> 10%",
    "> 20%",
    "> 30%",
    "> 40%",
    "> 50%",
    "> 60%",
    "> 70%",
    "> 80%",
    "> 90%",
    "> 100%",
  ];

  bool isMoreDataAvailable = false;
  bool? isProfileWithPhoto = false;
  APIHelper apiHelper = APIHelper();

  DataModel? onneMeet = DataModel(userList: []);
  DataModel? gridViewData = DataModel(userList: []);
  DataModel? cardViewData = DataModel(userList: []);
  bool isAllDataLoaded = false;

  // Track liked and disliked profiles
  List<int> likedProfiles = [];
  List<int> dislikedProfiles = [];

  // Radius expansion state tracking
  bool showExpandSearchButton = false;
  bool isExpandingRadius = false;

  // Separate result count tracking for each view
  int currentRadiusResultCountCardView = 0;
  int currentRadiusResultCountGridView = 0;

  List<Map<String, dynamic>> genderList = [
    {"name": "Male", "isSelected": false},
    {"name": "Female", "isSelected": false},
    {"name": "Other", "isSelected": false}
  ];

  List<Map<String, dynamic>> lookingForList = [
    {"name": "Love", "isSelected": false},
    {"name": "Friends", "isSelected": false},
    {"name": "Networking", "isSelected": false},
    {"name": "Women", "isSelected": false},
    {"name": "Men", "isSelected": false},
    {"name": "Nature", "isSelected": false}
  ];
  bool isGridViewLoaded = false;
  bool isCardViewLoaded = false;
  bool isPreloadingInProgress = false;
  bool isBackgroundRefreshing = false; // Track background data refresh state
  MeetFilter meetFilter = MeetFilter();

  /// Merges new users with existing users, removing duplicates based on userFk
  /// Returns only the new users that are not already in the existing list
  List<OtherUser> _mergeUsersWithoutDuplicates(
      List<OtherUser> existingUsers, List<OtherUser> newUsers) {
    // Create a set of existing user IDs for fast lookup
    Set<int> existingUserIds =
        existingUsers.map((user) => user.userFk!).toSet();

    // Filter out users that already exist
    List<OtherUser> uniqueNewUsers = newUsers
        .where((user) =>
            user.userFk != null && !existingUserIds.contains(user.userFk!))
        .toList();

    print(
        "🔄 MERGE DEBUG - Existing users: ${existingUsers.length}, New users: ${newUsers.length}, Unique new users: ${uniqueNewUsers.length}");

    return uniqueNewUsers;
  }

  clearDataForLazyLoading() {
    // Reset general variables
    isAllDataLoaded = false;
    isDataActuallyLoadingForFirstTime = false;
    isMoreDataAvailable = false;

    // Reset card view specific variables
    isAllDataLoadedCardView = false;
    isDataActuallyLoadingForFirstTimeCardView = false;
    isMoreDataAvailableCardView = false;

    // Reset grid view specific variables
    isAllDataLoadedGridView = false;
    isDataActuallyLoadingForFirstTimeGridView = false;
    isMoreDataAvailableGridView = false;

    pageNumber = 1;
    gridViewPageNumber = 1;
    cardViewPageNumber = 1;
    onneMeet = DataModel(userList: []);
    gridViewData = DataModel(userList: []);
    cardViewData = DataModel(userList: []);
    // Clear tracked profiles
    likedProfiles.clear();
    dislikedProfiles.clear();

    // Reset radius expansion state
    showExpandSearchButton = false;
    isExpandingRadius = false;
    currentRadiusResultCountCardView = 0;
    currentRadiusResultCountGridView = 0;
  }

  SfRangeValues values = SfRangeValues(18, 88.0);
  double compatibilityValue = 0.0;
  init() async {
    try {
      Future.delayed(const Duration(seconds: 2), () async {
        Get.to(() => LoginScreen());
        // Get.toNamed("/login");
      });
    } catch (e) {
      print("Exception - splash_screen.dart - _init():$e");
    }
  }

  Future getCurrentLocation() async {
    LocationPermission permission;
    Position? position;
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      await Geolocator.requestPermission();
    }
    permission = await Geolocator.checkPermission();
    if (permission != LocationPermission.denied &&
        permission != LocationPermission.deniedForever) {
      try {
        // global.showOnlyLoaderDialog(Get.context);
        position = await Geolocator.getCurrentPosition();
        // global.hideLoader();
      } catch (e) {
        position = null;
        // global.hideLoader();
        // isLocationLoadingCompleted = true;
      }
    } else {
      global.showSnackBar(
          Text(
              "Location Permission is denied, please enable it first from the setting"),
          false);
    }
    if (position != null) {
      // Store location data but don't enable it by default
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      currentLocation = placemarks[0];
      List<Suggestion>? suggestions = await apiHelper.getPlaceSuggestions(
          currentLocation!.locality!, global.googleAPIKey);
      if (suggestions != null) {
        selectedLocationPlaceId = suggestions[0].placeId;
      }
      // Don't auto-enable - let user manually toggle the switch
      // isCurrentLocationEnabled remains false by default
      update();
      print("currentLocation " + currentLocation.toString());
    } else {
      isCurrentLocationEnabled = false;
      currentLocation = null;
      update();
    }
  }

  clearFilter() {
    selectedCompatibilityPercentage = null;
    // genderList.map(
    //   (e) {
    //     e['isSelected'] = false;
    //   },
    // ).toList();
    Get.find<SplashController>()
        .genderTypes
        .map((e) => e.isSelected = false)
        .toList();
    isFavorite = false;
    values = SfRangeValues(18, 88.0);
    isShowOnlineOnly = false;
    lookingForList.map(
      (e) {
        e['isSelected'] = false;
      },
    ).toList();
    isProfileWithPhoto = false;
    meetFilter = MeetFilter();
    isCurrentLocationEnabled = false; // Keep switch OFF by default

    // Reset radius expansion state
    showExpandSearchButton = false;
    isExpandingRadius = false;
    currentRadiusResultCountCardView = 0;
    currentRadiusResultCountGridView = 0;

    // Reset radius to default (null, which defaults to 50 miles)
    meetFilter.resetRadius();
  }

  clearSort() {
    meetFilter.sortColumn = null;
    meetFilter.sortOrder = null;
    update();
  }

  /// Determines if the expand search button should be shown
  /// Returns true when results are insufficient and radius can be expanded
  /// Handles boundary condition: returns false when maximum radius is reached
  bool shouldShowExpandButton() {
    // Don't show button if we're currently expanding
    if (isExpandingRadius) return false;

    // Don't show button if no location (placeId) filter is applied
    if (meetFilter.placeId == null || meetFilter.placeId!.isEmpty) return false;

    // Don't show button if we can't expand radius further (at maximum)
    if (!meetFilter.canExpandRadius()) return false;

    // Don't show button if we have sufficient results
    // Use the appropriate result count based on current view
    final currentResultCount = isGridView
        ? currentRadiusResultCountGridView
        : currentRadiusResultCountCardView;
    if (currentResultCount >= pageSize) return false;

    // Don't show button for free users who already have 12 records
    // Free users are limited to 12 records total
    if (global.user?.isPremiumUser != true) {
      final currentRecordCount = isGridView
          ? (gridViewData?.userList?.length ?? 0)
          : (onneMeet?.userList?.length ?? 0);
      if (currentRecordCount >= 12) return false;
    }

    return true;
  }

  /// Checks if the current radius is at the maximum value (500 miles)
  /// Returns true when radius is at or above the maximum limit
  bool isAtMaximumRadius() {
    return meetFilter.radius != null &&
        meetFilter.radius! >= MeetFilter.MAX_RADIUS;
  }

  /// Gets the message to display when maximum radius is reached
  /// Provides clear feedback to users about the search scope limit
  String getMaximumRadiusMessage() {
    return 'Search expanded to maximum radius (${MeetFilter.MAX_RADIUS.toInt()} miles)';
  }

  /// Checks if we should show maximum radius feedback to the user
  /// Returns true when at maximum radius and user should be informed
  bool shouldShowMaximumRadiusFeedback() {
    final currentResultCount = isGridView
        ? currentRadiusResultCountGridView
        : currentRadiusResultCountCardView;
    return isAtMaximumRadius() && currentResultCount < pageSize;
  }

  /// Expands the search radius and fetches new results
  /// Appends new results to existing ones without duplicates
  Future<void> expandSearchRadius() async {
    if (!meetFilter.canExpandRadius()) return;

    // Don't allow free users to expand if they already have 12 records
    if (global.user?.isPremiumUser != true) {
      final currentRecordCount = isGridView
          ? (gridViewData?.userList?.length ?? 0)
          : (onneMeet?.userList?.length ?? 0);
      if (currentRecordCount >= 12) return;
    }

    try {
      isExpandingRadius = true;
      // Keep showExpandSearchButton true so the button shows loading state
      update();

      // Expand the radius in the filter
      meetFilter.expandRadius();

      // Reset page numbers (start index) for new radius search
      pageNumber = 1;
      gridViewPageNumber = 1;
      cardViewPageNumber = 1;

      // Call API for both views to keep them in sync
      await Future.wait([
        getMeetUsersGridView(true), // true for appending results
        getMeetUsersCardView(true), // true for appending results
      ]);

      // Trim results to 12 for free users
      if (global.user?.isPremiumUser != true) {
        if (gridViewData?.userList != null &&
            gridViewData!.userList!.length > 12) {
          gridViewData!.userList = gridViewData!.userList!.sublist(0, 12);
        }
        if (onneMeet?.userList != null && onneMeet!.userList!.length > 12) {
          onneMeet!.userList = onneMeet!.userList!.sublist(0, 12);
        }
      }

      isExpandingRadius = false;

      // Check if we need to show expand button again
      showExpandSearchButton = shouldShowExpandButton();
      update();
    } catch (e) {
      print("Exception - meet_controller.dart - expandSearchRadius():$e");
      isExpandingRadius = false;
      showExpandSearchButton = shouldShowExpandButton();
      update();
    }
  }

  int _gridViewRequestId = 0;
  int _cardViewRequestId = 0;
  // New parallel loading method
  Future<void> getMeetUsersBothViews() async {
    try {
      isGridViewLoaded = false;
      isCardViewLoaded = false;
      update();

      await global.checkBody().then((result) async {
        if (result) {
          // Prepare filters for both views
          // MeetFilter gridFilter = MeetFilter.fromJson(meetFilter.toJson());
          // MeetFilter cardFilter = MeetFilter.fromJson(meetFilter.toJson());
          MeetFilter gridFilter = MeetFilter();
          MeetFilter cardFilter = MeetFilter();
          gridFilter.returnLikedProfiles = true;
          gridFilter.returnDislikedLikedProfiles = true;

          if (global.user!.isPremiumUser!) {
            cardFilter.returnLikedProfiles = false;
            cardFilter.returnDislikedLikedProfiles = false;
          } else {
            cardFilter.returnLikedProfiles = true;
            cardFilter.returnDislikedLikedProfiles = true;
          }

          // Make parallel API calls using isolates
          final results = await apiHelper.getMeetUsersParallel(
              gridFilter, cardFilter, pageSize, gridViewPageNumber);

          // Process grid view result
          if (results[0] != null) {
            List<OtherUser> users = results[0].userList;
            gridViewData!.userList!.addAll(users);
            gridViewData!.isLimitReached = results[0].isLimitReached;
            gridViewData!.userFk = results[0].userFk;
            gridViewData!.isPremiumAccount = results[0].isPremiumAccount;

            for (var i = 0; i < gridViewData!.userList!.length; i++) {
              if (gridViewData!.userList![i].latitude != null &&
                  gridViewData!.userList![i].longitude != null) {
                gridViewData!.userList![i].distanceInKm =
                    global.calculateDistance(
                  global.user!.placeOfBirthPlaceLatLng!["lat"],
                  global.user!.placeOfBirthPlaceLatLng!["lng"],
                  gridViewData!.userList![i].latitude!,
                  gridViewData!.userList![i].longitude!,
                );
              }
            }
            isGridViewLoaded = true;
          }

          // Process card view result
          if (results[1] != null) {
            List<OtherUser> users = results[1].userList;
            cardViewData!.userList!.addAll(users);
            cardViewData!.isLimitReached = results[1].isLimitReached;
            cardViewData!.userFk = results[1].userFk;
            cardViewData!.isPremiumAccount = results[1].isPremiumAccount;

            for (var i = 0; i < cardViewData!.userList!.length; i++) {
              if (cardViewData!.userList![i].latitude != null &&
                  cardViewData!.userList![i].longitude != null) {
                cardViewData!.userList![i].distanceInKm =
                    global.calculateDistance(
                  global.user!.placeOfBirthPlaceLatLng!["lat"],
                  global.user!.placeOfBirthPlaceLatLng!["lng"],
                  cardViewData!.userList![i].latitude!,
                  cardViewData!.userList![i].longitude!,
                );
              }
            }

            if (cardViewData!.userList!.length < pageSize) {
              cardViewData!.isCardRecordFinished = true;
            }
            isCardViewLoaded = true;
          }

          update();
        } else {
          // If body check fails, stop loading
          isGridViewLoaded = true;
          isCardViewLoaded = true;
          update();
        }
      });
    } catch (e) {
      print("Exception - meet_controller.dart - getMeetUsersBothViews():$e");
      isGridViewLoaded = true;
      isCardViewLoaded = true;
      update();
    }
  }

  Future<void> getMeetUsersGridView(bool isForLazyloading) async {
    try {
      final methodStartTime = DateTime.now();
      print("🟢 GRID VIEW METHOD STARTED at: $methodStartTime");

      if (isForLazyloading == false) {
        isGridViewLoaded = false;
        update();
      }
      await global.checkBody().then((result) async {
        if (result) {
          // For premium users: Show only new profiles (exclude liked/disliked)
          // For free users: Show only liked/disliked profiles
          // if (global.user!.isPremiumUser!) {
          //   meetFilter.returnLikedProfiles = false;
          //   meetFilter.returnDislikedLikedProfiles = false;
          // } else {
          //   meetFilter.returnLikedProfiles = true;
          //   meetFilter.returnDislikedLikedProfiles = true;
          // }
//           final gridFilter = meetFilter.copyWith(
//   returnLikedProfiles: true,
//   returnDislikedLikedProfiles: true,
// );
          final meetFilterGrid = MeetFilter.fromJson(meetFilter.toJson());
          meetFilterGrid.returnLikedProfiles = true;
          meetFilterGrid.returnDislikedLikedProfiles = true;

          // Debug logging to trace sort parameters
          print(
              "🔍 SORT DEBUG - Original meetFilter: sortColumn=${meetFilter.sortColumn}, sortOrder=${meetFilter.sortOrder}");
          print(
              "🔍 SORT DEBUG - Grid meetFilterGrid: sortColumn=${meetFilterGrid.sortColumn}, sortOrder=${meetFilterGrid.sortOrder}");

          final currentRequestId = ++_gridViewRequestId;
          await apiHelper
              .getMeetUsers(meetFilterGrid, pageSize, gridViewPageNumber)
              .then((result) async {
            if (_gridViewRequestId == currentRequestId) {
              if (result.errorId == 0) {
                if (result.data != null) {
                  List<OtherUser> users = result.data.userList;

                  // Merge results without duplicates when expanding radius
                  if (isForLazyloading && isExpandingRadius) {
                    users = _mergeUsersWithoutDuplicates(
                        gridViewData!.userList!, users);
                  }

                  gridViewData!.userList!.addAll(users);
                  gridViewData!.isLimitReached = result.data.isLimitReached;
                  gridViewData!.userFk = result.data.userFk;
                  gridViewData!.isPremiumAccount = result.data.isPremiumAccount;

                  // Track result count for radius expansion logic (Grid View) - Show total count of all loaded users
                  currentRadiusResultCountGridView =
                      gridViewData!.userList!.length;

                  for (var i = 0; i < gridViewData!.userList!.length; i++) {
                    if (gridViewData!.userList![i].latitude != null &&
                        gridViewData!.userList![i].longitude != null) {
                      gridViewData!.userList![i].distanceInKm =
                          global.calculateDistance(
                        global.user!.placeOfBirthPlaceLatLng!["lat"],
                        global.user!.placeOfBirthPlaceLatLng!["lng"],
                        gridViewData!.userList![i].latitude!,
                        gridViewData!.userList![i].longitude!,
                      );
                    }
                  }
                  if (users.isEmpty) {
                    isMoreDataAvailableGridView = false;
                    isAllDataLoadedGridView = true;
                  }

                  // Determine if expand button should be shown
                  showExpandSearchButton = shouldShowExpandButton();
                } else {
                  isMoreDataAvailableGridView = false;
                  isAllDataLoadedGridView = true;
                  currentRadiusResultCountGridView = 0;
                  showExpandSearchButton = shouldShowExpandButton();
                }
              } else {
                global.showSnackBar(Text("${result.errorMessage}"), false);
              }
              if (isForLazyloading == false) {
                isGridViewLoaded = true;
                update();
              }
              update();
            }
          });
        } else {
          if (isForLazyloading == false) {
            isGridViewLoaded = true;
            update();
          }
        }
      });

      final methodEndTime = DateTime.now();
      final methodDuration =
          methodEndTime.difference(methodStartTime).inMilliseconds;
      print(
          "🟢 GRID VIEW METHOD COMPLETED at: $methodEndTime (Duration: ${methodDuration}ms)");
    } catch (e) {
      print("Exception - meet_controller.dart - getMeetUsersGridView():$e");
      if (isForLazyloading == false) {
        isGridViewLoaded = true;
        update();
      }
    }
  }

  Future<void> getMeetUsersCardView(bool isForLazyloading) async {
    try {
      final methodStartTime = DateTime.now();
      print("🔵 CARD VIEW METHOD STARTED at: $methodStartTime");

      if (isForLazyloading == false) {
        isCardViewLoaded = false;
        update();
      }
      await global.checkBody().then((result) async {
        if (result) {
          // For premium users: Exclude liked/disliked profiles
          // For free users: Show only liked/disliked profiles
          if (global.user!.isPremiumUser!) {
            meetFilter.returnLikedProfiles = false;
            meetFilter.returnDislikedLikedProfiles = false;
          } else {
            meetFilter.returnLikedProfiles = true;
            meetFilter.returnDislikedLikedProfiles = true;
          }

          // Debug logging to trace sort parameters
          print(
              "🔍 SORT DEBUG - Card meetFilter: sortColumn=${meetFilter.sortColumn}, sortOrder=${meetFilter.sortOrder}");

          final currentRequestId = ++_cardViewRequestId;
          await apiHelper
              .getMeetUsers(meetFilter, pageSize, cardViewPageNumber)
              .then((result) async {
            if (_cardViewRequestId == currentRequestId) {
              if (result.errorId == 0) {
                if (result.data != null) {
                  List<OtherUser> users = result.data.userList;

                  // Merge results without duplicates when expanding radius
                  if (isForLazyloading && isExpandingRadius) {
                    users = _mergeUsersWithoutDuplicates(
                        cardViewData!.userList!, users);
                  }

                  cardViewData!.userList!.addAll(users);
                  cardViewData!.isLimitReached = result.data.isLimitReached;
                  cardViewData!.userFk = result.data.userFk;
                  cardViewData!.isPremiumAccount = result.data.isPremiumAccount;

                  // Track result count for radius expansion logic (Card View) - Show total count of all loaded users
                  currentRadiusResultCountCardView =
                      cardViewData!.userList!.length;

                  for (var i = 0; i < cardViewData!.userList!.length; i++) {
                    if (cardViewData!.userList![i].latitude != null &&
                        cardViewData!.userList![i].longitude != null) {
                      cardViewData!.userList![i].distanceInKm =
                          global.calculateDistance(
                        global.user!.placeOfBirthPlaceLatLng!["lat"],
                        global.user!.placeOfBirthPlaceLatLng!["lng"],
                        cardViewData!.userList![i].latitude!,
                        cardViewData!.userList![i].longitude!,
                      );
                    }
                  }
                  if (users.isEmpty) {
                    isMoreDataAvailableCardView = false;
                    isAllDataLoadedCardView = true;
                  }
                  if (cardViewData!.userList!.length < pageSize) {
                    cardViewData!.isCardRecordFinished = true;
                  }

                  // Determine if expand button should be shown
                  showExpandSearchButton = shouldShowExpandButton();
                } else {
                  isMoreDataAvailableCardView = false;
                  isAllDataLoadedCardView = true;
                  currentRadiusResultCountCardView = 0;
                  showExpandSearchButton = shouldShowExpandButton();
                }
              } else {
                global.showSnackBar(Text("${result.errorMessage}"), false);
              }
              if (isForLazyloading == false) {
                isCardViewLoaded = true;
              }
              update();
            }
          });
        } else {
          if (isForLazyloading == false) {
            isCardViewLoaded = true;
            update();
          }
        }
      });

      final methodEndTime = DateTime.now();
      final methodDuration =
          methodEndTime.difference(methodStartTime).inMilliseconds;
      print(
          "🔵 CARD VIEW METHOD COMPLETED at: $methodEndTime (Duration: ${methodDuration}ms)");
    } catch (e) {
      print("Exception - meet_controller.dart - getMeetUsersCardView():$e");
      if (isForLazyloading == false) {
        isCardViewLoaded = true;
        update();
      }
    }
  }

  Future<void> likeProfile(int userFk) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.likeProfile(userFk).then((result) {
            if (result.errorId == 0) {
              // Only track profiles for premium users
              if (global.user!.isPremiumUser!) {
                // Track the liked profile
                if (!likedProfiles.contains(userFk)) {
                  likedProfiles.add(userFk);
                }
                // Remove from disliked list if it was there
                dislikedProfiles.remove(userFk);
              }
              // global.showSnackBar(Text("Profile liked successfully"), true);
            } else {
              // global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - meet_controller.dart - likeProfile():$e");
    }
  }

  Future<void> dislikeProfile(int userFk) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.dislikeProfile(userFk).then((result) {
            if (result.errorId == 0) {
              // Only track profiles for premium users
              if (global.user!.isPremiumUser!) {
                // Track the disliked profile
                if (!dislikedProfiles.contains(userFk)) {
                  dislikedProfiles.add(userFk);
                }
                // Remove from liked list if it was there
                likedProfiles.remove(userFk);
              }
              // global.showSnackBar(Text("Profile disliked"), true);
            } else {
              // global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - meet_controller.dart - dislikeProfile():$e");
    }
  }

  void switchToGridView() {
    isGridView = true;
    removeLikedDislikedProfilesFromCurrentView();
    onneMeet = gridViewData;
    // Maintain radius expansion state when switching views
    showExpandSearchButton = shouldShowExpandButton();
    update();
  }

  void switchToCardView() {
    isGridView = false;
    removeLikedDislikedProfilesFromCurrentView();
    onneMeet = cardViewData;
    // Maintain radius expansion state when switching views
    showExpandSearchButton = shouldShowExpandButton();
    update();
  }

  void removeLikedDislikedProfilesFromCurrentView() {
    // For premium users: Remove liked and disliked profiles
    // For free users: Keep only liked and disliked profiles (opposite behavior)
    if (global.user!.isPremiumUser!) {
      // Premium users: Remove liked and disliked profiles
      for (int userFk in likedProfiles) {
        if (cardViewData?.userList != null) {
          cardViewData!.userList!
              .removeWhere((element) => element.userFk == userFk);
        }
      }

      for (int userFk in dislikedProfiles) {
        if (cardViewData?.userList != null) {
          cardViewData!.userList!
              .removeWhere((element) => element.userFk == userFk);
        }
      }
    } else {
      // Free users: Keep only liked and disliked profiles
      // if (onneMeet?.userList != null) {
      //   onneMeet!.userList!.removeWhere((element) =>
      //       !likedProfiles.contains(element.userFk) &&
      //       !dislikedProfiles.contains(element.userFk));
      // }
    }
  }

  void removeProfileFromLists(int userFk) {
    // Remove from main onneMeet list
    if (onneMeet?.userList != null) {
      onneMeet!.userList!.removeWhere((element) => element.userFk == userFk);
    }

    // // Remove from gridViewData list
    // if (gridViewData?.userList != null) {
    //   gridViewData!.userList!
    //       .removeWhere((element) => element.userFk == userFk);
    // }

    // Remove from cardViewData list
    if (cardViewData?.userList != null) {
      cardViewData!.userList!
          .removeWhere((element) => element.userFk == userFk);
    }

    update();
  }

  bool _isSameMeetUser(OtherUser user, int userFk) {
    return user.userFk == userFk ||
        user.numberId == userFk ||
        user.accountFk == userFk;
  }

  void removeUserFromLocalCaches(int userFk) {
    if (onneMeet?.userList != null) {
      onneMeet!.userList!
          .removeWhere((element) => _isSameMeetUser(element, userFk));
    }
    if (gridViewData?.userList != null) {
      gridViewData!.userList!
          .removeWhere((element) => _isSameMeetUser(element, userFk));
    }
    if (cardViewData?.userList != null) {
      cardViewData!.userList!
          .removeWhere((element) => _isSameMeetUser(element, userFk));
    }

    likedProfiles.remove(userFk);
    dislikedProfiles.remove(userFk);

    currentRadiusResultCountGridView = gridViewData?.userList?.length ?? 0;
    currentRadiusResultCountCardView = cardViewData?.userList?.length ?? 0;
    showExpandSearchButton = shouldShowExpandButton();

    update();
  }
}
