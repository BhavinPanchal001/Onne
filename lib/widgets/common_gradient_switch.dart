import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/theme/native_theme.dart' as theme;

class CommonGradientSwitch extends StatelessWidget {
  final Widget? child;
  bool? isEnable = false;
  final Function(bool val) voidCallback;

  CommonGradientSwitch({super.key, this.child, this.isEnable, required this.voidCallback});

  ColorController colorController = Get.find<ColorController>();
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // meetController.isCurrentLocationEnabled == true
        //     ?
        Container(
          width: 55, // Adjust size accordingly
          height: 32,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: isEnable == true
                ? LinearGradient(
                    colors: theme.availableColors.where((element) => element['colorName'] == colorController.selectedColor).first['gradientColors'].isNotEmpty ? theme.availableColors.where((element) => element['colorName'] == colorController.selectedColor).first['gradientColors'] : [theme.availableColors.where((element) => element['colorName'] == colorController.selectedColor).first['colorCode'], theme.availableColors.where((element) => element['colorName'] == colorController.selectedColor).first['colorCode']],
                    // : [const Color(0xFF8A8D90), const Color(0xFF8A8D90)],
                    begin: Alignment(1.0, -0.3), // This both are accoring to the figma
                    end: Alignment(-1.0, 1.0),
                    stops: [0.1621, 1.0],
                  )
                : null,
            color: theme.getCommonGreyBGColor(),
          ),
        ),
        // : Container(
        //     width: 55, // Adjust size accordingly
        //     height: 32,
        //     decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: theme.getCommonGreyBGColor()),
        //   ),
        Container(
            child: CupertinoSwitch(
          thumbColor: colorController.isDarkMode! ? theme.secondaryBlueColor : null,
          value: isEnable ?? false,
          onChanged: voidCallback,
          activeColor: Colors.transparent,
          trackColor: Colors.transparent,
        )),
      ],
    );
  }
}
