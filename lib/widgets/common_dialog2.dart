//flutter
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;

class CommonDialog2 extends StatelessWidget {
  final String? titleText;
  final String? subTitleText;
  final double? textSize;
  final VoidCallback? voidCallbackForPrimaryButton;
  final VoidCallback? voidCallbackForSecondayButton;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? margine;
  final EdgeInsetsGeometry? padding;
  final String? primaryButtonText;
  final String? secondaryButtonText;
  final Color? primaryButtonBgColor;
  final Widget? secondaryWidget;
  final Widget? closeButton;
  final EdgeInsets? secondaryPadding;
  final double? width;
  const CommonDialog2(
      {Key? key,
      required this.titleText,
      required this.subTitleText,
      required this.primaryButtonText,
      required this.secondaryButtonText,
      this.voidCallbackForPrimaryButton,
      this.voidCallbackForSecondayButton,
      this.primaryButtonBgColor,
      this.secondaryPadding,
      this.padding,
      this.width,
      this.secondaryWidget,
      this.textSize,
      this.borderRadius,
      this.margine,
      this.closeButton})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      child: AlertDialog(
        // shape: RoundedRectangleBorder(
        //   borderRadius: BorderRadius.all(Radius.circular(30.0)),
        // ),
        // actionsPadding: EdgeInsets.zero,
        contentPadding: EdgeInsets.only(bottom: 20, left: 0, right: 0),
        insetPadding: secondaryPadding,
        backgroundColor: colorController.isDarkMode! ? Theme.of(context).primaryColorLight : Color(0xFFFAFAFA),
        actions: [
          voidCallbackForPrimaryButton == null
              ? const SizedBox()
              : Padding(
                  padding: const EdgeInsets.only(right: 20, left: 20),
                  child: PrimaryButton(
                    width: Get.width,
                    text: primaryButtonText,
                    backgroundColor: primaryButtonBgColor ?? Theme.of(context).primaryColor,
                    voidCallback: voidCallbackForPrimaryButton,
                  ),
                ),
          secondaryButtonText != "" && voidCallbackForSecondayButton != null
              ? Padding(
                  padding: EdgeInsets.only(top: 25, bottom: 25, left: 20, right: 20),
                  child: GestureDetector(
                    onTap: voidCallbackForSecondayButton,
                    child: Center(
                      child: Text(
                        secondaryButtonText!,
                        style: TextStyle(
                            color: colorController.isDarkMode! ? Colors.white : theme.secondaryBlueColor,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                )
              : const SizedBox(
                  height: 25,
                )
        ],
        content: Container(
          // width: width ?? Get.width,\
          decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(15))),
          margin: const EdgeInsets.only(left: 20, right: 20, top: 40),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            titleText!, //   "Clear chat history",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: colorController.isDarkMode! ? Colors.white : theme.secondaryBlueColor,
                            ),
                          ),
                          Container(
                            // color: Colors.red,
                            constraints: BoxConstraints(maxWidth: Get.width * 0.6),
                            margin: const EdgeInsets.only(top: 05),
                            child: Text(
                              subTitleText!, //  "Are you sure want to delete chat history?",
                              style: TextStyle(
                                fontSize: 13,
                                color: colorController.isDarkMode! ? Colors.white : theme.secondaryBlueColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 25),
                      child: closeButton ?? const SizedBox(),
                    )
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: secondaryWidget ?? const SizedBox(),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
