import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/chat_controller.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/inapp_purchase_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;

// ignore: must_be_immutable
class SplashScreen extends StatefulWidget {
  // SplashScreen({super.key, a, o}) : super(a: a, o: o, r: 'SplashScreen');
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  SplashController splashController = Get.put(SplashController());

  LifeCycleController lifeCycleController = Get.put(LifeCycleController());

  @override
  void initState() {
    // Timer(Duration(seconds: 3), () {
    //   Get.to(() => HomeScreen());
    // });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      splashController.init();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: theme.secondaryBlueColor,
      body: Center(
          child: Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              decoration: const BoxDecoration(),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Image.asset(
                    'assets/images/OnniLogoWhite.png',
                    height: 125,
                  ),
                ),
              ))),
      // bottomNavigationBar: Container(
      //   margin: const EdgeInsets.only(bottom: 10),
      //   height: 20,
      //   width: Get.width,
      //   alignment: Alignment.center,
      //   // color: Colors.red,
      //   child: const Text(
      //     "1.0.0",
      //     style: TextStyle(fontSize: 16),
      //   ),
      // ),
    );
  }
}
