//flutter
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:async';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/account_info_controller.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/match_controller.dart';
import 'package:onneai_app/controllers/meet_controller.dart';
import 'package:onneai_app/models/date_time_model.dart';
import 'package:onneai_app/models/user_chat.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/controllers/login_controller.dart';
import 'package:onneai_app/models/current_user_model.dart';
import 'package:onneai_app/models/other_user_model.dart';
import 'package:onneai_app/models/photos_model.dart';
import 'package:onneai_app/screens/login_screen.dart';
import 'package:onneai_app/screens/main_bottom_screen.dart';
import 'package:onneai_app/screens/view_photo_screen.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/utils/global.dart';
import 'package:onneai_app/utils/secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ProfileController extends GetxController {
  APIHelper apiHelper = APIHelper();
  CurrentUser userProfileDetail = CurrentUser();
  CurrentUser myUserProfileDetail = CurrentUser();
  bool isFolloweesLoaded = false;
  bool isFavoritesLoaded = false;
  bool isFollowersLoaded = false;
  bool isBlockedUsersLoaded = false;
  List<OtherUser> followees = [];
  List<OtherUser> followers = [];
  List<OtherUser> blockedUsers = [];
  List<OtherUser> favorites = [];
  bool isBgServiceStarted = false;
  int pageNumberForFollowees = 1;
  int pageNumberForFavorites = 1;
  int pageNumberForFollowers = 1;
  int pageNumberForBlockedUsers = 1;
  int? currentProfileFk;
  var fFollowersSearch = FocusNode();
  bool? isProfileinitcalled = false;
  var fBlockedUser = FocusNode();
  bool? isPrivateAccount = false;
  bool? isDataActuallyLoadingForFirstTimeForBlockedUsers = false;
  int pageSize = 10;
  bool isMoreDataAvailableForFollowees = false;
  bool isMoreDataAvailableForFavorites = false;
  bool isMoreDataAvailableForFollowers = false;
  bool isMoreDataAvailablForBlockedUsers = false;
  bool isAllDataLoadedForFollowees = false;
  bool isAllDataLoadedForFavorites = false;
  bool isAllDataLoadedForFollowers = false;
  bool isAllDataLoadedForBlockedUsers = false;
  TextEditingController cFollowersSearch = TextEditingController();
  TextEditingController cFolloweesSearch = TextEditingController();
  TextEditingController cBlockedUserSearch = TextEditingController();
  // theme theme = Get.find<theme>();
  ColorController colorController = Get.find<ColorController>();
  bool isDataActuallyLoadingForFirstTimeForFollowees = false;
  bool isDataActuallyLoadingForFirstTimeForFollowers = false;
  int _followeesRequestId = 0;
  int _followersRequestId = 0;

  // ScrollController for photos list to auto-scroll to newly added photo
  ScrollController photosScrollController = ScrollController();

  // Flag to indicate if we should scroll to last photo after profile refresh
  bool shouldScrollToLastPhoto = false;

  @override
  void onInit() async {
    super.onInit();
  }

  @override
  void onClose() {
    photosScrollController.dispose();
    super.onClose();
  }

  // Method to scroll to the last photo in the list
  void scrollToLastPhoto() {
    try {
      if (photosScrollController.hasClients) {
        // Wait longer for the UI to fully update with the new photo
        // Use WidgetsBinding to ensure we scroll after the frame is built
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Future.delayed(Duration(milliseconds: 400), () {
            if (photosScrollController.hasClients) {
              print("📸 Scrolling to newly added photo...");
              print("Current max scroll extent: ${photosScrollController.position.maxScrollExtent}");

              // Get the number of photos for debugging
              int photoCount = myUserProfileDetail.photos?.photos?.length ?? 0;
              print("📸 Total photos in list: $photoCount");

              // First, jump to near the end to refresh the maxScrollExtent
              photosScrollController.jumpTo(photosScrollController.position.maxScrollExtent);

              // Then wait a bit and animate to the very end with extra offset
              Future.delayed(Duration(milliseconds: 100), () {
                if (photosScrollController.hasClients) {
                  double targetPosition = photosScrollController.position.maxScrollExtent + 50;

                  photosScrollController
                      .animateTo(
                    targetPosition,
                    duration: Duration(milliseconds: 600),
                    curve: Curves.easeInOut,
                  )
                      .then((_) {
                    print("✅ Successfully scrolled to the last photo");
                    print("Final scroll position: ${photosScrollController.position.pixels}");
                    print("Final max scroll extent: ${photosScrollController.position.maxScrollExtent}");
                  });
                }
              });
            }
          });
        });
      } else {
        print("⚠️ ScrollController not attached to any scroll view");
      }
    } catch (e) {
      print("Exception - scrollToLastPhoto(): $e");
    }
  }

  // Method to scroll to a specific photo by index (for future use)
  void scrollToPhotoIndex(int index) {
    try {
      if (photosScrollController.hasClients) {
        // Estimate the position based on item width (assuming ~90px per item)
        double itemWidth = 90.0;
        double targetPosition = index * itemWidth;

        Future.delayed(Duration(milliseconds: 100), () {
          if (photosScrollController.hasClients) {
            photosScrollController.animateTo(
              targetPosition,
              duration: Duration(milliseconds: 500),
              curve: Curves.easeInOut,
            );
          }
        });
      }
    } catch (e) {
      print("Exception - scrollToPhotoIndex(): $e");
    }
  }

  TextEditingController cAboutMe = TextEditingController();

  List<Map<String, dynamic>> lookingForList = [
    {"name": "Love", "isSelected": false},
    {"name": "Friends", "isSelected": false},
    {"name": "Networking", "isSelected": false},
    {"name": "Women", "isSelected": false},
    {"name": "Men", "isSelected": false},
    // {"name": "Nature", "isSelected": false}
  ];
  bool isProfileLoaded = false;
  int currentTabIndex = 0;

  dialogToOpenImage(context, int index, Photos photos, {bool showDeleteOption = false}) {
    try {
      showDialog(
          context: context,
          builder: (BuildContext context) {
            return ViewPhoto(
              photos: photos,
              indexx: index,
              showDeleteOption: showDeleteOption,
            );
          }).then((val) {});
    } catch (e) {
      print("Exception - base.dart - dialogToOpenImage() " + e.toString());
    }
  }

  Future imagePickerForAddPhotos(context) async {
    return Get.bottomSheet(
        Container(
            decoration: BoxDecoration(
                // color: Theme.of(context).primaryColor,
                color: colorController.isDarkMode! ? theme.secondaryBlueColor : Colors.white,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(70), topRight: Radius.circular(70))),
            height: 250,
            width: Get.width,
            child: Column(
              children: [
                Center(
                  child: Container(
                    margin: EdgeInsets.only(bottom: 20, top: 20),
                    width: 70,
                    height: 05,
                    color: theme.getCommonGreyBGColor(),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    "Select Image", //"Select Image",
                    // style: Theme.of(context)
                    //     .textTheme
                    //     .bodyMedium!
                    //     .copyWith(fontSize: 20, color: Colors.white),
                    style: Theme.of(context).primaryTextTheme.titleMedium!.copyWith(fontSize: 20),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10, left: 15, right: 15),
                  child: Card(
                    color: theme.getCommonGreyBGColor(),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                    child: ListTile(
                      leading: Icon(
                        Icons.image,
                        size: 25,
                        color: Get.find<ColorController>().isDarkMode! ? Colors.white : theme.secondaryBlueColor,
                      ),
                      title: Text(
                        "Gallery",
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Get.find<ColorController>().isDarkMode! ? Colors.white : theme.secondaryBlueColor),
                      ),
                      onTap: () async {
                        Uint8List? image = await prepareImage(1);
                        if (image != null) {
                          global.showOnlyLoaderDialog(context);
                          String imageBase64 = base64.encode(image);
                          await updateProfilePic(imageBase64, false, false);
                          await getGeneralProfileDetail(global.user!.userId!);
                          // Scroll to the newly added photo
                          scrollToLastPhoto();
                          global.hideLoader();
                        }
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
                  child: Card(
                    color: theme.getCommonGreyBGColor(),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                    child: ListTile(
                      leading: Icon(Icons.camera,
                          size: 25,
                          color: Get.find<ColorController>().isDarkMode! ? Colors.white : theme.secondaryBlueColor),
                      title: Text(
                        "Camera",
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Get.find<ColorController>().isDarkMode! ? Colors.white : theme.secondaryBlueColor),
                      ),
                      onTap: () async {
                        Uint8List? image = await prepareImage(2);
                        if (image != null) {
                          global.showOnlyLoaderDialog(context);
                          String imageBase64 = base64.encode(image);
                          await updateProfilePic(imageBase64, false, false);
                          await getGeneralProfileDetail(global.user!.userId!);
                          // Scroll to the newly added photo
                          scrollToLastPhoto();
                          global.hideLoader();
                        }
                      },
                    ),
                  ),
                ),
              ],
            )),
        backgroundColor: Colors.transparent);
  }

  Future imagePickerForAddProfilePhoto(context) async {
    return Get.bottomSheet(
        Container(
            decoration: BoxDecoration(
                color: colorController.isDarkMode! ? theme.secondaryBlueColor : Colors.white,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(70), topRight: Radius.circular(70))),
            height: 350,
            width: Get.width,
            child: Column(
              children: [
                Center(
                  child: Container(
                    margin: EdgeInsets.only(bottom: 20, top: 20),
                    width: 70,
                    height: 05,
                    color: theme.getCommonGreyBGColor(),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    "Select Image", //"Select Image",
                    // style: Theme.of(context)
                    //     .textTheme
                    //     .bodyMedium!
                    //     .copyWith(fontSize: 20, color: Colors.white),
                    style: Theme.of(context).primaryTextTheme.titleMedium!.copyWith(fontSize: 20),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10, left: 15, right: 15),
                  child: Card(
                    color: theme.getCommonGreyBGColor(),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                    child: ListTile(
                      leading: Icon(
                        Icons.image,
                        size: 25,
                        color: Get.find<ColorController>().isDarkMode! ? Colors.white : theme.secondaryBlueColor,
                      ),
                      title: Text(
                        "Gallery",
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Get.find<ColorController>().isDarkMode! ? Colors.white : theme.secondaryBlueColor),
                      ),
                      onTap: () async {
                        Uint8List? image = await prepareImage(1);
                        if (image != null) {
                          global.showOnlyLoaderDialog(context);
                          String imageBase64 = base64.encode(image);
                          await updateProfilePic(imageBase64, false, true);
                          await getGeneralProfileDetail(global.user!.userId!);
                          // Scroll to the newly added photo
                          scrollToLastPhoto();
                          global.hideLoader();
                        }
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
                  child: Card(
                    color: theme.getCommonGreyBGColor(),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                    child: ListTile(
                      leading: Icon(Icons.camera,
                          size: 25,
                          color: Get.find<ColorController>().isDarkMode! ? Colors.white : theme.secondaryBlueColor),
                      title: Text(
                        "Camera",
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Get.find<ColorController>().isDarkMode! ? Colors.white : theme.secondaryBlueColor),
                      ),
                      onTap: () async {
                        Uint8List? image = await prepareImage(2);
                        if (image != null) {
                          global.showOnlyLoaderDialog(context);
                          String imageBase64 = base64.encode(image);
                          await updateProfilePic(imageBase64, false, true);
                          await getGeneralProfileDetail(global.user!.userId!);
                          // Scroll to the newly added photo
                          scrollToLastPhoto();
                          global.hideLoader();
                        }
                      },
                    ),
                  ),
                ),
                if (myUserProfileDetail.profilePictureUrl != null && myUserProfileDetail.profilePictureUrl != "")
                  Padding(
                    padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
                    child: Card(
                      color: theme.getCommonGreyBGColor(),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      child: ListTile(
                        leading: Icon(Icons.delete,
                            size: 25,
                            color: Get.find<ColorController>().isDarkMode! ? Colors.white : theme.secondaryBlueColor),
                        title: Text(
                          "Delete profile photo",
                          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                              color: Get.find<ColorController>().isDarkMode! ? Colors.white : theme.secondaryBlueColor),
                        ),
                        onTap: () async {
                          Get.back();
                          await deleteProfilePhoto();
                        },
                      ),
                    ),
                  ),
              ],
            )),
        backgroundColor: Colors.transparent);
  }

  // _showModelBottomSheet(context, bool isBackgroundPhoto, bool isUserProfile) {
  //   try {
  //     return showCupertinoModalPopup(
  //       context: context,
  //       builder: (BuildContext context) => CupertinoActionSheet(
  //         title: const Text('Upload a new Picture from'),
  //         actions: [
  //           CupertinoActionSheetAction(
  //             child: Text(
  //               "Camera",
  //             ),
  //             onPressed: () async {
  //               Navigator.of(context).pop();
  //               global.showOnlyLoaderDialog(context);
  //               String _image = await br.openCamera(isUserProfile);
  //               if (_image != null) {
  //                 await _addPhoto(_image, isBackgroundPhoto, isUserProfile);
  //               }
  //               global.hideLoader();
  //             },
  //           ),
  //           CupertinoActionSheetAction(
  //             child: const Text('Gallery'),
  //             onPressed: () async {
  //               Navigator.of(context).pop();
  //               global.showOnlyLoaderDialog(context);
  //               String _image = await br.openGallery(isUserProfile);
  //               if (_image != null) {
  //                 await _addPhoto(_image, isBackgroundPhoto, isUserProfile);
  //               }
  //               global.hideLoader();
  //             },
  //           )
  //         ],
  //         cancelButton: CupertinoActionSheetAction(
  //           child: const Text('Cancel'),
  //           onPressed: () {
  //             Navigator.pop(context);
  //           },
  //         ),
  //       ),
  //     );
  //   } catch (e) {
  //     print("Exception - profile_controller.dart - _showModelBottomSheet():" + e.toString());
  //   }
  // }
  Future<void> updateProfilePic(String image, bool isBackgroundPhoto, bool isProfilePhoto) async {
    try {
      isProfileLoaded = false;
      update();

      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.addPhoto(image, 'jpeg', isBackgroundPhoto, isProfilePhoto).then((result) async {
            if (result.errorId == 0) {
              global.showSnackBar(Text("Photo added successfully!"), true);
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
            isProfileLoaded = true;

            update();
          });
        }
      });
    } catch (e) {
      print("Exception - profile_controller.dart - updateProfilePic():$e");
    }
  }

  Future<void> deleteProfilePhoto() async {
    try {
      global.showOnlyLoaderDialog(Get.context);
      var result = await apiHelper.deleteProfilePhotoAsync();
      global.hideLoader();

      if (result != null && result.errorId == 0) {
        global.showSnackBar(const Text("Profile photo deleted successfully!"), true);
        myUserProfileDetail.profilePictureUrl = "";
        update();
      } else {
        global.showSnackBar(Text(result?.errorMessage ?? "Failed to delete profile photo"), false);
      }
    } catch (e) {
      global.hideLoader();
      print("Exception - profile_controller.dart - deleteProfilePhoto():$e");
      global.showSnackBar(const Text("An error occurred while deleting profile photo"), false);
    }
  }

  /// Converts latitude and longitude into a human-readable address,
  /// intelligently handling missing address components.
  ///
  /// This method avoids extra commas and spaces if parts of the address
  /// (like subLocality or postalCode) are empty.
  ///
  /// @param lat The latitude coordinate.
  /// @param lng The longitude coordinate.
  /// @return A Future that resolves to a cleanly formatted address string.

  /// Converts latitude and longitude into a human-readable address,
  /// including the state, and intelligently handles missing components.
  ///
  /// @param lat The latitude coordinate.
  /// @param lng The longitude coordinate.
  /// @return A Future that resolves to a cleanly formatted address string.
  Future<String> getAddressFromLatLng(double lat, double lng) async {
    try {
      print("Getting address for coordinates: ($lat, $lng)");
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);

      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks[0];
        final List<String> addressParts = [];

        // Add components to the list only if they are not null or empty.
        if (place.street != null && place.street!.isNotEmpty) {
          addressParts.add(place.street!);
        }
        if (place.subLocality != null && place.subLocality!.isNotEmpty) {
          addressParts.add(place.subLocality!);
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          addressParts.add(place.locality!);
        }
        // --- NEW: ADD THE STATE (administrativeArea) ---
        if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
          addressParts.add(place.administrativeArea!);
        }
        // ---------------------------------------------
        if (place.postalCode != null && place.postalCode!.isNotEmpty) {
          addressParts.add(place.postalCode!);
        }
        if (place.country != null && place.country!.isNotEmpty) {
          addressParts.add(place.country!);
        }

        // Join the valid components with a comma and space.
        return addressParts.join(', ');
      } else {
        return "No address found for the given coordinates.";
      }
    } catch (e) {
      print(e);
      return "Error getting address: ${e.toString()}";
    }
  }

  Future<void> getGeneralProfileDetail(int userFK) async {
    try {
      isProfileLoaded = false;
      update();

      // await global.checkBody().then((result) async {
      //   if (result) {
      await apiHelper.getUserProfile(userFK).then((result) async {
        if (result.errorId == 0) {
          if (global.user!.userId != userFK) {
            userProfileDetail = result.data;
            // Use API-returned place name if available, otherwise reverse-geocode
            // (but skip reverse-geocoding for default placeholder coordinates)
            if (userProfileDetail.placeOfBirthPlaceName == null || userProfileDetail.placeOfBirthPlaceName!.isEmpty) {
              if (userProfileDetail.latitude != null &&
                  userProfileDetail.longitude != null &&
                  !(userProfileDetail.latitude == 32.2431872 && userProfileDetail.longitude == 77.1891761)) {
                getAddressFromLatLng(userProfileDetail.latitude!, userProfileDetail.longitude!).then((address) {
                  userProfileDetail.placeOfBirthPlaceName = address;
                  update();
                });
              }
            }
            userProfileDetail.placeOfBirthPlaceLatLng = {
              "lat": userProfileDetail.latitude,
              "lng": userProfileDetail.longitude,
            };
          } else {
            myUserProfileDetail = result.data;
            if (Get.find<AccountInfoController>().cTypeAhead.text != "") {
              // User has actively set location in Account Info screen
              global.user!.placeOfBirthPlaceName = Get.find<AccountInfoController>().cTypeAhead.text;
            } else if (myUserProfileDetail.placeOfBirthPlaceName != null &&
                myUserProfileDetail.placeOfBirthPlaceName!.isNotEmpty) {
              // Use the place name returned from the API
              global.user!.placeOfBirthPlaceName = myUserProfileDetail.placeOfBirthPlaceName;
            } else if (myUserProfileDetail.latitude != null &&
                myUserProfileDetail.longitude != null &&
                !(myUserProfileDetail.latitude == 32.2431872 && myUserProfileDetail.longitude == 77.1891761)) {
              // Only reverse-geocode if coords are NOT the default placeholder
              getAddressFromLatLng(myUserProfileDetail.latitude!, myUserProfileDetail.longitude!).then((address) {
                global.user!.placeOfBirthPlaceName = address;
              });
            }
            // Always store coordinates from the API
            if (myUserProfileDetail.latitude != null && myUserProfileDetail.longitude != null) {
              global.user!.placeOfBirthPlaceLatLng = {
                "lat": myUserProfileDetail.latitude,
                "lng": myUserProfileDetail.longitude,
              };
            }
          }
          // clearDataForLazyLoadingForFollwees();
          // clearDataForLazyLoadingForFollowers();
          // clearDataForLazyLoadingForFavorites();
          // await getFollowees(false, userFK, isRequiredAllData: true);
          // await getFollowers(false, userFK, isRequiredAllData: true);
          // await getFavorites(false, userFK, isRequiredAllData: true);
        } else {
          global.showSnackBar(Text("${result.errorMessage}"), false);
        }

        isProfileLoaded = true;
        update();
      });
      //   }
      // });
    } catch (e) {
      print("Exception - profile_controller.dart - getGeneralProfileDetail():$e");
    }
  }

  Future<void> updateAccountPrivacy(String privacyName) async {
    try {
      global.showOnlyLoaderDialog(Get.context);
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.updateAccountPrivacy(privacyName).then((result) async {
            global.hideLoader();
            if (result.errorId == 0) {
              // getGeneralProfileDetail(global.user!.userId!);
              myUserProfileDetail.isPrivate = privacyName == "Private" ? true : false;
              // if (global.user!.userId != userFK) {
              //   userProfileDetail = result.data;
              // } else {
              //   myUserProfileDetail = result.data;
              // }
              global.showSnackBar(Text("Success! Your account is now $privacyName"), true);
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
            isProfileLoaded = true;
            update();
          });
        }
      });
    } catch (e) {
      print("Exception - profile_controller.dart - updateAccountPrivacy():$e");
    }
  }

  Future<void> deleteAccount() async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          global.showOnlyLoaderDialog(Get.context);
          await apiHelper.deleteAccount().then((result) async {
            global.hideLoader();
            if (result.errorId == 0) {
              global.showSnackBar(const Text("Success! Your account is deleted."), true);
              Get.find<LoginController>().cPassword.text = "";
              Get.find<LoginController>().update();
              global.sp!.remove("currentUser");
              await SecureTokenStorage.clear();
              Get.to(() => const LoginScreen());
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - profile_controller.dart - deleteAccount():$e");
    }
  }

  Future<void> maskAsFavorite(int favoriteFK, String userName) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          global.showOnlyLoaderDialog(Get.context);
          await apiHelper.markAsFavourite(favoriteFK).then((result) async {
            global.hideLoader();
            if (result.errorId == 0) {
              global.showSnackBar(Text("Success! $userName is added as favorite."), true);
              if (Get.find<ProfileController>().userProfileDetail.compatibilityPercentage != 0) {
                Get.find<ProfileController>().userProfileDetail.isFavourite = true;
                Get.find<ProfileController>().update();
              }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - profile_controller.dart - maskAsFavorite():$e");
    }
  }

  Future<void> blockUser(int blockedContactFk, String userName) async {
    try {
      global.showOnlyLoaderDialog(Get.context);
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.blockUser(blockedContactFk).then((result) async {
            global.hideLoader();
            if (result.errorId == 0) {
              if (Get.isRegistered<MeetController>()) {
                Get.find<MeetController>().removeUserFromLocalCaches(blockedContactFk);
              }
              if (Get.isRegistered<MatchController>()) {
                Get.find<MatchController>().removeUserFromLocalCaches(blockedContactFk);
              }
              if (Get.isRegistered<ChatController>()) {
                Get.find<ChatController>().removeChatIfUserBlocked(blockedContactFk);
              }

              // Always navigate to main screen after blocking to avoid going back to chat
              Get.offAll(() => const MainBottomScreen());

              global.showSnackBar(Text("Success! $userName has been blocked."), true);
              // if (Get.find<ProfileController>().userProfileDetail.compatibilityPercentage != 0) {
              //   Get.find<ProfileController>().userProfileDetail.isFavourite = true;
              //   Get.find<ProfileController>().update();
              // }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        } else {
          global.hideLoader();
        }
      });
    } catch (e) {
      print("Exception - profile_controller.dart - blockUser():$e");
    }
  }

  // Optimistic UI update - remove user from blocked list immediately
  void removeUserFromBlockedList(int blockedContactFk) {
    try {
      blockedUsers.removeWhere((e) => e.blockedContactFk == blockedContactFk);
      update();
      print("Optimistic: Removed user $blockedContactFk from blocked list");
    } catch (e) {
      print("Exception - profile_controller.dart - removeUserFromBlockedList(): $e");
    }
  }

  // Optimistic UI update - remove user from followees list immediately
  void removeUserFromFolloweesList(int followeesId) {
    try {
      followees.removeWhere((e) => e.followeeFk == followeesId);
      update();
      print("Optimistic: Removed user $followeesId from followees list");
    } catch (e) {
      print("Exception - profile_controller.dart - removeUserFromFolloweesList(): $e");
    }
  }

  Future<void> unBlockUser(int blockedContactFk, String userName) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.unBlockUser(blockedContactFk).then((result) async {
            if (result.errorId == 0) {
              global.showSnackBar(Text("Success! $userName has been unblocked."), true);
              // User already removed from blocked list via optimistic update
              // Background data refresh can happen later when user navigates to those screens
              update();
            } else {
              // API failed - add user back to blocked list and show error
              global.showSnackBar(Text("Failed to unblock: ${result.errorMessage}"), false);
              // Refresh blocked users list to restore correct state
              await getBlockedUsers(false, global.user!.userId!, isRequiredAllData: true);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - profile_controller.dart - unBlockUser():$e");
    }
  }

  Future<void> markAsUnfavotite(int favoriteFK, String userName) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          global.showOnlyLoaderDialog(Get.context);
          await apiHelper.removeAsFavourite(favoriteFK).then((result) async {
            global.hideLoader();
            if (result.errorId == 0) {
              global.showSnackBar(Text("Success! $userName is removed from favorite."), true);
              if (Get.find<ProfileController>().userProfileDetail.compatibilityPercentage != 0) {
                Get.find<ProfileController>().userProfileDetail.isFavourite = false;
                Get.find<ProfileController>().update();
              }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - profile_controller.dart - markAsUnfavotite():$e");
    }
  }

  Future<void> getFollowees(bool isForLazyloading, int userFK,
      {bool? isRequiredAllData, String? searchText, bool hideLoader = false}) async {
    try {
      if (isForLazyloading == false) {
        isFolloweesLoaded = false;
        update();
      }

      // Use data from profile API instead of separate API call
      CurrentUser profileData = (userFK == global.user!.userId) ? myUserProfileDetail : userProfileDetail;

      if (profileData.followees != null) {
        followees.clear();
        followees.addAll(profileData.followees!);
      }

      isFolloweesLoaded = true;
      isMoreDataAvailableForFollowees = false;
      isAllDataLoadedForFollowees = true;
      update();
    } catch (e) {
      print("Exception - profile_controller.dart - getFollowees():$e");
    }
  }

  Future<void> getFavorites(bool isForLazyloading, int userFK,
      {bool? isRequiredAllData, String? searchText, bool hideLoader = false}) async {
    try {
      if (isForLazyloading == false) {
        isFavoritesLoaded = false;
        update();
      }

      // Use data from profile API instead of separate API call
      CurrentUser profileData = (userFK == global.user!.userId) ? myUserProfileDetail : userProfileDetail;

      if (profileData.favorites != null) {
        favorites.clear();
        favorites.addAll(profileData.favorites!);
      }

      isFavoritesLoaded = true;
      isMoreDataAvailableForFavorites = false;
      isAllDataLoadedForFavorites = true;
      update();
    } catch (e) {
      print("Exception - profile_controller.dart - getFavorites():$e");
    }
  }

  Future<void> getBlockedUsers(bool isForLazyloading, int userFK,
      {bool? isRequiredAllData, String? searchText, bool hideLoader = false}) async {
    try {
      if (isForLazyloading == false) {
        isBlockedUsersLoaded = false;
        update();
      }
      await global.checkBody().then((result) async {
        if (result) {
          // pageNumberForFollowees = 1;
          // if (followees.isNotEmpty) {
          //   pageNumberForFollowees = followees.length + 1;
          // }
          await apiHelper
              .getBlockedUsers(userFK, pageNumberForBlockedUsers, isRequiredAllData != null ? 500 : pageSize,
                  searchText: searchText)
              .then((result) async {
            if (result.errorId == 0) {
              if (result.data != null) {
                // OnneMeet = result.data;
                blockedUsers.addAll(result.data);
              } else {
                blockedUsers.addAll([]);
                isMoreDataAvailablForBlockedUsers = false;
                isAllDataLoadedForBlockedUsers = true;
                update();
              }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
            if (isForLazyloading == false) {
              isBlockedUsersLoaded = true;
              update();
            }
          });
        }
      });
    } catch (e) {
      print("Exception - profile_controller.dart - getBlockedUsers():$e");
    }
  }

  clearDataForLazyLoadingForFollwees() {
    isAllDataLoadedForFollowees = false;
    isDataActuallyLoadingForFirstTimeForFollowees = false;
    isMoreDataAvailableForFollowees = false;
    pageNumberForFollowees = 1;
    followees.clear();
    update();
    // cSearch.text = "";
    // update();
  }

  clearDataForLazyLoadingForBlockedUsers() {
    isAllDataLoadedForBlockedUsers = false;
    isDataActuallyLoadingForFirstTimeForBlockedUsers = false;
    isMoreDataAvailablForBlockedUsers = false;
    pageNumberForBlockedUsers = 1;
    blockedUsers.clear();
    update();
  }

  clearDataForLazyLoadingForFavorites() {
    isAllDataLoadedForFavorites = false;
    isMoreDataAvailableForFavorites = false;
    pageNumberForFavorites = 1;
    favorites.clear();
    update();
  }

  clearDataForLazyLoadingForFollowers() {
    isAllDataLoadedForFollowers = false;
    isDataActuallyLoadingForFirstTimeForFollowers = false;
    isMoreDataAvailableForFollowers = false;
    pageNumberForFollowers = 1;
    followers.clear();
    update();
  }

  Future<void> getFollowers(bool isForLazyloading, int userFK,
      {bool? isRequiredAllData, String? searchText, bool hideLoader = false}) async {
    try {
      if (isForLazyloading == false) {
        isFollowersLoaded = false;
        update();
      }

      // Use data from profile API instead of separate API call
      CurrentUser profileData = (userFK == global.user!.userId) ? myUserProfileDetail : userProfileDetail;

      if (profileData.followers != null) {
        followers.clear();
        followers.addAll(profileData.followers!);
      }

      isFollowersLoaded = true;
      isMoreDataAvailableForFollowers = false;
      isAllDataLoadedForFollowers = true;
      update();
    } catch (e) {
      print("Exception - profile_controller.dart - getFollowers():$e");
    }
  }

  Future<void> getFollowersFromAPI(bool isForLazyloading, int userFK,
      {bool? isRequiredAllData, String? searchText}) async {
    try {
      if (isForLazyloading == false) {
        isFollowersLoaded = false;
        update();
      }
      currentProfileFk = userFK;
      final currentRequestId = ++_followersRequestId;
      await global.checkBody().then((result) async {
        if (result) {
          // pageNumberForFollowees = 1;
          // if (followees.isNotEmpty) {
          //   pageNumberForFollowees = followees.length + 1;
          // }
          await apiHelper
              .getFollowers(userFK, pageNumberForFollowers, isRequiredAllData != null ? 500 : pageSize,
                  searchText: searchText)
              .then((result) async {
            if (currentRequestId != _followersRequestId) {
              return;
            }
            if (result.errorId == 0) {
              if (result.data != null && result.data.isNotEmpty) {
                // OnneMeet = result.data;
                if (currentProfileFk == null || currentProfileFk == userFK) {
                  followers = _mergeUniqueUsers(
                    followers,
                    result.data,
                    idSelector: (user) => user.followerFk ?? user.userFk ?? user.accountFk ?? user.numberId,
                  );
                }
              } else {
                isMoreDataAvailableForFollowers = false;
                isAllDataLoadedForFollowers = true;
                update();
              }
            } else {
              if (result.errorMessage != null) {
                global.showSnackBar(Text("${result.errorMessage}"), false);
              }
            }
            if (isForLazyloading == false) {
              isFollowersLoaded = true;
              update();
            }
          });
        }
      });
    } catch (e) {
      print("Exception - profile_controller.dart - getFollowers():$e");
    }
  }

  Future<void> getFolloweesFromAPI(bool isForLazyloading, int userFK,
      {bool? isRequiredAllData, String? searchText}) async {
    try {
      if (isForLazyloading == false) {
        isFolloweesLoaded = false;
        update();
      }
      currentProfileFk = userFK;
      final currentRequestId = ++_followeesRequestId;
      await global.checkBody().then((result) async {
        if (result) {
          // pageNumberForFollowees = 1;
          // if (followees.isNotEmpty) {
          //   pageNumberForFollowees = followees.length + 1;
          // }
          await apiHelper
              .getFollowees(userFK, pageNumberForFollowees, isRequiredAllData != null ? 500 : pageSize,
                  searchText: searchText)
              .then((result) async {
            if (currentRequestId != _followeesRequestId) {
              return;
            }
            if (result.errorId == 0) {
              if (result.data != null && result.data.isNotEmpty) {
                // OnneMeet = result.data;
                if (currentProfileFk == null || currentProfileFk == userFK) {
                  followees = _mergeUniqueUsers(
                    followees,
                    result.data,
                    idSelector: (user) => user.followeeFk ?? user.userFk ?? user.accountFk ?? user.numberId,
                  );
                }
              } else {
                isMoreDataAvailableForFollowees = false;
                isAllDataLoadedForFollowees = true;
                update();
              }
            } else {
              if (result.errorMessage != null) {
                global.showSnackBar(Text("${result.errorMessage}"), false);
              }
            }
            if (isForLazyloading == false) {
              isFolloweesLoaded = true;
              update();
            }
          });
        }
      });
    } catch (e) {
      print("Exception - profile_controller.dart - getFollowers():$e");
    }
  }

  List<OtherUser> _mergeUniqueUsers(
    List<OtherUser> existingUsers,
    List<OtherUser> newUsers, {
    required int? Function(OtherUser user) idSelector,
  }) {
    final mergedUsers = List<OtherUser>.from(existingUsers);
    final seenIds = <int>{};

    for (final user in mergedUsers) {
      final id = idSelector(user);
      if (id != null) {
        seenIds.add(id);
      }
    }

    for (final user in newUsers) {
      final id = idSelector(user);
      if (id == null || !seenIds.contains(id)) {
        mergedUsers.add(user);
        if (id != null) {
          seenIds.add(id);
        }
      }
    }

    return mergedUsers;
  }

  Future<void> getFavoritesFromAPI(bool isForLazyloading, int userFK,
      {bool? isRequiredAllData, String? searchText}) async {
    try {
      if (isForLazyloading == false) {
        isFavoritesLoaded = false;
        update();
      }
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper
              .getFavorites(userFK, pageNumberForFavorites, isRequiredAllData != null ? 500 : pageSize,
                  searchText: searchText)
              .then((result) async {
            if (result.errorId == 0) {
              if (result.data != null) {
                if (currentProfileFk == null || currentProfileFk == userFK) {
                  favorites.addAll(result.data);
                }
              } else {
                favorites.addAll([]);
                isMoreDataAvailableForFavorites = false;
                isAllDataLoadedForFavorites = true;
                update();
              }
            } else {
              if (result.errorMessage != null) {
                global.showSnackBar(Text("${result.errorMessage}"), false);
              }
            }
            if (isForLazyloading == false) {
              isFavoritesLoaded = true;
              update();
            }
          });
        }
      });
    } catch (e) {
      print("Exception - profile_controller.dart - getFavoritesFromAPI():$e");
    }
  }

  Future<void> addInterest(String interest) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.addInterest(interest).then((result) async {
            if (result.errorId == 0) {
              global.showSnackBar(const Text("Sucess! Interest added successfully."), true);
              global.user!.interests!.add(interest);
              global.saveUser(global.user!);
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - profile_controller.dart - addInterest():$e");
    }
  }

  String getAgeString(DateTimeModel birthDate) {
    final currentDate = DateTime.now();

    int age = currentDate.year - birthDate.year!;

    // If the birth date hasn't occurred yet this year, subtract 1 from the age
    if (currentDate.month < birthDate.month! ||
        (currentDate.month == birthDate.month && currentDate.day < birthDate.day!)) {
      age--;
    }

    return '$age years old';
  }

  Future<void> addFollower(int followeeFk, String followeesName, {bool? isFreshOne}) async {
    try {
      if (isFreshOne != null) {
        global.showOnlyLoaderDialog(Get.context);
      }
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.addFollower(followeeFk).then((result) async {
            if (isFreshOne != null) {
              global.hideLoader();
            }
            if (result.errorId == 0) {
              // Get.find<MatchController>().addMatch(followeeFk, followeesName);
              Get.find<ProfileController>().userProfileDetail.isFollowee = true;
              if (isFreshOne != null) {
                global.showSnackBar(Text("Sucess! You are now following $followeesName."), true);
              }
            } else {
              // global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        } else {
          if (isFreshOne != null) {
            global.hideLoader();
          }
        }
      });
    } catch (e) {
      print("Exception - profile_controller.dart - addFollower():$e");
    }
  }

  Future<void> unFollowUser(int followeeFk, String followeesName) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.unfollowUser(followeeFk).then((result) async {
            if (result.errorId == 0) {
              Get.find<ProfileController>().userProfileDetail.isFollowee = false;
              // User already removed from followees list via optimistic update
              global.showSnackBar(Text("Success! $followeesName is unfollowed."), true);
              update();
            } else {
              // API failed - add user back to followees list and show error
              global.showSnackBar(Text("Failed to unfollow: ${result.errorMessage}"), false);
              // Refresh followees list to restore correct state
              await getFollowees(false, global.user!.userId!, isRequiredAllData: true);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - profile_controller.dart - unFollowUser():$e");
    }
  }

  Future<void> updateAboutMe(String aboutMe) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.updateAboutMe(aboutMe).then((result) async {
            if (result.errorId == 0) {
              global.showSnackBar(const Text("Sucess! About me updated successfully."), true);
              global.user!.aboutMe = aboutMe;
              global.saveUser(global.user!);
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - meet_controller.dart - updateAboutMe():$e");
    }
  }

  Future<void> removeInterest(String interest) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.deleteInterest(interest).then((result) async {
            if (result.errorId == 0) {
              global.showSnackBar(const Text("Sucess! Interest removed successfully."), true);
              global.user!.interests!.remove(interest);
              global.saveUser(global.user!);
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
          });
        }
      });
    } catch (e) {
      print("Exception - meet_controller.dart - removeInterest():$e");
    }
  }

  IconData getGenderIcon(String? gender) {
    if (gender == null) return Icons.person;
    switch (gender.toLowerCase()) {
      case 'man':
      case 'male':
        return FontAwesomeIcons.mars;
      case 'woman':
      case 'female':
        return FontAwesomeIcons.venus;
      case 'non-binary':
        return FontAwesomeIcons.genderless;
      case 'trans':
      case 'transgender':
        return FontAwesomeIcons.transgender;
      case 'prefer not to say':
        return Icons.help_outline;
      default:
        return Icons.person;
    }
  }
}
