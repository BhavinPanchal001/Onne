import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:bot_toast/bot_toast.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
// import 'package:image_crop/image_crop.dart';
import 'dart:ui' as ui;
import 'package:showcaseview/showcaseview.dart';
// import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:native_image_cropper/native_image_cropper.dart';
import 'package:onneai_app/controllers/bottom_nav_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/models/current_user_model.dart';
import 'package:onneai_app/models/date_time_model.dart';
import 'package:onneai_app/utils/firebase_options_old.dart';
import 'package:onneai_app/utils/full_screen_image_cropper.dart';
import 'package:onneai_app/utils/image_cropper_dialog.dart';
import 'package:onneai_app/widgets/common_dialog.dart';
import 'package:onneai_app/widgets/common_dialog2.dart';
import 'package:onneai_app/widgets/common_shadermask_icon.dart';
import 'package:onneai_app/controllers/inapp_purchase_controller.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';
import 'package:onneai_app/utils/api_helper.dart';
import 'package:onneai_app/utils/secure_storage.dart';

import '../controllers/network_controller.dart';

NetworkController networkController = Get.put(NetworkController());
ColorController colorController = Get.find<ColorController>();
SplashController splashController = Get.find<SplashController>();
int locationUpdatesCount = 0;
Color? compatibilityColor(double compatibilityPercentage) {
  Color? _returnColor;
  try {
    if (compatibilityPercentage >= 0 && compatibilityPercentage < 20) {
      _returnColor = const Color(0xFFFF4E50);
    } else if (compatibilityPercentage >= 20 && compatibilityPercentage < 40) {
      _returnColor = const Color(0xFFFFA710);
    } else if (compatibilityPercentage >= 40 && compatibilityPercentage < 50) {
      _returnColor = const Color(0xFFED7D31);
    } else if (compatibilityPercentage >= 50 && compatibilityPercentage < 60) {
      _returnColor = const Color(0xFF667DF4);
    } else if (compatibilityPercentage >= 60 && compatibilityPercentage < 70) {
      _returnColor = const Color(0xFF19D4CA);
    } else if (compatibilityPercentage >= 70 && compatibilityPercentage < 80) {
      _returnColor = const Color(0xFF00CFEB);
    } else if (compatibilityPercentage >= 80 && compatibilityPercentage <= 100) {
      _returnColor = const Color(0xFF81B42D);
    }
    return _returnColor;
  } catch (e) {
    print("Exception - base.dart - compatibilityColor():" + e.toString());
    return const Color(0xFFFF4E50);
  }
}

// String productId = "premium_1";
// String productId = "bhavin_test_iap";
// String productId = Platform.isIOS ? "premium_1" : "premium_1_month";
String productId = Platform.isIOS ? "com.onne.ai" : "com.onneai.app";
int getPageIndex(page) {
  return Get.find<BottomNavController>().getPages().indexWhere((element) => element.runtimeType == page);
}

Widget getDefaultUserImage() {
  if (splashController.assetData.defaultProfileImage != null &&
      splashController.assetData.defaultProfileImage != "" &&
      splashController.assetData.defaultProfileImage!.contains("https")) {
    return Image.network(splashController.assetData.defaultProfileImage!);
  } else {
    return Image.asset("assets/images/ic_profile@3x.png");
  }
}

getCommonGradientText(String text, TextStyle style) {
  if (theme.availableColors
      .where((element) => element['colorName'] == colorController.selectedColor)
      .first['gradientColors']
      .isNotEmpty) {
    return GradientText(
      text,
      style: style,
      gradientType: GradientType.linear,
      gradientDirection: GradientDirection.ttb,
      radius: .4,
      colors: [
        Color(0xFFF78361),
        Color(0xFFF54B64),
      ],
    );
    // Text(
    //   'dart:ui d74',
    //   style: TextStyle(fontSize: 25, fontStyle: FontStyle.normal, fontWeight: FontWeight.bold, foreground: Paint()..shader = ui.Gradient.linear(Offset(0, 73), Offset(411, 0), [Colors.yellow, Colors.red])),
    // );
  } else {
    return Text(
      text,
      style: style,
    );
  }
}

getCommonGradient() {
  if (theme.availableColors
      .where((element) => element['colorName'] == colorController.selectedColor)
      .first['gradientColors']
      .isNotEmpty) {
    return LinearGradient(
        // begin: Alignment.topRight,
        // end: Alignment(-0.55, 1),
        begin: Alignment(1.0, -0.3), // This both are accoring to the figma
        end: Alignment(-1.0, 1.0),
        stops: [0.1621, 1.0],
        // begin: Alignment.topRight, // Adjusted based on the degree
        // end: Alignment.bottomLeft,
        // begin: Alignment(0.2, -0.9), // Converts the angle to a begin point
        // end: Alignment(-0.1, 0.8),

        colors: theme.availableColors
            .where((element) => element['colorName'] == colorController.selectedColor)
            .first['gradientColors']);
  } else {
    return null;
  }
}

double _toRadians(double degree) {
  return degree * (pi / 180);
}

double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
  const double R = 6371; // Radius of the Earth in kilometers

  double dLat = _toRadians(lat2 - lat1);
  double dLon = _toRadians(lon2 - lon1);

  double a =
      sin(dLat / 2) * sin(dLat / 2) + cos(_toRadians(lat1)) * cos(_toRadians(lat2)) * sin(dLon / 2) * sin(dLon / 2);

  double c = 2 * atan2(sqrt(a), sqrt(1 - a));

  return double.parse((R * c).toStringAsFixed(2)); // Distance in kilometers
}

getCommonGradientForTextformfield() {
  if (theme.availableColors
      .where((element) => element['colorName'] == colorController.selectedColor)
      .first['gradientColors']
      .isNotEmpty) {
    return LinearGradient(
        // begin: Alignment.topRight,
        // end: Alignment(-0.55, 1),
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: [0.1621, 1.0003],
        transform: GradientRotation(221.7 * (3.141592653589793 / 180.0)),
        // begin: Alignment.topRight, // Adjusted based on the degree
        // end: Alignment.bottomLeft,
        // begin: Alignment(0.2, -0.9), // Converts the angle to a begin point
        // end: Alignment(-0.1, 0.8),

        colors: theme.availableColors
            .where((element) => element['colorName'] == colorController.selectedColor)
            .first['gradientColors']);
  } else {
    return null;
  }
}

dynamic generalPayload;
// String googleAPIKey = "AIzaSyDEKhKKZ3AjjBPEWh3XJyiOmbckQvdWx5A";// another project's working key`
// String googleAPIKey = Platform.isIOS ? "AIzaSyDLwZ1OluBkoDcyjUO_U9ZhJ84jbeshMeM" : "AIzaSyDk012niYFzCj2A1FFhLST1e_2Fxbb7W1U";
String googleAPIKey = "AIzaSyDk012niYFzCj2A1FFhLST1e_2Fxbb7W1U";
String getDateFormat(DateTimeModel date) {
  String year = date.year.toString();
  // year = year.split("20")[1];
  String monthName = DateFormat('MMM').format(DateTime(date.year!, date.month!, date.day!));
  return "$monthName ${date.day}, $year";
}

/// Format date based on device locale and region
/// Format: Month Day, Year (e.g., June 14, 1990)
String formatDateByLocale(DateTime date, BuildContext context) {
  try {
    // Get the actual locale from the Flutter context
    Locale locale = Localizations.localeOf(context);

    print("Detected locale: ${locale.languageCode}_${locale.countryCode}");

    // Use format: Month Day, Year (e.g., June 14, 1990)
    // This format is clear and works well for all locales
    return DateFormat('MMMM d, yyyy').format(date);
  } catch (e) {
    print("Error formatting date by locale: $e");
    // Fallback to same format
    return DateFormat('MMMM d, yyyy').format(date);
  }
}

double commonPadding = 25;
Future<File> imageService(ImageSource imageSource) async {
  File? imageFile;
  try {
    final ImagePicker picker = ImagePicker();
    XFile? selectedImage = await picker.pickImage(source: imageSource);
    if (selectedImage != null) {
      imageFile = File(selectedImage.path);
    }
    imageFile;
  } catch (e) {
    print("Exception - businessRule.dart - _openGallery() ${e.toString()}");
  }
  return imageFile!;
}

// Future<String> openCamera(bool isProfile) async {
//   try {
//     PermissionStatus permissionStatus = await Permission.camera.status;
//     File croppedFile;
//     String base64Image;
//     Uint8List byteData;
//     if (permissionStatus.isPermanentlyDenied || permissionStatus.isDenied) {
//       isAppOperation = true;
//       permissionStatus = await Permission.camera.request();
//     }
//     global.isAppOperation = true;
//     File _tSelectedImage = await imageService();

//     if (_selectedImage != null) {
//       if (isProfile) {
//         croppedFile = await ImageCropper.cropImage(
//           sourcePath: _selectedImage.path,
//           aspectRatio: CropAspectRatio(ratioX: 1, ratioY: 1),
//           cropStyle: CropStyle.circle,
//           androidUiSettings: AndroidUiSettings(
//             initAspectRatio: CropAspectRatioPreset.ratio4x3,
//             backgroundColor: Colors.grey,
//             toolbarColor: Colors.grey[100],
//             // toolbarWidgetColor: Color(0xFF00A3A8),
//             // activeControlsWidgetColor: Color(0xFF00A3A8),
//             // cropFrameColor: Color(0xFF00A3A8),
//             lockAspectRatio: true,
//           ),
//         );
//         byteData = croppedFile.readAsBytesSync();
//         base64Image = base64Encode(byteData);
//       } else {
//         byteData = _selectedImage.readAsBytesSync();
//         base64Image = base64Encode(byteData);
//       }
//       return base64Image;
//     }
//   } catch (e) {
//     print("Exception - businessRule.dart - _openCamera():" + e.toString());
//   }
//   return null;
// }

Future<bool> getCameraPermission() async {
  try {
    PermissionStatus status = await Permission.camera.status;
    if (status != PermissionStatus.granted) {
      status = await Permission.camera.request();
    }

    return (status == PermissionStatus.granted);
  } catch (e) {
    print('Exception - br.getCameraPermission(): $e');
    return false;
  }
}

Uint8List? image;
Future<Uint8List?> prepareImage(int callingId) async {
  try {
    Get.back();
    await getCameraPermission();
    File imageFile = await imageService((callingId == 1) ? ImageSource.gallery : ImageSource.camera);
    Uint8List imageBytes = await imageFile.readAsBytes();
    // ignore: unnecessary_null_comparison
    // double? size = (imageFile.lengthSync() / 1024);
    // print("Image size before compressed and cropped : ${size.toString()}");
    if (imageFile != null) {
      // Step 2: Display the cropping UI
      // Uint8List? croppedImage = await showDialog(
      //   context: Get.context!,
      //   builder: (BuildContext context) {
      //     return ImageCropperDialog(imageBytes: imageBytes);
      //   },
      // );
      final croppedImage = await Navigator.push(
        Get.context!,
        MaterialPageRoute(
          builder: (context) => FullScreenImageCropper(imageBytes: imageBytes),
        ),
      );
      if (croppedImage != null) {
        // double sizeInKB = croppedImage.lengthInBytes / 1024;
        // print("Image size after cropping: ${sizeInKB.toString()} KB");
        return croppedImage;
      } else {
        return null;
      }
      // CroppedFile? croppedFile = await ImageCropper().cropImage(
      //   sourcePath: imageFile.path,
      //   // aspectRatioPresets: [CropAspectRatioPreset.square],
      //   aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      //   compressQuality: 70,
      //   uiSettings: [
      //     AndroidUiSettings(
      //       toolbarTitle: 'Crop Image',
      //       toolbarColor: Get.theme.primaryColor,
      //       toolbarWidgetColor: Colors.white,
      //       initAspectRatio: CropAspectRatioPreset.original,
      //       lockAspectRatio: false,
      //     ),
      //     IOSUiSettings(
      //       title: 'Crop Image',
      //     ),
      //     WebUiSettings(
      //       context: Get.context!,
      //     ),
      //   ],
      // );

      // if (croppedFile != null) {
      //   image = await croppedFile.readAsBytes();
      //   double? size = (image!.lengthInBytes / 1024);
      //   print("Image size after compressed and cropped : ${size.toString()}");
      //   return image;

      //   // sendDataInChunks(image!);
      // } else {
      //   return null;
      // }

      // if (imageFile != null) {
      //   // Step 1: Create a cropped sample of the original image
      //   final sample = await ImageCrop.sampleImage(
      //     file: imageFile,
      //     preferredSize: 512, // Adjust for performance
      //   );

      //   // Step 2: Define cropping area and crop the image
      //   final cropKey = GlobalKey<CropState>();
      //   final CropState? cropState = cropKey.currentState;

      //   if (cropState != null) {
      //     final Rect? cropArea = cropState.area;
      //     if (cropArea != null) {
      //       final croppedFile = await ImageCrop.cropImage(
      //         file: sample,
      //         area: cropArea,
      //       );

      //       // Step 3: Process cropped file
      //       if (croppedFile != null) {
      //         final imageBytes = await croppedFile.readAsBytes();
      //         final double? size = imageBytes.lengthInBytes / 1024; // Size in KB
      //         print("Image size after compressed and cropped: ${size.toString()}");

      //         return imageBytes; // Return the processed image bytes
      //       }
      //     }
      //   }
      // }

      // final croppedBytes = await controller.crop();
      // Uint8List data;
      // data = await NativeImageCropper.cropRect(
      //   bytes: await imageFile.readAsBytes(),
      //   x: 0,
      //   y: 0,
      //   width: 500,
      //   height: 500,
      // );
    }
    return null;
  } catch (e) {
    print("Exception - add_product_controller.dart - prepareImage():$e");
    return null;
  }
}

Future<Map<String, dynamic>> loadCredentials() async {
  String credentialsPath = 'assets/credentials/firebase-service-account.json';
  String content = await rootBundle.loadString(credentialsPath);
  return json.decode(content);
}

CurrentUser? user;
SharedPreferences? sp;
String resetPasswordToken = "";
saveUser(CurrentUser user) async {
  try {
    sp = await SharedPreferences.getInstance();
    await sp!.setString('currentUser', json.encode(user.toJson()));
    // Mirror the access token to Keychain / Android Keystore so that
    // `getApiHeaders` can read it without pulling the PII-heavy `currentUser`
    // blob out of SharedPreferences.
    if (user.accessToken != null && user.accessToken!.isNotEmpty) {
      await SecureTokenStorage.setAccessToken(user.accessToken);
    }
    // await analytics.setUserId(id: user.email);
  } catch (e) {
    print("Exception - global.dart - saveUser():$e");
  }
}

bool isProfilePrivate(int userId, bool isPrivate) {
  if (userId != user!.userId && isPrivate) {
    return true;
  } else {
    return false;
  }
}

rememberEmail(String email) async {
  try {
    sp = await SharedPreferences.getInstance();
    await sp!.setString('email', email);
    // await analytics.setUserId(id: user.email);
  } catch (e) {
    print("Exception - global.dart - rememberEmail():$e");
  }
}

exitAppConfirmationDialog() {
  return showDialog(
    context: Get.context!,
    builder: (context) {
      return CommonDialog(
        subTitleText: "Are you sure want to exit from the app?",
        titleText: "Exit App",
        primaryButtonText: "Exit App",
        secondaryButtonText: "Cancel",
        voidCallbackForPrimaryButton: () {
          exit(0);
        },
        voidCallbackForSecondayButton: () {
          Get.back();
        },
        primaryButtonBgColor: Colors.red,
      );
    },
  );
}

// Helper method to dismiss tutorial/showcase
dismissTutorial() {
  try {
    if (Get.context != null) {
      ShowCaseWidget.of(Get.context!).dismiss();
    }
  } catch (e) {
    print("Error dismissing tutorial: $e");
  }
}

showSnackBar(Widget textContent, bool isSuccess, {int? bottomMargine}) {
  return ScaffoldMessenger.of(Get.context!).showSnackBar(SnackBar(
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15.0), // Adjust the radius as needed
    ),
    padding: EdgeInsets.all(10),
    content: Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
          gradient: getCommonGradient(),
          color: Theme.of(Get.context!).primaryColor,
          borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white,
            child: Center(
                child: isSuccess == true
                    ? CommonShaderMaskIcon(
                        hasFocus: true,
                        child: Icon(
                          FontAwesomeIcons.check,
                          size: 15,
                          color: Colors.white,
                        ))
                    // : CommonShaderMaskIcon(
                    //     hasFocus: true,
                    //     child: Icon(
                    //       FontAwesomeIcons.circleExclamation,
                    //       size: 18,
                    //       color: Colors.white,
                    //     ))
                    : CommonShaderMaskIcon(
                        hasFocus: true,
                        child: Image.asset(
                          "assets/images/Untitled_design__6_-removebg-preview.png",
                          height: 25,
                        ),
                      )),
          ),
          Expanded(
              child: Padding(
            padding: const EdgeInsets.only(left: 10),
            child: textContent,
          ))
        ],
      ),
    ),
    // backgroundColor: Color(0xFF2B6770),
    backgroundColor: Colors.transparent,
    margin: EdgeInsets.only(bottom: bottomMargine != null ? 35 : 15, left: 15, right: 15),
    behavior: SnackBarBehavior.floating,
  ));
}

toast(String message, {double? bottomPadding}) {
  try {
    return BotToast.showCustomText(
      toastBuilder: (_) => Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: 50,
          // padding: EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: Theme.of(Get.context!).primaryColor, borderRadius: BorderRadius.all(Radius.circular(50))),
          margin: EdgeInsets.only(left: 20, right: 20, bottom: bottomPadding ?? 150),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Text(message),
            ),
          ),
        ),
      ),
    );
  } catch (e) {
    print("Exception - base.dart - toast():" + e.toString());
  }
}

String? fcmToken;

CancelFunc? _cancelFunc;
showOnlyLoaderDialog(context) {
  // Prevent multiple loaders from stacking
  if (_cancelFunc != null) {
    hideLoader();
  }

  // Check if context is valid before showing loader
  if (context == null) {
    print("Warning: Attempted to show loader with null context");
    return;
  }

  // return showDialog(
  //   context: Get.context!,
  //   barrierDismissible: false,
  //   builder: (BuildContext context) {
  //     return const Dialog(
  //       elevation: 0,
  //       backgroundColor: Colors.transparent,
  //       child: Center(child: CircularProgressIndicator()

  //           //     LoadingAnimationWidget.discreteCircle(
  //           //   color: Theme.of(context).primaryColor,
  //           //   // leftDotColor: const Color(0xFF1A1A3F),
  //           //   // rightDotColor: const Color(0xFFEA3799),
  //           //   size: 40,
  //           // ),
  //           ),
  //     );
  //   },
  // );
  try {
    _cancelFunc = BotToast.showLoading(backButtonBehavior: BackButtonBehavior.close, onClose: () {});
  } catch (e) {
    print("Error showing loader: $e");
    _cancelFunc = null;
  }
}

void hideLoader() {
  try {
    if (_cancelFunc != null) {
      _cancelFunc!();
      _cancelFunc = null;
    }
  } catch (e) {
    print("Error hiding loader: $e");
    _cancelFunc = null;
  }
  // Get.back();
}

/// Dismisses the keyboard safely with proper timing
void dismissKeyboard([BuildContext? context]) {
  try {
    // Unfocus any active focus node
    FocusManager.instance.primaryFocus?.unfocus();

    // If context is provided, also unfocus the scope
    if (context != null) {
      FocusScope.of(context).unfocus();
    }

    // Hide keyboard using system method
    SystemChannels.textInput.invokeMethod('TextInput.hide');
  } catch (e) {
    print("Error dismissing keyboard: $e");
  }
}

/// Shows the subscription details dialog using CommonDialog2
void showSubscriptionDetailsDialog(BuildContext context) {
  final InAppPurchaseController purchaseController = Get.find<InAppPurchaseController>();

  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) {
      return CommonDialog2(
        secondaryPadding: EdgeInsets.only(left: 15, right: 15, bottom: 15),
        titleText: "Subscription Details",
        subTitleText: "Your current premium subscription information",
        primaryButtonText: "Manage Subscription",
        secondaryButtonText: "Close",
        voidCallbackForPrimaryButton: () async {
          Get.back();
          _openSubscriptionManagement();
        },
        voidCallbackForSecondayButton: () {
          Get.back();
        },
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
        secondaryWidget: _buildSubscriptionDetailsContent(context, purchaseController),
      );
    },
  );
}

/// Builds the subscription details content widget
Widget _buildSubscriptionDetailsContent(BuildContext context, InAppPurchaseController controller) {
  return Column(
    children: [
      // Subscription Status
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Premium Active",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    "You have unlimited access to all features",
                    style: TextStyle(
                      color: colorController.isDarkMode == true ? Colors.white70 : Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      const SizedBox(height: 20),

      // Subscription Details
      _buildDetailRow(
        context,
        "Plan",
        "Unlimited Monthly",
        Icons.star,
      ),
      const SizedBox(height: 12),
      _buildDetailRow(
        context,
        "Price",
        "\$2.99/month",
        Icons.attach_money,
      ),
      const SizedBox(height: 12),
      _buildDetailRow(
        context,
        "Next Billing",
        _getNextBillingDate(controller),
        Icons.calendar_today,
      ),
      const SizedBox(height: 12),
      _buildDetailRow(
        context,
        "Auto-Renewal",
        _getAutoRenewalStatus(controller),
        Icons.refresh,
      ),
    ],
  );
}

/// Builds a detail row widget
Widget _buildDetailRow(BuildContext context, String label, String value, IconData icon) {
  return Row(
    children: [
      Icon(
        icon,
        size: 20,
        color: colorController.isDarkMode == true ? Colors.white70 : Colors.black54,
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: colorController.isDarkMode == true ? Colors.white : Colors.black,
                fontSize: 14,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: colorController.isDarkMode == true ? Colors.white : Colors.black,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Gets the next billing date from subscription data
String _getNextBillingDate(InAppPurchaseController controller) {
  try {
    DateTime? expiryDate;

    if (Platform.isIOS) {
      if (controller.inappPurchaseResponse?.latestReceiptInfo != null &&
          controller.inappPurchaseResponse!.latestReceiptInfo!.isNotEmpty) {
        expiryDate = controller.inappPurchaseResponse!.latestReceiptInfo![0].expiryDate;
      }
    } else if (Platform.isAndroid) {
      if (controller.inAppPurchaseResponse?.expiryDateTime != null) {
        expiryDate = controller.inAppPurchaseResponse!.expiryDateTime;
      }
    }

    if (expiryDate != null) {
      return DateFormat('MMM dd, yyyy').format(expiryDate);
    }

    DateTime nextMonth = DateTime.now().add(Duration(days: 30));
    return DateFormat('MMM dd, yyyy').format(nextMonth);
  } catch (e) {
    print("Error getting next billing date: $e");
    DateTime nextMonth = DateTime.now().add(Duration(days: 30));
    return DateFormat('MMM dd, yyyy').format(nextMonth);
  }
}

/// Gets the auto renewal status from subscription data
String _getAutoRenewalStatus(InAppPurchaseController controller) {
  try {
    if (Platform.isIOS) {
      if (controller.inappPurchaseResponse?.pendingRenewalInfo != null &&
          controller.inappPurchaseResponse!.pendingRenewalInfo!.isNotEmpty) {
        String autoRenewStatus = controller.inappPurchaseResponse!.pendingRenewalInfo![0].autoRenewStatus ?? "0";
        return autoRenewStatus == "1" ? "Enabled" : "Disabled";
      }
    } else if (Platform.isAndroid) {
      if (controller.inAppPurchaseResponse?.autoRenewing != null) {
        return controller.inAppPurchaseResponse!.autoRenewing! ? "Enabled" : "Disabled";
      }
    }

    return "Enabled"; // Default for active subscriptions
  } catch (e) {
    print("Error getting auto renewal status: $e");
    return "Enabled";
  }
}

/// Opens the platform-specific subscription management
void _openSubscriptionManagement() async {
  try {
    String url;

    if (Platform.isIOS) {
      url = "https://apps.apple.com/account/subscriptions";
    } else if (Platform.isAndroid) {
      url = "https://play.google.com/store/account/subscriptions";
    } else {
      showSnackBar(
        Text("Subscription management not available on this platform"),
        false,
      );
      return;
    }

    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      showSnackBar(
        Text("Could not open subscription management"),
        false,
      );
    }
  } catch (e) {
    print("Error opening subscription management: $e");
    showSnackBar(
      Text("Error opening subscription management"),
      false,
    );
  }
}

// ---------------------------------------------------------------------------
// SECURITY: Apple IAP "shared secret".
//
// This value is used by the App Store receipt-verification endpoint at
// `buy.itunes.apple.com/verifyReceipt`. Apple explicitly says NOT to keep
// this on the client because anyone who extracts the binary can forge
// receipts. Receipt verification belongs on the server.
//
// Until the server-side verification endpoint ships, read the secret from a
// compile-time `--dart-define=APPLE_SHARED_SECRET=...` instead of shipping
// it in source. A committed value in git history must also be rotated.
// ---------------------------------------------------------------------------
const String _kAppleSharedSecret = String.fromEnvironment(
  'APPLE_SHARED_SECRET',
  defaultValue: '',
);
String appleSecret = _kAppleSharedSecret;

final DateFormat formatterOnlyDate2 = DateFormat('MMM d,yyyy', 'en_US');

String chatBaseUrl = "https://onnichatserverstage.azurewebsites.net/";

Future<Map<String, String>> getApiHeaders(bool authorizationRequired) async {
  Map<String, String> apiHeader = <String, String>{};
  Map<String, dynamic> deviceData = {};
  sp = await SharedPreferences.getInstance();
  // Do NOT log the full `currentUser` JSON — it includes the bearer token.
  if (Firebase.apps.isEmpty) {
    // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  }
  print("${GetPlatform.isAndroid}");
  bool hasToken = sp!.containsKey("fcm_token");
  if (!hasToken) {
    // await FirebaseMessaging.instance.getToken().then((token) {
    //   sp!.setString("fcm_token", token!);
    //   sp!.setString("fcm_token_time", DateTime.now().toIso8601String());
    //   print("======== Get token from getToken() " + token!);
    //   fcmToken = token;
    //   print('Generated token: $token'); // Log for debugging
    // }).catchError((error) {
    //   print('Error getting token: $error');
    // });
  } else {
    fcmToken = sp!.getString("fcm_token");
    print("======== Get token from share preference " + fcmToken.toString());
  }
  if (Platform.isIOS) {
    String? apnToken = await FirebaseMessaging.instance.getToken();
    print("apntoken : " + apnToken.toString());
  }
  // if (kIsWeb) {
  //   WebBrowserInfo webBrowserInfo = await deviceInfo.webBrowserInfo;
  //   deviceData = {
  //     "deviceModel": webBrowserInfo.platform,
  //     "deviceManufacturer": webBrowserInfo.product,
  //     "deviceId": webBrowserInfo.vendor,
  //     "fcmToken": fcmToken,
  //     "AppName": "onne",
  //     "devicePlatform": "WEB",
  //   };
  // } else {
  if (Platform.isAndroid) {
    // print("deviceInfo : " + deviceInfo.androidInfo.toString());
    // androidInfo ??= await deviceInfo.androidInfo;

    // print("androidInfo.model : " + androidInfo.toString());
    // deviceData = {
    //   "deviceModel": androidInfo.model,
    //   "deviceManufacturer": androidInfo.manufacturer,
    //   "deviceId": androidInfo.id,
    //   "fcmToken": fcmToken ?? "",
    //   "version": androidInfo.version.release,
    //   "devicePlatform": "Android",
    //   // "AppName": "NatOfferCustomer"
    //   "AppName": "onne",
    // };
    deviceData = {
      "fcmToken": fcmToken ?? "",
    };
  } else if (Platform.isIOS) {
    // iosInfo ??= await deviceInfo.iosInfo;
    // deviceData = {
    //   "deviceModel": iosInfo.model,
    //   "deviceManufacturer": "Apple",
    //   "deviceId": iosInfo.identifierForVendor,
    //   "fcmToken": fcmToken,
    //   // "AppName": "NatOfferCustomer",
    //   "AppName": "onne",
    //   "version": iosInfo.systemVersion,
    //   "devicePlatform": "IOS",
    //   // "playerId": status.userId.toString()
    // };
    deviceData = {
      "fcmToken": fcmToken ?? "",
    };
  }
  if (authorizationRequired) {
    sp = await SharedPreferences.getInstance();
    // Prefer the Keychain / Android Keystore copy; fall back to the legacy
    // SharedPreferences `currentUser` JSON for sessions that were created
    // before the secure-storage migration and opportunistically upgrade them.
    String? token = await SecureTokenStorage.getAccessToken();
    if ((token == null || token.isEmpty) && sp!.getString("currentUser") != null) {
      try {
        final CurrentUser currentUser = CurrentUser.fromJson(
          json.decode(sp!.getString("currentUser")!),
        );
        token = currentUser.accessToken;
        if (token != null && token.isNotEmpty) {
          await SecureTokenStorage.setAccessToken(token);
        }
      } catch (e) {
        // Corrupted `currentUser` entry — treat as logged out.
      }
    }
    if (token != null && token.isNotEmpty) {
      apiHeader.addAll({"Authorization": "Bearer $token"});
    } else {
      apiHeader.addAll({"Authorization": "onne"});
    }
  } else {
    // apiHeader.addAll({"Authorization": sessionToken + "|" + "userApp"});
    apiHeader.addAll({"Authorization": "onne"});
  }
  //fcmToken = await FirebaseMessaging.instance.getToken();
  apiHeader.addAll({"Content-Type": "application/json"});
  apiHeader.addAll({"Accept": "application/json"});
  // Do NOT log `apiHeader` — it contains the bearer token.
  return apiHeader;
}

Future<bool> checkBody() async {
  bool result;
  return true;
  // try {
  //   await networkController.initConnectivity();
  //   if (networkController.connectionStatus.value != 0) {
  //     result = true;
  //   } else {
  //     hideLoader();
  //     print(networkController.connectionStatus.value);
  //     showSnackBar(Text("No internet connection"), false);
  //     result = false;
  //   }

  //   return result;
  // } catch (e) {
  //   print("Exception - checkBodyController - checkBody():$e");
  //   return false;
  // }
}

Future<bool> checkBody2() async {
  bool result;
  try {
    await networkController.initConnectivity();
    if (networkController.connectionStatus.value != 0) {
      result = true;
    } else {
      hideLoader();
      print(networkController.connectionStatus.value);
      showSnackBar(Text("No internet connection"), false);
      result = false;
    }

    return result;
  } catch (e) {
    print("Exception - checkBodyController - checkBody():$e");
    return false;
  }
}

// Check if a user is blocked by the current user
Future<bool> isUserBlocked(int userId) async {
  try {
    // Check if user is logged in
    if (user == null || user!.userId == null) {
      return false;
    }

    // Get APIHelper instance
    APIHelper apiHelper = APIHelper();

    // Get blocked users list from API
    var result = await apiHelper.getBlockedUsers(user!.userId!, 1, 1000);
    if (result.errorId == 0 && result.data != null) {
      List<dynamic> blockedUsers = result.data;
      return blockedUsers.any((blockedUser) => blockedUser['blockedContactFk'] == userId);
    }
    return false;
  } catch (e) {
    print("Exception - global.dart - isUserBlocked(): $e");
    return false;
  }
}
