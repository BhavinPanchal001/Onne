import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/theme/native_theme.dart' as theme;

class CommonShaderMaskIcon extends StatelessWidget {
  final bool? hasFocus;
  final Widget? child;

  CommonShaderMaskIcon({super.key, this.child, this.hasFocus});

  ColorController colorController = Get.find<ColorController>();
  @override
  Widget build(BuildContext context) {
    return ShaderMask(
        shaderCallback: (bounds) {
          return LinearGradient(
                  colors: hasFocus!
                      ? theme.availableColors.where((element) => element['colorName'] == colorController.selectedColor).first['gradientColors'].isNotEmpty
                          ? theme.availableColors.where((element) => element['colorName'] == colorController.selectedColor).first['gradientColors']
                          : [theme.availableColors.where((element) => element['colorName'] == colorController.selectedColor).first['colorCode'], theme.availableColors.where((element) => element['colorName'] == colorController.selectedColor).first['colorCode']]
                      : [const Color(0xFF8A8D90), const Color(0xFF8A8D90)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: [0.1621, 1.0003],
                  transform: GradientRotation(221.7 * (3.141592653589793 / 180.0)))
              .createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height));
        },
        child: child);
  }
}
