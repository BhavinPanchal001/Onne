// ignore_for_file: must_be_immutable, file_names

//Flutter
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gradient_borders/input_borders/gradient_outline_input_border.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:get/get.dart';

class CommonDropDown extends StatelessWidget {
  final String? hintText;
  final String? suffixText;
  final String? labelText;
  final String? prefixText;
  final String? counterText;
  final String? helperText;
  final String? initialValue;
  void Function(String val)? onFieldSubmitted;
  final Widget? suffixIcon;
  final Widget? suffix;
  final Widget? prefixIcon;
  final Widget? prefix;
  final bool? enabled;
  bool? obscureText = true;
  final bool? readOnly;
  final TextInputType? keyboardType;
  final FormFieldValidator<String>? validator;
  final TextEditingController? controller;
  final int? maxlength;
  void Function(String?)? onSaved;
  void Function(dynamic)? onChanged;
  void Function()? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final Color? fillColor;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final Function()? onEditingComplete;
  final bool? autoFocus;
  final TextCapitalization? textCapitalization;
  final int? maxLines;
  final Color? enableBorderColor;
  final Color? focusBorderColor;
  final EdgeInsets? contentPadding;
  final double? borderRadius;
  final double? height;
  final TextStyle? hintStyle;
  final List<dynamic>? suggestionList;
  final bool? hasFocusForGender;
  final dynamic selectedValue;
  final Widget? hint;

  CommonDropDown({
    Key? key,
    this.hint,
    this.hintText,
    this.focusNode,
    this.selectedValue,
    this.height,
    this.onFieldSubmitted,
    this.suggestionList,
    this.suffixText,
    this.textCapitalization,
    this.labelText,
    this.prefixText,
    this.hasFocusForGender,
    this.onEditingComplete,
    this.counterText,
    this.textInputAction,
    this.contentPadding,
    this.helperText,
    this.initialValue,
    this.suffixIcon,
    this.prefixIcon,
    this.borderRadius,
    this.enabled,
    this.obscureText,
    this.readOnly,
    this.keyboardType,
    this.prefix,
    this.validator,
    this.controller,
    this.maxlength,
    this.onSaved,
    this.onChanged,
    this.onTap,
    this.suffix,
    this.inputFormatters,
    this.fillColor,
    this.autoFocus,
    this.maxLines,
    this.focusBorderColor,
    this.enableBorderColor,
    this.hintStyle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField(
      padding: EdgeInsets.zero,
      style: TextStyle(color: Get.find<ColorController>().isDarkMode == false ? Color(0xFF151624) : Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
      // hint: Row(
      //   children: [
      //     Padding(
      //       padding: const EdgeInsets.only(left: 0, right: 15),
      //       child: Icon(
      //         FontAwesomeIcons.neuter,
      //         size: 16,
      //         color: colorController.isDarkMode == false ? const Color(0xFF8A8D90) : const Color(0xFF8A8D90),
      //       ),
      //     ),
      //     Text(
      //       "Select Gender",
      //       style: Theme.of(context).primaryTextTheme.headlineSmall,
      //     ),
      //   ],
      // ),
      hint: hint,
      isExpanded: true,
      focusNode: focusNode,
      // decoration: Theme.of(context).dropdownMenuTheme.inputDecorationTheme,
      decoration: InputDecoration(
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: enableBorderColor ?? (colorController.isDarkMode == false ? Color(0xFFD0D1D3) : Color(0xFF474767))),
            borderRadius: BorderRadius.circular(05),
          ),
          // focusedBorder: OutlineInputBorder(
          //   borderSide: BorderSide(color: focusBorderColor ?? Theme.of(context).primaryColor),
          //   borderRadius: BorderRadius.circular(05),
          // ),
          focusedBorder: global.getCommonGradientForTextformfield() != null
              ? GradientOutlineInputBorder(
                  // borderSide: BorderSide(color: enableBorderColor ?? (colorController.isDarkMode == false ? Color(0xFFD0D1D3) : Color(0xFF474767)), width: 1),
                  gradient: global.getCommonGradientForTextformfield(),
                  borderRadius: BorderRadius.circular(borderRadius ?? 5),
                  width: 1.5,
                )
              : OutlineInputBorder(
                  borderSide: BorderSide(color: focusBorderColor ?? Theme.of(context).primaryColor, width: 1),
                  borderRadius: BorderRadius.circular(borderRadius ?? 5),
                ),
          filled: false,
          fillColor: (colorController.isDarkMode == false ? Colors.white : Color(0xFF3D3D5D)),
          contentPadding: EdgeInsets.only(
            left: 15,
          )),
      value: selectedValue,
      icon: Padding(
        padding: const EdgeInsets.only(right: 15),
        child: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: hasFocusForGender ?? false ? Theme.of(context).primaryColor : const Color(0xFF8A8D90),
        ),
      ),
      selectedItemBuilder: (BuildContext context) {
        return suggestionList!.map((value) {
          return Text(
            value,
            style: TextStyle(color: Get.find<ColorController>().isDarkMode == false ? Color(0xFF151624) : Colors.white),
          ); // Keep the selected value appearance unchanged
        }).toList();
      },
      items: suggestionList!.map<DropdownMenuItem<dynamic>>((dynamic value) {
        return DropdownMenuItem<dynamic>(
          value: value,
          child: Container(
            // color: Colors.red,
            padding: const EdgeInsets.only(right: 0),
            child: Text(
              value,
              style: TextStyle(color: Colors.black),
              // style: Get.theme.primaryTextTheme.subtitle1!.copyWith(
              //   fontWeight: FontWeight.normal,
              //   color: Color(0xFF0f2638),
              //   fontSize: 16,
              // ),
            ),
          ),
        );
      }).toList(),
      // onChanged: (v) {
      //   accountInfoController.selectedGender = v;
      //   accountInfoController.update();
      // }
      onChanged: onChanged,
    );
  }
}
