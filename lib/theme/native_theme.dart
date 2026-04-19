import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/color_controller.dart';

Map<int, Color> color = {
  50: const Color.fromRGBO(74, 185, 176, .1),
  100: const Color.fromRGBO(74, 185, 176, .2),
  200: const Color.fromRGBO(74, 185, 176, .3),
  300: const Color.fromRGBO(74, 185, 176, .4),
  400: const Color.fromRGBO(74, 185, 176, .5),
  500: const Color.fromRGBO(74, 185, 176, .6),
  600: const Color.fromRGBO(74, 185, 176, .7),
  700: const Color.fromRGBO(74, 185, 176, .8),
  800: const Color.fromRGBO(74, 185, 176, .9),
  900: const Color.fromRGBO(74, 185, 176, 1),
};
ColorController colorController = Get.put(ColorController());
List<Map<String, dynamic>> availableColors = [
  {
    "colorName": "Green",
    "colorCode": Color(0xFF2CB9B0),
    // "gradientColors": [
    //   Color(0xFFA0E8D8),
    //   Color(0xFF2CB9B0),
    // ],
    "gradientColors": [],
  },
  {
    "colorName": "Orange",
    "colorCode": Color(0xFFFE5E33),
    "gradientColors": [
      Color(0xFFF78361),
      Color(0xFFF54B64),
      // Color(0xFFFFFFFF),
    ]
  }
];
Color onlineColor = Color(0xFFAEDF6F);

Color secondaryBlueColor = Color(0xFF0C0D34);
Color secondaryLightBlackColor = Color(0xFF242548);
Color commonGreyColor = Color(0xFFD0D1D3);
Color textBlueColor = Color(0xFFCBCCF3);
Color primaryLightColor = Color(0xFFC9E9E7).withOpacity(0.5);

Color getCommonGreyBGColor() {
  return colorController.isDarkMode == true ? Color(0xFF35365B) : Color(0xFFF3F3F5);
}

Color getAppinioFirstBGColor() {
  return colorController.selectedColor == "Green" ? const Color(0xFFC9E9E7) : const Color(0xFFDEE8F7);
}

Color getAppinioSeconBGColor() {
  return colorController.selectedColor == "Green" ? const Color(0xFFA0D5D2) : const Color(0xFFC4D5EA);
}

Color getAppinioThirdBGColor() {
  return colorController.selectedColor == "Green" ? const Color(0xFF74BCB8) : const Color(0xFFB3C3DA);
}

Color getCommonPrimaryLightColor() {
  return colorController.isDarkMode == true
      ? Color(0xFFFAFAFA).withOpacity(0.08)
      : getCurrentAppColor().withOpacity(0.2);
}

Color getCurrentAppColor() {
  return availableColors.where((c) => c['colorName'] == colorController.selectedColor).first['colorCode'];
}

ThemeData nativeTheme() {
  return colorController.isDarkMode == false
      ? ThemeData(
          progressIndicatorTheme: ProgressIndicatorThemeData(color: getCurrentAppColor()),
          dropdownMenuTheme: DropdownMenuThemeData(
            inputDecorationTheme: InputDecorationTheme(
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: (Color(0xFFD0D1D3))),
                  borderRadius: BorderRadius.circular(05),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: getCurrentAppColor()),
                  borderRadius: BorderRadius.circular(05),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.only(
                  left: 15,
                )),
          ),
          datePickerTheme: DatePickerThemeData(
            backgroundColor: Colors.white,
            headerBackgroundColor: Colors.white,
            confirmButtonStyle: ButtonStyle(
              foregroundColor: WidgetStatePropertyAll(getCurrentAppColor()),
            ),
            cancelButtonStyle: ButtonStyle(
              foregroundColor: WidgetStatePropertyAll(getCurrentAppColor()),
            ),
          ),
          timePickerTheme: TimePickerThemeData(
            backgroundColor: Colors.white,
            hourMinuteTextColor: const Color(0xFF2A2B52),
            hourMinuteColor: Colors.white,
            dayPeriodTextColor: const Color(0xFF2A2B52),
            // dayPeriodColor: Theme.of(Get.context!).primaryColor,
            dialBackgroundColor: Colors.white,
            dialTextColor: const Color(0xFF2A2B52),
            confirmButtonStyle: ButtonStyle(
              foregroundColor: WidgetStatePropertyAll(getCurrentAppColor()),
            ),
            cancelButtonStyle: ButtonStyle(
              foregroundColor: WidgetStatePropertyAll(getCurrentAppColor()),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: ButtonStyle(
              // padding: WidgetStatePropertyAll(EdgeInsets.only(left: 15, right: 50)),
              backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
              splashFactory: InkRipple.splashFactory,
              // backgroundColor: MaterialStateProperty.all(
              //   Theme.of(context).primaryColor,
              // ),  `
              foregroundColor: MaterialStateProperty.all(Colors.white),
              shape: MaterialStateProperty.all(RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              )),
              textStyle: WidgetStateProperty.all(
                  const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
            ),
          ),
          bottomAppBarTheme: const BottomAppBarTheme(
            elevation: 0,
            shadowColor: Colors.transparent,
            surfaceTintColor: Colors.red,
          ),
          primaryColorLight: Colors.white,

          fontFamily: "SF Pro Display",
          useMaterial3: true,

          chipTheme: const ChipThemeData(
            // backgroundColor: Colors.red,
            shape: StadiumBorder(),
          ),
          // progressIndicatorTheme: ProgressIndicatorThemeData(color: const availableColors.where((c)=>c['colorName'] == selectedColor).first['colorCode']),
          primaryColor: getCurrentAppColor(),
          // primarySwatch: MaterialColor(0xFF2CB9B0, color),
          // buttonTheme: const ButtonThemeData(
          //   buttonColor: Colors.red,
          // ),
          colorScheme: ColorScheme.fromSeed(
            seedColor: getCurrentAppColor(),
            // primarySwatch: MaterialColor(0xFF2CB9B0, color),
            // accentColor: Colors.red,
          ),
          dividerTheme: const DividerThemeData(
            thickness: 0.2,
            color: Colors.grey,
          ),
          // dropdownMenuTheme: DropdownMenuThemeData(
          //     inputDecorationTheme: InputDecorationTheme(
          //         enabledBorder: OutlineInputBorder(
          //           borderSide: BorderSide(color: (isDarkMode == false ? Color(0xFFD0D1D3) : Color(0xFF474767))),
          //           borderRadius: BorderRadius.circular(05),
          //         ),
          //         focusedBorder: OutlineInputBorder(
          //           borderSide: BorderSide(color: getCurrentAppColor()),
          //           borderRadius: BorderRadius.circular(05),
          //         ),
          //         filled: true,
          //         fillColor: (isDarkMode == false ? Colors.white : Color(0xFF3D3D5D)),
          //         contentPadding: EdgeInsets.only(
          //           left: 15,
          //         ))),

          primaryTextTheme: TextTheme(
            titleSmall:
                TextStyle(color: secondaryBlueColor.withOpacity(0.5), fontSize: 16, fontWeight: FontWeight.w400),
            displayLarge: TextStyle(fontSize: 28, color: secondaryBlueColor, fontWeight: FontWeight.w600),
            labelSmall: TextStyle(color: secondaryBlueColor, fontWeight: FontWeight.w400, fontSize: 15),
            labelMedium: TextStyle(color: getCurrentAppColor(), fontSize: 15, fontWeight: FontWeight.w500),
            displayMedium: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
            headlineSmall:
                TextStyle(color: const Color(0xFF151624).withOpacity(0.5), fontWeight: FontWeight.w400, fontSize: 14),
            bodySmall: const TextStyle(color: Color(0xFF201913), fontSize: 12, fontWeight: FontWeight.w400),
            titleMedium: TextStyle(fontSize: 16, color: secondaryBlueColor, fontWeight: FontWeight.w600),
            displaySmall: TextStyle(
              color: secondaryBlueColor,
              fontSize: 12,
            ),
            bodyMedium: const TextStyle(color: Color(0xFF333441), fontSize: 18),
            bodyLarge: TextStyle(color: secondaryBlueColor, fontSize: 21, fontWeight: FontWeight.w700, height: 1.2),
          ),

          textTheme: TextTheme(
            titleMedium: TextStyle(fontSize: 14, color: secondaryBlueColor.withOpacity(0.5)),
            displayMedium: TextStyle(fontSize: 14, color: secondaryBlueColor),
            labelMedium: TextStyle(color: secondaryBlueColor, fontSize: 15, fontWeight: FontWeight.w500),
            titleSmall: const TextStyle(color: Color(0xFF707070), fontSize: 10, fontWeight: FontWeight.normal),
            headlineSmall:
                TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: secondaryBlueColor.withOpacity(0.7)),
            bodySmall: TextStyle(color: const Color(0xFF201913).withOpacity(0.50), fontSize: 10),
            displaySmall: TextStyle(
              color: secondaryBlueColor.withOpacity(0.4),
              fontSize: 12,
            ),
            labelSmall: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 13,
              color: secondaryBlueColor.withOpacity(0.7),
            ),
            bodyMedium: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
          ),
          cardTheme: CardTheme(
            elevation: 15,
            shadowColor: getCurrentAppColor().withOpacity(0.2),
            margin: const EdgeInsets.all(0),
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17.0)),
          ),
          scaffoldBackgroundColor: Colors.white,
          // textButtonTheme: TextButtonThemeData(
          //     style: ButtonStyle(
          //   backgroundColor: MaterialStateProperty.all(getCurrentAppColor()),
          //   shadowColor: MaterialStateProperty.all(Colors.white),
          //   foregroundColor: MaterialStateProperty.all(Colors.white),
          //   shape: MaterialStateProperty.all(RoundedRectangleBorder(
          //     borderRadius: BorderRadius.circular(50),
          //   )),
          //   textStyle: MaterialStateProperty.all(const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w500)),
          // )),
          dialogTheme: const DialogTheme(
            actionsPadding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(30.0)),
            ),
            backgroundColor: Color(0xFFFAFAFA),
          ),
          inputDecorationTheme: InputDecorationTheme(
            hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF8A8D9F), fontWeight: FontWeight.w300),
            counterStyle: const TextStyle(color: Colors.grey),
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(30.0)),
              borderSide: BorderSide(width: 0.2, color: Colors.transparent),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: (Color(0xFFD0D1D3))),
              borderRadius: BorderRadius.circular(05),
            ),
            focusedErrorBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.red),
              borderRadius: BorderRadius.all(Radius.circular(5.0)),
            ),
            disabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
              borderRadius: BorderRadius.all(Radius.circular(5)),
            ),
            errorBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.red),
              borderRadius: BorderRadius.all(Radius.circular(5.0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: getCurrentAppColor()),
              borderRadius: BorderRadius.circular(05),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.only(
              left: 15,
            ),
          ),
          appBarTheme: AppBarTheme(
            surfaceTintColor: Colors.white,
            // backgroundColor: Colors.red,
            color: Colors.white,
            // elevation: 10,
            shadowColor: getCurrentAppColor().withOpacity(0.2),
            actionsIconTheme: IconThemeData(
              color: getCurrentAppColor(),
            ),
            titleTextStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: secondaryBlueColor),
            iconTheme: const IconThemeData(color: Colors.black, size: 23),
          ),

          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ButtonStyle(
                elevation: MaterialStateProperty.all(0),
                padding: MaterialStateProperty.all(
                  const EdgeInsets.only(left: 15, right: 15),
                ),
                backgroundColor: MaterialStateProperty.all(getCurrentAppColor()),
                shadowColor: MaterialStateProperty.all(Colors.white),
                overlayColor: MaterialStateProperty.all(Colors.white),
                foregroundColor: MaterialStateProperty.all(Colors.white),
                textStyle: MaterialStateProperty.all(const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
          ),
        )
      : ThemeData(
          progressIndicatorTheme: ProgressIndicatorThemeData(color: getCurrentAppColor()),
          datePickerTheme: DatePickerThemeData(
            backgroundColor: const Color(0xFF2A2B52),
            headerBackgroundColor: const Color(0xFF2A2B52),
            confirmButtonStyle: ButtonStyle(
              foregroundColor: WidgetStatePropertyAll(getCurrentAppColor()),
            ),
            cancelButtonStyle: ButtonStyle(
              foregroundColor: WidgetStatePropertyAll(getCurrentAppColor()),
            ),
          ),
          // timePickerTheme: TimePickerThemeData(
          //   backgroundColor: const Color(0xFF2A2B52),
          //   // headerBackgroundColor: const Color(0xFF2A2B52),
          //   confirmButtonStyle: ButtonStyle(
          //     foregroundColor: WidgetStatePropertyAll(getCurrentAppColor()),
          //   ),
          //   cancelButtonStyle: ButtonStyle(
          //     foregroundColor: WidgetStatePropertyAll(getCurrentAppColor()),
          //   ),
          // ),
          timePickerTheme: TimePickerThemeData(
            backgroundColor: const Color(0xFF2A2B52),
            hourMinuteTextColor: Colors.white,
            hourMinuteColor: const Color(0xFF2A2B52),
            dayPeriodTextColor: Colors.white,
            // dayPeriodColor: Theme.of(Get.context!).primaryColor,
            dialBackgroundColor: const Color(0xFF2A2B52),
            dialTextColor: Colors.white,
            confirmButtonStyle: ButtonStyle(
              foregroundColor: WidgetStatePropertyAll(getCurrentAppColor()),
            ),
            cancelButtonStyle: ButtonStyle(
              foregroundColor: WidgetStatePropertyAll(getCurrentAppColor()),
            ),
          ),
          colorScheme: ColorScheme.fromSeed(
            seedColor: getCurrentAppColor(),
            // primarySwatch: MaterialColor(0xFF2CB9B0, color),
            // accentColor: Colors.red,
          ),
          // datePickerTheme: DatePickerThemeData(
          //   backgroundColor: Color(0xFF2A2B52),
          //   dayStyle: TextStyle(color: Colors.white),
          //   headerBackgroundColor: Colors.blue,
          //   headerForegroundColor: Colors.white,
          //   dayBackgroundColor: WidgetStateProperty.all(Colors.white),
          //   dayForegroundColor: WidgetStateProperty.all(Colors.white),
          //   todayBackgroundColor: WidgetStateProperty.all(Colors.white),

          //   todayForegroundColor: WidgetStateProperty.all(Colors.white),
          // ),
          primaryColorLight: const Color(0xFF2A2B52),
          fontFamily: "SF Pro Display",
          primaryColor: getCurrentAppColor(),
          // primarySwatch: MaterialColor(0xFF2CB9B0, color),
          primaryTextTheme: TextTheme(
            displaySmall: TextStyle(
              color: secondaryBlueColor,
              fontSize: 12,
            ),
            titleSmall:
                TextStyle(color: const Color(0xFFFDFEFF).withOpacity(0.5), fontSize: 16, fontWeight: FontWeight.w400),
            displayLarge: const TextStyle(fontSize: 28, color: Color(0xFFFDFEFF), fontWeight: FontWeight.w600),
            labelSmall: TextStyle(color: textBlueColor, fontWeight: FontWeight.w400, fontSize: 15),
            labelMedium: TextStyle(color: getCurrentAppColor(), fontSize: 15, fontWeight: FontWeight.w500),
            displayMedium: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
            headlineSmall:
                TextStyle(color: const Color(0xFFDBDCEA).withOpacity(0.5), fontWeight: FontWeight.w400, fontSize: 14),
            bodySmall: const TextStyle(color: Color(0xFFFDFEFF), fontSize: 12, fontWeight: FontWeight.w400),
            titleMedium: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600),
            bodyMedium: const TextStyle(color: Color(0xFF333441), fontSize: 18),
            bodyLarge: TextStyle(color: secondaryBlueColor, fontSize: 20, fontWeight: FontWeight.w600),
          ),

          textTheme: TextTheme(
            titleMedium: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.5)),
            bodyMedium: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
            displayMedium: const TextStyle(fontSize: 14, color: Colors.white),
            headlineSmall:
                TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: const Color(0xFFFDFEFF).withOpacity(0.7)),
            labelMedium: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
            displaySmall: TextStyle(
              color: const Color(0xFFFFFFF).withOpacity(0.4),
              fontSize: 12,
            ),
            titleSmall: const TextStyle(color: Color(0xFF707070), fontSize: 10),
            bodySmall: TextStyle(color: const Color(0xFF201913).withOpacity(0.50), fontSize: 10),
            labelSmall: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 13,
              color: secondaryBlueColor.withOpacity(0.7),
            ),
          ),
          cardTheme: CardTheme(
            elevation: 15,
            shadowColor: getCurrentAppColor().withOpacity(0.2),
            margin: const EdgeInsets.all(0),
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17.0)),
          ),
          scaffoldBackgroundColor: Colors.black,
          textButtonTheme: TextButtonThemeData(
            style: ButtonStyle(
              // padding: WidgetStatePropertyAll(EdgeInsets.only(left: 15, right: 50)),
              backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
              splashFactory: InkRipple.splashFactory,
              // backgroundColor: MaterialStateProperty.all(
              //   Theme.of(context).primaryColor,
              // ),
              foregroundColor: MaterialStateProperty.all(Colors.white),
              shape: MaterialStateProperty.all(RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              )),
              textStyle: WidgetStateProperty.all(
                  const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
            ),
          ),
          dialogTheme: const DialogTheme(
            actionsPadding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(30.0)),
            ),
            backgroundColor: Color(0xFF2A2B52),
          ),
          inputDecorationTheme: InputDecorationTheme(
            hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF8A8D9F), fontWeight: FontWeight.w300),
            counterStyle: const TextStyle(color: Colors.grey),
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(30.0)),
              borderSide: BorderSide(width: 0.2, color: Colors.transparent),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: (Color(0xFF474767))),
              borderRadius: BorderRadius.circular(05),
            ),
            focusedErrorBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.red),
              borderRadius: BorderRadius.all(Radius.circular(5.0)),
            ),
            disabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
              borderRadius: BorderRadius.all(Radius.circular(5)),
            ),
            errorBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.red),
              borderRadius: BorderRadius.all(Radius.circular(5.0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: getCurrentAppColor()),
              borderRadius: BorderRadius.circular(05),
            ),
            filled: true,
            fillColor: const Color(0xFF3D3D5D),
            contentPadding: const EdgeInsets.only(
              left: 15,
            ),
          ),
          appBarTheme: AppBarTheme(
              // backgroundColor: Colors.red,
              color: Colors.black,
              elevation: 0,
              shadowColor: getCurrentAppColor().withOpacity(0.2),
              actionsIconTheme: IconThemeData(
                color: getCurrentAppColor(),
              ),
              titleTextStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
              iconTheme: const IconThemeData(color: Colors.black, size: 23)),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ButtonStyle(
                elevation: MaterialStateProperty.all(0),
                padding: MaterialStateProperty.all(
                  const EdgeInsets.only(left: 15, right: 15),
                ),
                backgroundColor: MaterialStateProperty.all(getCurrentAppColor()),
                shadowColor: MaterialStateProperty.all(Colors.white),
                overlayColor: MaterialStateProperty.all(Colors.white),
                foregroundColor: MaterialStateProperty.all(Colors.white),
                textStyle: MaterialStateProperty.all(const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
          ),
        );
}
