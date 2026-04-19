// ignore_for_file: must_be_immutable, file_names

//Flutter
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gradient_borders/gradient_borders.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/theme/native_theme.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:get/get.dart';

class CommonTextFormField extends StatelessWidget {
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
  void Function(String?)? onChanged;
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
  final bool? isForProfileAmout;

  CommonTextFormField({
    Key? key,
    this.hintText,
    this.height,
    this.onFieldSubmitted,
    this.suffixText,
    this.textCapitalization,
    this.labelText,
    this.prefixText,
    this.onEditingComplete,
    this.isForProfileAmout,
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
    this.focusNode,
    this.autoFocus,
    this.maxLines,
    this.focusBorderColor,
    this.enableBorderColor,
    this.hintStyle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      width: Get.width,
      height: isForProfileAmout != null ? null : height ?? 50,
      child: TextFormField(
        cursorColor: Theme.of(context).primaryColor,
        autofocus: autoFocus != null ? autoFocus! : false,
        textCapitalization: textCapitalization ?? TextCapitalization.none,
        textInputAction: textInputAction ?? TextInputAction.done,
        onEditingComplete: onEditingComplete,
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxlength,
        onFieldSubmitted: onFieldSubmitted,
        onSaved: onSaved,
        onChanged: onChanged,
        onTap: onTap,
        obscureText: obscureText ?? false,
        enabled: enabled,
        readOnly: readOnly != null ? readOnly! : false,
        focusNode: focusNode,
        inputFormatters: inputFormatters,
        initialValue: initialValue,
        maxLines: isForProfileAmout != null ? null : maxLines ?? 1,
        style: TextStyle(
            color: Get.find<ColorController>().isDarkMode == false ? Color(0xFF151624) : Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          errorStyle: TextStyle(
            height: 0.7, // controls space between field & error
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
                color:
                    enableBorderColor ?? (colorController.isDarkMode == false ? Color(0xFFD0D1D3) : Color(0xFF474767)),
                width: 1),
            borderRadius: BorderRadius.circular(borderRadius ?? 5),
          ),
          // focusedBorder: OutlineInputBorder(
          //   borderSide: BorderSide(color: focusBorderColor ?? Theme.of(context).primaryColor, width: 1),
          //   borderRadius: BorderRadius.circular(borderRadius ?? 5),
          // ),
          focusedBorder: global.getCommonGradientForTextformfield() != null && focusBorderColor != Colors.transparent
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
          disabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
                color:
                    enableBorderColor ?? (colorController.isDarkMode == false ? Color(0xFFD0D1D3) : Color(0xFF474767)),
                width: 1),
            borderRadius: BorderRadius.circular(borderRadius ?? 5),
          ),
          contentPadding: contentPadding ?? const EdgeInsets.only(top: 10, bottom: 10, left: 15, right: 10),
          fillColor: fillColor ?? (colorController.isDarkMode == false ? Colors.white : Color(0xFF3D3D5D)),
          filled: true,
          hintStyle: hintStyle ?? Theme.of(context).primaryTextTheme.headlineSmall,
          labelText: labelText,
          suffixText: suffixText,
          suffixIcon: suffixIcon,
          prefixIcon: prefixIcon,
          prefixText: prefixText,
          prefixIconColor: Colors.red,
          prefix: prefix,
          counterText: counterText,
          helperText: helperText,
          suffix: suffix,
          // suffixStyle: Get.theme.textTheme.subtitle1,
          hintText: hintText,
        ),
        validator: validator,
      ),
    );
  }
}
