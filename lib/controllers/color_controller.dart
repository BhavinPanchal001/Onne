//flutter
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/screens/login_screen.dart';
import 'package:onneai_app/utils/global.dart' as global;

class ColorController extends GetxController {
  // List<Map<String, dynamic>> availableColors = [
  //   {"colorName": "Green", "colorCode": Color(0xFF2CB9B0)},
  //   {"colorName": "Orange", "colorCode": Color(0xFFFE5E33)}
  // ];

  // Color secondaryBlueColor = Color(0xFF0C0D34);
  // Color secondaryLightBlackColor = Color(0xFF242548);
  // Color commonGreyColor = Color(0xFFD0D1D3);
  // Color primaryLightColor = Color(0xFFC9E9E7).withOpacity(0.5);

  // Color getCommonGreyBGColor() {
  //   return isDarkMode == true ? Color(0xFF35365B) : Color(0xFFF3F3F5);
  // }

  // Color getAppinioFirstBGColor() {
  //   return selectedColor == "Green" ? const Color(0xFFC9E9E7) : const Color(0xFFDEE8F7);
  // }

  // Color getAppinioSeconBGColor() {
  //   return selectedColor == "Green" ? const Color(0xFFA0D5D2) : const Color(0xFFC4D5EA);
  // }

  // Color getAppinioThirdBGColor() {
  //   return selectedColor == "Green" ? const Color(0xFF74BCB8) : const Color(0xFFB3C3DA);
  // }

  // Color getCommonPrimaryLightColor() {
  //   return isDarkMode == true ? Color(0xFFFAFAFA).withOpacity(0.08) : getCurrentAppColor().withOpacity(0.2);
  // }

  // Color getCurrentAppColor() {
  //   return availableColors.where((c) => c['colorName'] == selectedColor).first['colorCode'];
  // }

  bool? isDarkMode = true;

  String selectedColor = "Orange";
  @override
  void onInit() async {
    super.onInit();
  }
}
