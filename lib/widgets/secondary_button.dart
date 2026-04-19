//flutter
// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;

class SecondaryButton extends StatelessWidget {
  ColorController colorController = Get.find<ColorController>();
  final String? text;
  final double? textSize;
  final Color? backgroundColor;
  final Gradient? gradient;
  final VoidCallback? voidCallback;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? margine;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final Color? textColor;
  SecondaryButton({
    Key? key,
    this.text,
    this.textColor,
    this.gradient,
    this.backgroundColor,
    this.voidCallback,
    this.padding,
    this.width,
    this.textSize,
    this.borderRadius,
    this.margine,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ColorController>(
      builder: (C) {
        return GestureDetector(
          onTap: voidCallback,
          child: Container(
            margin: margine,
            padding: padding,
            decoration: BoxDecoration(
              color: backgroundColor ?? (theme.getCommonGreyBGColor()),
              borderRadius: BorderRadius.circular(50),
            ),

            height: 55,
            width: width,
            // width: MediaQuery.of(context).size.width,
            child: TextButton(
                // style: ButtonStyle(
                //   backgroundColor: WidgetStatePropertyAll(Colors.transparent),
                //   splashFactory: InkRipple.splashFactory,
                //   // backgroundColor: MaterialStateProperty.all(
                //   //   Theme.of(context).primaryColor,
                //   // ),
                //   foregroundColor: WidgetStateProperty.all(Colors.white),
                //   shape: WidgetStateProperty.all(RoundedRectangleBorder(
                //     borderRadius: borderRadius ?? BorderRadius.circular(50),
                //   )),
                //   textStyle: WidgetStateProperty.all(TextStyle(fontSize: textSize ?? 16, fontWeight: FontWeight.w500)),
                // ),
                onPressed: voidCallback,
                child: Text(
                  '$text',
                  style: TextStyle(color: textColor ?? (colorController.isDarkMode! ? Colors.white : theme.secondaryBlueColor), fontWeight: FontWeight.bold),
                )),
          ),
        );
      },
    );
  }
}
