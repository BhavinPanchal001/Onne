//flutter
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/theme/native_theme.dart' as theme;

class PrimaryButton extends StatelessWidget {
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
  final double? height;
  final bool? isDisable;
  PrimaryButton({
    Key? key,
    this.text,
    this.gradient,
    this.backgroundColor,
    this.height,
    this.voidCallback,
    this.isDisable,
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
              color: backgroundColor ?? Theme.of(context).primaryColor,
              borderRadius: BorderRadius.circular(50),
              gradient:
                  (backgroundColor == null || backgroundColor != Colors.red)
                      ? global.getCommonGradient()
                      : null,
            ),

            height: height ?? 55,
            width: width,
            // width: MediaQuery.of(context).size.width,
            child: Stack(
              children: [
                Center(
                  child: TextButton(
                      // style: Theme.of(context).textButtonTheme.style,
                      // style: ButtonStyle(
                      //   // padding: WidgetStatePropertyAll(EdgeInsets.only(left: 15, right: 50)),
                      //   backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
                      //   splashFactory: InkRipple.splashFactory,
                      //   // backgroundColor: MaterialStateProperty.all(
                      //   //   Theme.of(context).primaryColor,
                      //   // ),
                      //   foregroundColor: MaterialStateProperty.all(Colors.white),
                      //   shape: MaterialStateProperty.all(RoundedRectangleBorder(
                      //     borderRadius: borderRadius ?? BorderRadius.circular(10),
                      //   )),
                      //   textStyle: WidgetStateProperty.all(Theme.of(context).primaryTextTheme.displayMedium),
                      // ),
                      onPressed: voidCallback,
                      child: Text(
                        '$text',
                      )),
                ),
                isDisable ?? false
                    ? Container(
                        decoration: BoxDecoration(
                          color: colorController.isDarkMode!
                              ? Colors.black.withOpacity(0.3)
                              : Colors.white.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(50),
                        ),
                      )
                    : const SizedBox()
              ],
            ),
          ),
        );
      },
    );
  }
}
