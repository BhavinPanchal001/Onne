//flutter
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:date_format/date_format.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/profile_controller.dart';
import 'package:onneai_app/models/compatibility_model.dart';
import 'package:onneai_app/models/current_user_model.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/widgets/common_dialog.dart';
import 'package:onneai_app/widgets/common_dialog2.dart';
import 'package:path_provider/path_provider.dart';
import 'package:onneai_app/models/date_time_model.dart';
import 'package:onneai_app/models/match_filter_model.dart';
import 'package:onneai_app/models/data_model.dart';
import 'package:onneai_app/models/other_user_model.dart';
import 'package:onneai_app/models/pending_invitation_model.dart';
import 'package:onneai_app/screens/invitation_successfull_screen.dart';
import 'package:onneai_app/screens/login_screen.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/utils/global.dart';
import 'package:onneai_app/widgets/common_textformfield.dart';
import 'package:share_plus/share_plus.dart';
// import 'package:share_plus/share_plus.dart';

class MatchController extends GetxController {
  int currentTabIndex = 0;
  bool isMatchLoaded = false;
  bool isLoadingMoreCompatibility = false;
  int compatibilityApiCallCount = 0;
  bool isCompatibilityLoaded = false;
  APIHelper apiHelper = APIHelper();
  DataModel? onneMatch = DataModel(userList: []);
  // New list to store all matches for checking isAlreadyMatch
  List<OtherUser> allMatches = [];
  int pageNumber = 1;

  // Method to add a match to allMatches list immediately
  void addMatchToAllMatches(int matchFK, String otherUserName) {
    // Check if match already exists to avoid duplicates
    if (!allMatches.any((user) => user.matchFk == matchFK)) {
      // Create a temporary OtherUser object for the new match
      OtherUser newMatch = OtherUser(
        numberId: matchFK,
        name: otherUserName,
        matchFk: matchFK,
      );
      allMatches.add(newMatch);
      update();
    }
  }

  // Method to remove a match from allMatches list immediately
  void removeMatchFromAllMatches(int matchFK) {
    allMatches.removeWhere((user) => user.matchFk == matchFK);
    update();
  }

  bool _isSameMatchedUser(OtherUser user, int userFk) {
    return user.userFk == userFk ||
        user.matchFk == userFk ||
        user.numberId == userFk ||
        user.accountFk == userFk;
  }

  void removeUserFromLocalCaches(int userFk) {
    allMatches.removeWhere((user) => _isSameMatchedUser(user, userFk));
    onneMatch?.userList
        ?.removeWhere((user) => _isSameMatchedUser(user, userFk));

    if (currentCompatibilityUserFk == userFk) {
      currentCompatibilityUserFk = null;
      currentSwipePageIndex = 0;
      currentCardStep = 0;
      pageNumberForCompatibility = 1;
      isCompatibilityLoaded = false;
      compatibility = Compatibility();
    }

    update();
  }

  // Method to fetch all matches and populate allMatches list
  Future<void> getAllMatches() async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          // Use appropriate page size based on user's premium status
          int pageSize = global.user!.isPremiumUser == true ? 1000 : 5;
          await apiHelper
              .getMatches(matchFilter, 1, pageSize)
              .then((result) async {
            if (result.errorId == 0 && result.data != null) {
              allMatches.clear(); // Clear existing data
              allMatches.addAll(result.data.userList);
              update();
            }
          });
        }
      });
    } catch (e) {
      print("Exception - match_controller.dart - getAllMatches():$e");
    }
  }

  // Method to refresh allMatches list (useful when returning to search screen)
  Future<void> refreshAllMatches() async {
    await getAllMatches();
  }

  // Method to check if allMatches needs refresh (when returning to search screen)
  Future<void> ensureAllMatchesLoaded() async {
    // If allMatches is empty or has only a few items, refresh it
    if (allMatches.isEmpty || allMatches.length < 10) {
      await refreshAllMatches();
    }
  }

  Future<void> refreshMatchDataAfterAccountUpdate() async {
    try {
      clearDataForLazyLoading();
      await getMatches(false);
      await refreshAllMatches();

      if (currentCompatibilityUserFk != null) {
        currentSwipePageIndex = 0;
        currentCardStep = 0;
        pageNumberForCompatibility = 1;
        compatibility = Compatibility();
        await getCompatibility(currentCompatibilityUserFk!, isHideLoader: true);
      }
    } catch (e) {
      print(
          "Exception - match_controller.dart - refreshMatchDataAfterAccountUpdate():$e");
    }
  }

  final fEmail = FocusNode();
  final fPassword = FocusNode();
  final fGenderForNewMatch = FocusNode();
  int currentSwipePageIndex = 0;
  int totalCountOfPendingInvitations = 0;
  final fTypeAhead = FocusNode();
  final fPersonName = FocusNode();
  final fEmailForNew = FocusNode();
  int pageSize = 5;
  File? profilePic;
  final fPasswordForNew = FocusNode();
  final fGender = FocusNode();
  int? currentCompatibilityUserFk;
  bool? isMatchinitcalled = false;
  int compatibilityPageIndex = 1;
  final fBirthDate = FocusNode();
  int pageNumberForCompatibility = 1;
  int selectedOptionForInvitation = 1;
  bool canGoToCompatibility = false;
  int pageSizeForCompatibility = 5;

  // Pending Invitations properties
  List<OtherUser> pendingInvitations = [];
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isPendingInvitationsLoaded = false;
  int pendingInvitationsPageNumber = 1;
  int pendingInvitationsPageSize = 10;
  bool isMorePendingInvitationsAvailable = true;
  bool isAllPendingInvitationsLoaded = false;
  final fBirthTime = FocusNode();
  final fBirthPlace = FocusNode();
  TextEditingController cTypeAhead = TextEditingController();
  int currentCardStep = 0;
  Compatibility compatibility = Compatibility();
  TextEditingController cEmail = TextEditingController();
  TextEditingController cPersonName = TextEditingController();
  TextEditingController cBirthDate = TextEditingController();
  TextEditingController cBirthTime = TextEditingController();
  TextEditingController cBirthPlace = TextEditingController();
  bool isAllDataLoaded = false;
  bool isDataActuallyLoadingForFirstTimeForPendingInvitations = false;
  bool isMoreDataAvailableForPendingInvitations = false;

  bool isMoreDataAvailable = false;
  MatchFilter matchFilter = MatchFilter();
  @override
  void onInit() async {
    super.onInit();
    // Initialize allMatches with all existing matches
    getAllMatches();
  }

  String? selectedBirthPlaceId;
  DateTime? selectedDate;

  clearDataForLazyLoading() {
    isAllDataLoaded = false;
    isDataActuallyLoadingForFirstTime = false;
    isMoreDataAvailable = false;
    onneMatch = DataModel(userList: []);
    // Don't clear allMatches - keep it for isAlreadyMatch checking
    pageNumber = 1;
    isMatchinitcalled = false; // Reset to force reload on next visit
    // cSearch.text = "";
    // update();
  }

  clearDataForLazyLoadingForPendingInvitation() {
    isAllPendingInvitationsLoaded = false;
    isDataActuallyLoadingForFirstTimeForPendingInvitations = false;
    isMoreDataAvailableForPendingInvitations = false;
    pendingInvitations = [];
    pendingInvitationsPageNumber = 1;
    // cSearch.text = "";
    // update();
  }

  TimeOfDay? selectedBirthTime;
  String? selectedGender;
  List<String> genders = ["Male", "Female"];

  Future<void> selectTime(BuildContext context) async {
    // final TimeOfDay? picked = await showTimePicker(
    //   context: context,
    //   // initialDate: DateTime.now(),
    //   initialTime: const TimeOfDay(hour: 10, minute: 47),
    // );
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedBirthTime ??
          TimeOfDay(hour: DateTime.now().hour, minute: DateTime.now().minute),
      builder: (context, child) {
        final isDark = Get.find<ColorController>().isDarkMode;

        return Theme(
          data: Theme.of(context).copyWith(
            dialogBackgroundColor: Colors.white,
            colorScheme: isDark == true
                ? ColorScheme.dark(
                    primary: Theme.of(context).primaryColor,
                    secondary: Theme.of(context).primaryColor,
                    onSecondary: Colors.white,
                    surface: Colors.grey[850]!,
                    onSurface: Colors.white,
                  )
                : ColorScheme.light(
                    primary: Theme.of(context).primaryColor,
                    secondary: Theme.of(context).primaryColor,
                    onSecondary: Colors.white,
                    surface: Colors.white,
                    onSurface: Colors.black,
                  ),
            textTheme: Theme.of(context).textTheme.apply(
                  bodyColor: isDark == true ? Colors.white : Colors.black,
                  displayColor: isDark == true ? Colors.white : Colors.black,
                ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).primaryColor,
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      selectedBirthTime = picked;
      // selectedBirthTime.
      // cBirthTime.text = TimeOfDay.fromDateTime(selectedBirthTime!, [dd, '-', mm, '-', yyyy]);
      // cBirthTime.text = DateFormat.yMd().add_jm().format(DateTime.now());
      final localizations = MaterialLocalizations.of(context);
      final formattedTime = localizations.formatTimeOfDay(selectedBirthTime!);
      cBirthTime.text = formattedTime;
      update();
    }
  }

  Future<void> addNewMatch() async {
    try {
      CurrentUser tempUser = CurrentUser();
      tempUser.firstName = cPersonName.text;
      // tempUser.password = cPasswordForNew.text;
      // tempUser.email = cEmailForNew.text;
      tempUser.placeOfBirthPlaceName = cBirthPlace.text;
      tempUser.gender = selectedGender;
      tempUser.placeOfBirthPlaceId = selectedBirthPlaceId;
      tempUser.dateOfBirth = DateTimeModel(
        day: selectedDate!.day,
        month: selectedDate!.month,
        year: selectedDate!.year,
        hour: selectedBirthTime?.hour,
        minute: selectedBirthTime?.minute,
      );

      global.showOnlyLoaderDialog(Get.context!);
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.addNewMatch(tempUser).then((result) async {
            global.hideLoader();
            if (result.errorId == 0) {
              // global.user = result.data;
              // global.saveUser(global.user!);
              // Get.to(() => const SignUpSuccessfullScreen());
              Get.back(result: "Match Added");
              canGoToCompatibility = true;
              global.showSnackBar(
                  Text(
                      "Success! ${tempUser.firstName} has been added in your match."),
                  true);
            } else {
              global.showSnackBar(
                  Text(result.errorMessage ?? "Something went wrong"), false);
            }
            update();
          });
        }
      });
    } catch (e) {
      print("Exception - login_controller.dart - addNewMatch():$e");
    }
  }

  Future<File> convertUint8ListToFile(Uint8List data, String fileName) async {
    // Get the temporary directory of the device
    final directory = await getTemporaryDirectory();

    // Create a path for the file
    final path = '${directory.path}/$fileName';

    // Create the file and write the data to it
    return File(path).writeAsBytes(data);
  }

  clearForm() {
    profilePic = null;
    cPersonName.text = '';
    cBirthDate.text = '';
    cBirthTime.text = "";
    cBirthPlace.text = "";
    selectedGender = null;
    // update();
  }

  Future imagePickerForAddNewMatch(context) async {
    return Get.bottomSheet(
        Container(
            decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25))),
            height: 210,
            width: Get.width,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    "Select Image", //"Select Image",
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium!
                        .copyWith(fontSize: 20, color: Colors.white),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10, left: 15, right: 15),
                  child: Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5)),
                    child: ListTile(
                      leading: Icon(
                        Icons.image,
                        size: 25,
                        color: theme.secondaryBlueColor,
                      ),
                      title: Text(
                        "Gallery",
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium!
                            .copyWith(color: theme.secondaryBlueColor),
                      ),
                      onTap: () async {
                        Uint8List? image = await prepareImage(1);
                        if (image != null) {
                          global.showOnlyLoaderDialog(context);
                          String imageBase64 = base64.encode(image);
                          profilePic = await convertUint8ListToFile(
                              image, "${DateTime.now()}");
                          update();
                          global.hideLoader();
                        }
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
                  child: Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5)),
                    child: ListTile(
                      leading: Icon(Icons.camera,
                          size: 25, color: theme.secondaryBlueColor),
                      title: Text(
                        "Camera",
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium!
                            .copyWith(color: theme.secondaryBlueColor),
                      ),
                      onTap: () async {
                        Uint8List? image = await prepareImage(2);
                        if (image != null) {
                          global.showOnlyLoaderDialog(context);
                          String imageBase64 = base64.encode(image);
                          profilePic = await convertUint8ListToFile(
                              image, "${DateTime.now()}");
                          update();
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

  Future<void> selectDate(BuildContext context) async {
    // final DateTime? picked = await showDatePicker(
    //   context: context,
    //   // initialDate: DateTime.now(),
    //   firstDate: DateTime(1900),
    //   lastDate: DateTime.now(),
    //   builder: (context, child) {
    //     return Theme(
    //       data: Theme.of(context).copyWith(
    //         inputDecorationTheme: const InputDecorationTheme(
    //           labelStyle: TextStyle(color: Colors.black),
    //           floatingLabelBehavior: FloatingLabelBehavior.auto,
    //           // ✅ Add this line:
    //           hintStyle: TextStyle(color: Colors.black),
    //         ),
    //         // textTheme: const TextTheme(
    //         //   // These still help with the dialog's other text
    //         //   bodyMedium: TextStyle(color: Colors.black),
    //         //   titleMedium: TextStyle(color: Colors.black),
    //         // ),
    //         // // ✅ This is the actual fix:
    //         // primaryTextTheme: TextTheme(
    //         //   titleLarge: TextStyle(color: Colors.black), // Material 3
    //         //   bodyLarge: TextStyle(color: Colors.black), // Material 2
    //         // ),
    //       ),
    //       child: child!,
    //     );
    //   },
    // );
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      currentDate: selectedDate,
      builder: (context, child) {
        final isDark = Get.find<ColorController>().isDarkMode;
        // final isDark = false;
        return Theme(
          data: Theme.of(context).copyWith(
            /// 🔥 This is the important addition

            colorScheme: isDark == true
                ? ColorScheme.dark(
                    primary: Theme.of(context).primaryColor,
                    secondary: Theme.of(context).primaryColor,
                    onSecondary: Colors.white,
                    surface: Colors.grey[850]!,
                    onSurface: Colors.white,
                    onPrimary: Colors.white)
                : ColorScheme.light(
                    primary: Theme.of(context).primaryColor,
                    secondary: Theme.of(context).primaryColor,
                    onSecondary: Colors.white,
                    surface: Colors.white,
                    onSurface: const Color(0xFF2A2B52),
                    onPrimary: const Color(0xFF2A2B52)),
            inputDecorationTheme: InputDecorationTheme(
              labelStyle: TextStyle(
                  color: isDark == true ? Colors.white : Colors.black),
              hintStyle: TextStyle(
                  color: isDark == true ? Colors.white70 : Colors.black54),
            ),
            textTheme: Theme.of(context).textTheme.apply(
                  bodyColor: isDark == true ? Colors.white : Colors.black,
                  displayColor: isDark == true ? Colors.white : Colors.black,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      selectedDate = picked;
      // Use locale-based date formatting
      cBirthDate.text = global.formatDateByLocale(selectedDate!, context);
    }
  }

  bool isDataActuallyLoadingForFirstTime = false;

  Future<void> getMatches(bool isForLazyloading, {bool hideLoader = false}) async {
    try {
      if (isForLazyloading == false) {
        isMatchLoaded = false;
        update();
      }
      await global.checkBody().then((result) async {
        if (result) {
          // if (onneMatch!.userList!.isNotEmpty) {
          //   pageNumber = onneMatch!.userList!.length + 1;
          // }
          await apiHelper
              .getMatches(matchFilter, pageNumber, pageSize)
              .then((result) async {
            if (result.errorId == 0) {
              if (result.data != null) {
                // onneMatch = result.data;
                List<OtherUser> users = result.data.userList;
                onneMatch!.userList!.addAll(users);
                // allMatches is managed separately through getAllMatches() and addMatchToAllMatches()
                onneMatch!.isLimitReached = result.data.isLimitReached;
                onneMatch!.userFk = result.data.userFk;
                onneMatch!.isPremiumAccount = result.data.isPremiumAccount;
                if (users.isEmpty) {
                  isMoreDataAvailable = false;
                  isAllDataLoaded = true;
                  update();
                }
              } else {
                onneMatch = DataModel();
                isMoreDataAvailable = false;
                isAllDataLoaded = true;
                update();
              }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }
            if (isForLazyloading == false) {
              isMatchLoaded = true;
              isMatchinitcalled =
                  true; // Mark as initialized after successful load
              update();
            }
          });
        }
      });
    } catch (e) {
      print("Exception - match_controller.dart - getMatches():$e");
    }
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    return emailRegex.hasMatch(email);
  }

  void showMultiInviteCommonDialog(
      BuildContext context, String title, String subTitle, bool isOptional) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController lastNameController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    String? nameError;
    String? emailError;

    final List<Map<String, String>> invites = [];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return CommonDialog2(
              secondaryPadding:
                  EdgeInsets.only(left: 15, right: 15, bottom: 15),
              titleText: title,
              subTitleText: subTitle,
              primaryButtonText: invites.isNotEmpty
                  ? "Submit"
                  : isOptional
                      ? "Submit"
                      : "Send Invite",
              // secondaryButtonText: isOptional ? "Skip" : "Cancel",
              secondaryButtonText:
                  invites.isNotEmpty ? "Cancel" : "Add another person",
              voidCallbackForPrimaryButton: () async {
                if (_formKey.currentState!.validate() || invites.isNotEmpty) {
                  String name = nameController.text.trim();
                  String email = emailController.text.trim();

                  nameError = name.isEmpty ? "Name is required" : null;
                  emailError = email.isEmpty
                      ? "Email is required"
                      : !_isValidEmail(email)
                          ? "Invalid email format"
                          : null;

                  setState(() {});

                  if (nameError == null && emailError == null) {
                    invites.add({
                      "name": name,
                      "email": email,
                    });
                  }

                  if (invites.isNotEmpty) {
                    Navigator.pop(context);
                    await _submitInvitations(
                        invites, isOptional ? false : true);
                  }
                }
              },
              voidCallbackForSecondayButton: () {
                if (invites.isNotEmpty) {
                  Navigator.pop(context);
                } else {
                  if (_formKey.currentState!.validate()) {
                    String name = nameController.text.trim();
                    String email = emailController.text.trim();

                    nameError = name.isEmpty ? "Name is required" : null;
                    emailError = email.isEmpty
                        ? "Email is required"
                        : !_isValidEmail(email)
                            ? "Invalid email format"
                            : null;

                    setState(() {});

                    if (nameError == null && emailError == null) {
                      setState(() {
                        invites.add({
                          "name": name,
                          "email": email,
                        });
                        nameError = null;
                        emailError = null;
                      });

                      nameController.clear();
                      emailController.clear();
                    }
                  }
                }
              },
              closeButton: GestureDetector(
                onTap: () {
                  Get.back();
                },
                child: CircleAvatar(
                  backgroundColor: colorController.isDarkMode == true
                      ? Color(0xFF242548)
                      : Colors.transparent,
                  radius: 18,
                  child: Center(
                    child: Image.asset(
                      "assets/images/closeImage.png",
                      height: 15,
                      color: colorController.isDarkMode == true
                          ? Colors.white
                          : Colors.black,
                    ),
                  ),
                ),
              ),
              secondaryWidget: Column(
                children: [
                  // First Name
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.end,
                  //   children: [
                  //     GestureDetector(
                  //       onTap: () {
                  //         if (_formKey.currentState!.validate()) {
                  //           String name = nameController.text.trim();
                  //           String email = emailController.text.trim();

                  //           nameError = name.isEmpty ? "Name is required" : null;
                  //           emailError = email.isEmpty
                  //               ? "Email is required"
                  //               : !_isValidEmail(email)
                  //                   ? "Invalid email format"
                  //                   : null;

                  //           setState(() {});

                  //           if (nameError == null && emailError == null) {
                  //             setState(() {
                  //               invites.add({
                  //                 "name": name,
                  //                 "email": email,
                  //               });
                  //               nameError = null;
                  //               emailError = null;
                  //             });

                  //             nameController.clear();
                  //             emailController.clear();
                  //           }
                  //         }
                  //       },
                  //       child: CircleAvatar(
                  //         backgroundColor: Theme.of(context).primaryColor,
                  //         // backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                  //         radius: 18,
                  //         child: Center(
                  //           child: Image.asset(
                  //             "assets/images/add-circle.png",
                  //             height: 22,
                  //           ),
                  //         ),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Container(
                          // color: Colors.blue,
                          height: 65,
                          child: CommonTextFormField(

                              // height: 70,
                              controller: nameController,
                              hintText: "Name",
                              textInputAction: TextInputAction.next,
                              textCapitalization: TextCapitalization.words,
                              validator: (val) {
                                if (val == null || val.isEmpty) {
                                  return "Name is required";
                                }
                                return null;
                              }),
                        ),
                        // Container(
                        //   // color: Colors.yellow,
                        //   height: 65,
                        //   child: CommonTextFormField(
                        //       // height: 70,
                        //       controller: lastNameController,
                        //       hintText: "Last Name",
                        //       textInputAction: TextInputAction.next,
                        //       textCapitalization: TextCapitalization.words,
                        //       validator: (val) {
                        //         if (val == null || val.isEmpty) {
                        //           return "Last Name is required";
                        //         }
                        //         return null;
                        //       }),
                        // ),

                        // Email
                        Container(
                          // color: Colors.red,
                          child: CommonTextFormField(
                              height: 65,
                              controller: emailController,
                              hintText: "Email",
                              textInputAction: TextInputAction.done,
                              validator: (val) {
                                if (val == null || val.isEmpty) {
                                  return "Email is required";
                                } else if (!GetUtils.isEmail(val)) {
                                  return "Email is not valid";
                                }
                                return null;
                              }),
                        ),
                        SizedBox(height: 10),
                      ],
                    ),
                  ),
                  // Add button
                  // Align(
                  //   alignment: Alignment.centerRight,
                  //   child: ElevatedButton(
                  //     style: ElevatedButton.styleFrom(
                  //       backgroundColor: context.theme.primaryColor,
                  //       padding:
                  //           EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(5),
                  //       ),
                  //     ),
                  //     onPressed: () {
                  //       String firstName = firstNameController.text.trim();
                  //       String lastName = lastNameController.text.trim();
                  //       String email = emailController.text.trim();

                  //       if (firstName.isNotEmpty &&
                  //           lastName.isNotEmpty &&
                  //           _isValidEmail(email)) {
                  //         setState(() {
                  //           invites.add({
                  //             "firstName": firstName,
                  //             "lastName": lastName,
                  //             "email": email,
                  //           });
                  //         });

                  //         firstNameController.clear();
                  //         lastNameController.clear();
                  //         emailController.clear();
                  //       }
                  //     },
                  //     child: Text("Add"),
                  //   ),
                  // ),
                  SizedBox(height: 10),

                  // List of added invitees
                  if (invites.isNotEmpty)
                    Container(
                      height: 200,
                      width: Get.width,
                      constraints: BoxConstraints(maxHeight: 200),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            ListView.builder(
                              physics: NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: invites.length,
                              itemBuilder: (context, index) {
                                return Container(
                                  margin: EdgeInsets.only(bottom: 10),
                                  padding: EdgeInsets.only(left: 10),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: colorController.isDarkMode!
                                            ? Colors.white
                                            : theme.secondaryBlueColor),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    minVerticalPadding: 0,
                                    dense: true,
                                    title: Text(
                                      invites[index]['name'] ?? "",
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: colorController.isDarkMode!
                                              ? Colors.white
                                              : theme.secondaryBlueColor),
                                    ),
                                    subtitle: Text(
                                      invites[index]['email'] ?? "",
                                      style: TextStyle(
                                          color: colorController.isDarkMode!
                                              ? Colors.white
                                              : theme.secondaryBlueColor),
                                    ),
                                    trailing: IconButton(
                                      icon:
                                          Icon(Icons.close, color: Colors.red),
                                      onPressed: () {
                                        setState(() {
                                          invites.removeAt(index);
                                        });
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                            GestureDetector(
                              onTap: () {
                                if (_formKey.currentState!.validate()) {
                                  String name = nameController.text.trim();
                                  String email = emailController.text.trim();

                                  nameError =
                                      name.isEmpty ? "Name is required" : null;
                                  emailError = email.isEmpty
                                      ? "Email is required"
                                      : !_isValidEmail(email)
                                          ? "Invalid email format"
                                          : null;

                                  setState(() {});

                                  if (nameError == null && emailError == null) {
                                    setState(() {
                                      invites.add({
                                        "name": name,
                                        "email": email,
                                      });
                                      nameError = null;
                                      emailError = null;
                                    });

                                    nameController.clear();
                                    emailController.clear();
                                  }
                                }
                              },
                              child: Container(
                                width: Get.width,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      backgroundColor:
                                          colorController.isDarkMode == true
                                              ? Color(0xFF242548)
                                              : Colors.transparent,
                                      radius: 18,
                                      child: Center(
                                        child: Image.asset(
                                          "assets/images/Union.png",
                                          height: 15,
                                          color:
                                              colorController.isDarkMode == true
                                                  ? Colors.white
                                                  : Colors.black,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.only(left: 15),
                                      child: Text(
                                        "Add another person",
                                        style: TextStyle(
                                            color: colorController.isDarkMode!
                                                ? Colors.white
                                                : theme.secondaryBlueColor),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    )
                  // else
                  //   Text(
                  //     "No invitees added yet",
                  //     style: TextStyle(color: colorController.isDarkMode! ? Colors.white : theme.secondaryBlueColor),
                  //   ),
                ],
              ),
            );
          },
        );
      },
    ).then((result) {
      if (result != null && result is List<Map<String, String>>) {
        print("Submitted invitees: $result");
        // API call or further logic here
      }
    });
  }

  void inviteForOnne() async {
    global.showOnlyLoaderDialog(Get.context);

    final box = Get.context!.findRenderObject() as RenderBox?;
    final result = await Share.share(
        "Let's check our compatibility together! Download the trending Astrology A.I. app called Onne for Android at https://play.google.com/store/apps/details?id=com.onneai.app&hl=en and for iOS at https://itunes.apple.com/app/id6529546406?mt=");
    global.hideLoader();
    if (result.status == ShareResultStatus.success) {
      Get.to(() => const InvitationSuccessfullScreen());
    }
  }

  int _requestId = 0;
  Future<void> getCompatibility(int otherUserFK, {bool? isHideLoader}) async {
    try {
      if (isHideLoader == null) {
        isCompatibilityLoaded = false;
      }
      // update();
      await global.checkBody().then((result) async {
        if (result) {
          final currentRequestId = ++_requestId;
          await apiHelper
              .getCompatibility(
                  global.user!.userId!,
                  otherUserFK,
                  true,
                  pageNumberForCompatibility,
                  global.user!.isPremiumUser!
                      ? 10000
                      : pageSizeForCompatibility)
              .then((result) async {
            // if (result.errorId == 0) {
            //   compatibility = result.data;
            // } else {
            //   global.showSnackBar(Text("${result.errorMessage}"), false);
            // }
            if (_requestId == currentRequestId) {
              if (result.errorId == 0 && result.data != null) {
                Compatibility tempCompatibility = result.data;
                if (compatibility.insightsList == null) {
                  compatibility.insightsList = [];
                }
                isLoadingMoreCompatibility = false;
                compatibility.insightsList!
                    .addAll(tempCompatibility.insightsList!);
                compatibility.isLimitReached = tempCompatibility.isLimitReached;
                compatibility.isPremiumAccount =
                    tempCompatibility.isPremiumAccount;
                compatibility.isOnline = tempCompatibility.isOnline;
                compatibility.compatibilityPercentage =
                    tempCompatibility.compatibilityPercentage;
                compatibility.user1Fk = tempCompatibility.user1Fk;
                compatibility.user2Fk = tempCompatibility.user2Fk;
                compatibility.isMatch = tempCompatibility.isMatch;
                if (tempCompatibility.insightsList!.length <
                    pageSizeForCompatibility) {
                  compatibility.isCompatibilityRecordFinished = true;
                }
                // aboutMeInsights = result.data;
              } else {
                global.showSnackBar(
                    Text(result.errorMessage ?? "Something went wrong"), false);
              }
              if (isHideLoader == null) {
                isCompatibilityLoaded = true;
              }
              update();
            } else {
              // old call → ignore
              print("Old api call for getCompatibility appi");
            }
          });
        }
      });
    } catch (e) {
      print("Exception - match_controller.dart - getCompatibility():$e");
    }
  }

  Future<void> addMatch(int matchFK, String otherUserName,
      {bool? isFreshOne}) async {
    try {
      if (isFreshOne != null) {
        global.showOnlyLoaderDialog(Get.context);
      }
      await global.checkBody().then((result) async {
        if (result) {
          if ((global.user!.isPremiumUser == true)) {
            await apiHelper.addMatch(matchFK).then((result) async {
              if (result.errorId == 0) {
                // Add to allMatches immediately for UI update
                addMatchToAllMatches(matchFK, otherUserName);
                // await Get.find<ProfileController>().addFollower(matchFK, otherUserName);
                if (isFreshOne != null) {
                  global.hideLoader();
                }
                if (isFreshOne != null) {
                  canGoToCompatibility = true;
                  global.showSnackBar(
                      Text(
                          "Success! $otherUserName has been added in your match."),
                      true);
                }

                if (Get.find<ProfileController>()
                        .userProfileDetail
                        .compatibilityPercentage !=
                    0) {
                  Get.find<ProfileController>().userProfileDetail.isMatch =
                      true;
                  Get.find<ProfileController>().update();
                }
                if (compatibility.insightsList!.isNotEmpty) {
                  compatibility.isMatch = true;
                  update();
                }
                // Refresh the matches list page with latest data
                clearDataForLazyLoading();
                getMatches(false);
              } else {
                if (isFreshOne != null) {
                  global.hideLoader();
                  global.showSnackBar(Text("${result.errorMessage}"), false);
                }
              }
            });
          } else if (global.user!.isPremiumUser == false) {
            if (onneMatch!.userList!.isEmpty) {
              clearDataForLazyLoading();
              await getMatches(false);
            }
            if (onneMatch!.userList!.length >= 5) {
              if (isFreshOne != null) {
                global.hideLoader();
              }
              canGoToCompatibility = false;
              global.showSnackBar(
                  Text(
                      "You have already added 5 matches. To add more, you'll need to upgrade to premium"),
                  false);
            } else {
              await apiHelper.addMatch(matchFK).then((result) async {
                if (result.errorId == 0) {
                  // Add to allMatches immediately for UI update
                  addMatchToAllMatches(matchFK, otherUserName);
                  // await Get.find<ProfileController>().addFollower(matchFK, otherUserName);
                  if (isFreshOne != null) {
                    global.hideLoader();
                  }

                  if (isFreshOne != null) {
                    canGoToCompatibility = true;
                    global.showSnackBar(
                        Text(
                            "Success! $otherUserName has been added in your match."),
                        true);
                  }
                  if (Get.find<ProfileController>()
                          .userProfileDetail
                          .compatibilityPercentage !=
                      0) {
                    Get.find<ProfileController>().userProfileDetail.isMatch =
                        true;
                    Get.find<ProfileController>().update();
                  }
                  if (compatibility.insightsList != null &&
                      compatibility.insightsList!.isNotEmpty) {
                    compatibility.isMatch = true;
                    update();
                  }
                  // Refresh the matches list page with latest data
                  clearDataForLazyLoading();
                  getMatches(false);
                } else {
                  if (isFreshOne != null) {
                    global.hideLoader();
                    global.showSnackBar(Text("${result.errorMessage}"), false);
                  }
                }
              });
            }
          }
          //  else {
          //   global.showSnackBar(Text("You have already added 5 matches. To add more, you'll need to upgrade to premium"), false);
          // }
        } else {
          if (isFreshOne != null) {
            global.hideLoader();
          }
        }
      });
    } catch (e) {
      print("Exception - home_controller.dart - getOnneNow():$e");
    }
  }

  Future<void> removeMatch(int matchFK, String otherUserName,
      {bool? isFromMatchList}) async {
    try {
      global.showOnlyLoaderDialog(Get.context);
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.removeMatch(matchFK).then((result) async {
            global.hideLoader();
            if (result.errorId == 0) {
              // Remove from both lists immediately for UI update
              removeMatchFromAllMatches(matchFK);
              onneMatch!.userList!
                  .removeWhere((element) => element.matchFk == matchFK);

              global.showSnackBar(
                  Text(
                      "Success! $otherUserName has been removed from your match."),
                  true);
              if (Get.find<ProfileController>()
                      .userProfileDetail
                      .compatibilityPercentage !=
                  0) {
                Get.find<ProfileController>().userProfileDetail.isMatch = false;
                Get.find<ProfileController>().update();
              }
              if (compatibility.insightsList!.isNotEmpty) {
                compatibility.isMatch = false;
                update();
              }
              // Update UI immediately without rebuilding entire list
              update();
              // if (isFromMatchList == null) {
              //   clearDataForLazyLoading();
              //   await getMatches(false);
              // } else {
              //   onneMatch!.userList!
              //       .removeWhere((element) => element.numberId == matchFK);
              //   update();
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
      print("Exception - match_controller.dart - removeMatch():$e");
    }
  }

  bool isDataLoaded = true;

  // Pending Invitations Methods
  void clearPendingInvitationsForLazyLoading() {
    pendingInvitations.clear();
    pendingInvitationsPageNumber = 1;
    isMorePendingInvitationsAvailable = true;
    isAllPendingInvitationsLoaded = false;
  }

  Future<void> getPendingInvitations(bool isForLazyloading) async {
    try {
      if (isForLazyloading == false) {
        isPendingInvitationsLoaded = false;
        update();
      }

      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper
              .getPendingInvitations(pendingInvitationsPageNumber,
                  pendingInvitationsPageSize, global.user!.userId!)
              .then((result) async {
            // pendingInvitations
            if (result.errorId == 0) {
              if (result.data != null) {
                pendingInvitations.addAll(result.data);

                totalCountOfPendingInvitations = pendingInvitations.isNotEmpty
                    ? pendingInvitations.first.totalCount ?? 0
                    : 0;
                if (result.data.isEmpty) {
                  isMorePendingInvitationsAvailable = false;
                  isAllPendingInvitationsLoaded = true;
                }
              } else {
                totalCountOfPendingInvitations = 0;
                isMorePendingInvitationsAvailable = false;
                isAllPendingInvitationsLoaded = true;
              }
            } else {
              global.showSnackBar(Text("${result.errorMessage}"), false);
            }

            if (isForLazyloading == false) {
              isPendingInvitationsLoaded = true;
              update();
            }
            update();
          });
        }
      });
    } catch (e) {
      print("Exception - match_controller.dart - getPendingInvitations():$e");
    }
  }

  Future<void> resendInvitation(int index) async {
    try {
      global.showOnlyLoaderDialog(Get.context!);

      final invitation = pendingInvitations[index];

      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper
              .resendInvitation(
                  global.user!.userId!,
                  invitation.requesteeName ?? "Unknown",
                  invitation.requesteeEmail ?? "",
                  invitation.requestSentCount ?? 0)
              .then((result) async {
            global.hideLoader();

            if (result.errorId == 0) {
              global.showSnackBar(
                  Text("Invitation resent successfully!"), true);
              pendingInvitations[index].requestSentCount =
                  (pendingInvitations[index].requestSentCount ?? 0) + 1;
              update();
            } else {
              global.showSnackBar(
                  Text(result.errorMessage ?? "Failed to resend invitation"),
                  false);
            }
          });
        } else {
          global.hideLoader();
        }
      });
    } catch (e) {
      global.hideLoader();
      print("Exception - match_controller.dart - resendInvitation():$e");
    }
  }

  Future<void> deleteInvvitation(List<int> invitationIds) async {
    try {
      global.showOnlyLoaderDialog(Get.context!);

      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.deleteInvitation(invitationIds).then((result) async {
            global.hideLoader();

            if (result.errorId == 0) {
              global.showSnackBar(
                  Text("Invitation deleted successfully!"), true);

              // Remove the invitation from the list
              pendingInvitations
                  .removeWhere((inv) => invitationIds.contains(inv.requestId));
              update();
              if (pendingInvitations.isNotEmpty) {
                totalCountOfPendingInvitations =
                    totalCountOfPendingInvitations - 1;
                update();
              } else {
                totalCountOfPendingInvitations = 0;
                update();
              }
            } else {
              global.showSnackBar(
                  Text(result.errorMessage ?? "Failed to delete invitation"),
                  false);
            }
          });
        } else {
          global.hideLoader();
        }
      });
    } catch (e) {
      global.hideLoader();
      print("Exception - match_controller.dart - deleteInvitation():$e");
    }
  }

  Future<void> _submitInvitations(
      List<Map<String, String>> invites, bool sendEmail) async {
    try {
      global.showOnlyLoaderDialog(Get.context!);

      int successCount = 0;
      int failCount = 0;
      List<PendingInvitation> pendingInvitations = [];
      for (var i = 0; i < invites.length; i++) {
        String requesteeName = invites[i]['name']!;
        String requesteeEmail = invites[i]['email']!;
        pendingInvitations.add(PendingInvitation(
            requestId: 0,
            requestorId: global.user!.userId!,
            requesteeName: requesteeName,
            requesteeEmail: requesteeEmail,
            requestSentCount: 1,
            sendEmailToRequestee: sendEmail));
      }

      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper
              .addPendingInvitation(pendingInvitations)
              .then((result) {
            if (result.errorId == 0) {
              successCount++;
            } else {
              failCount++;
              print("Failed to send invitation}");
            }
          });
        }
      });

      for (var invite in invites) {
        String requesteeName = invite['name']!;
        String requesteeEmail = invite['email']!;
      }

      global.hideLoader();

      if (pendingInvitations.length > 0 && successCount > 0) {
        sendEmail == false
            ? global.showSnackBar(
                Text(pendingInvitations.length == 1
                    ? "Invitation saved successfully"
                    : "Invitations saved successfully"),
                true)
            : global.showSnackBar(
                Text(pendingInvitations.length == 1
                    ? "Successfully sent ${pendingInvitations.length} invitation!"
                    : "Successfully sent ${pendingInvitations.length} invitations!"),
                true);
        clearPendingInvitationsForLazyLoading();
        isPendingInvitationsLoaded = false;
        update();
        // Reload pending invitations
        getPendingInvitations(false);
      }

      if (failCount > 0) {
        global.showSnackBar(
            Text("Failed to send $failCount invitation(s)"), false);
      }
    } catch (e) {
      global.hideLoader();
      print("Exception - match_controller.dart - _submitInvitations():$e");
      global.showSnackBar(
          Text("An error occurred while sending invitations"), false);
    }
  }
}
