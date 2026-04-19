//flutter
import 'package:flutter/material.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/widgets/secondary_button.dart';

class PrimarySecondaryButton extends StatelessWidget {
  final String? primaryText;
  final String? secondaryText;
  final double? textSize;
  final VoidCallback? voidCallbackForPrimaryButton;
  final VoidCallback? voidCallbackForSecondaryButton;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? margine;
  final EdgeInsetsGeometry? padding;
  final Color? secondaryButtonBgColor;
  final Color? secondaryButtonTextColor;
  final double? width;
  const PrimarySecondaryButton({
    Key? key,
    this.secondaryText,
    this.voidCallbackForSecondaryButton,
    this.secondaryButtonTextColor,
    this.secondaryButtonBgColor,
    this.primaryText,
    this.voidCallbackForPrimaryButton,
    this.padding,
    this.width,
    this.textSize,
    this.borderRadius,
    this.margine,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              child:
                  // GestureDetector(
                  //   onTap: voidCallbackForSecondaryButton,
                  //   child: Container(
                  //     height: 55,
                  //     decoration: BoxDecoration(
                  //         borderRadius: BorderRadius.circular(50),
                  //         color: secondaryButtonBgColor ??
                  //             (
                  //                 // colorController.isDarkMode! ? Color(0xFF60607D) : Color(0xFFF3F3F5)
                  //                 colorController.getCommonGreyBGColor())),
                  //     child: Center(
                  //         child: Text(
                  //       '$secondaryText',
                  //       style: TextStyle(color: secondaryButtonTextColor ?? (colorController.isDarkMode! ? Colors.white : colorController.secondaryBlueColor), fontWeight: FontWeight.bold),
                  //     )),
                  //   ),
                  // ),
                  SecondaryButton(
            text: secondaryText,
            backgroundColor: secondaryButtonBgColor,
            voidCallback: voidCallbackForSecondaryButton,
            textColor: secondaryButtonTextColor,
          )),
          const SizedBox(
            width: 10,
          ),
          Expanded(
            child: PrimaryButton(
              voidCallback: voidCallbackForPrimaryButton,
              text: '$primaryText',
            ),
          ),
        ],
      ),
    );
  }
}
