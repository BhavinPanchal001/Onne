import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;

class CommonCurve extends StatelessWidget {
  final EdgeInsetsGeometry? padding;
  final Widget? appbarWidget;
  final Widget? child;
  final bool? isForPrivacyPolicy;
  final double? height;
  const CommonCurve(
      {Key? key,
      this.padding,
      this.child,
      this.appbarWidget,
      this.height,
      this.isForPrivacyPolicy})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          // height: Platform.isIOS ? 130 : 120,
          height: height ?? 130,
          child: Stack(
            children: [
              Container(
                color: isForPrivacyPolicy != null
                    ? Colors.white
                    : Theme.of(context).primaryColorLight,
              ),
              Container(
                  // padding: EdgeInsets.only(top: Platform.isIOS ? 20 : 10),
                  padding: EdgeInsets.only(top: 20),
                  decoration: BoxDecoration(
                    color: theme.secondaryBlueColor,
                    borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(60)),
                  ),
                  child: appbarWidget),
            ],
          ),
        ),
        Expanded(
            child: Stack(
          children: [
            Container(
              color: theme.secondaryBlueColor,
            ),
            Container(
                decoration: BoxDecoration(
                  color: isForPrivacyPolicy != null
                      ? Colors.white
                      : Theme.of(context).primaryColorLight,
                  borderRadius:
                      const BorderRadius.only(topLeft: Radius.circular(80)),
                ),
                child: child),
          ],
        ))
      ],
    );
  }
}
