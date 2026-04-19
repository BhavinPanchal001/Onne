// import 'dart:typed_data';

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:native_image_cropper/native_image_cropper.dart';
// import 'package:onneai_app/controllers/color_controller.dart';
// import 'package:onneai_app/controllers/inapp_purchase_controller.dart';
// import 'package:onneai_app/controllers/life_cycle_controller.dart';
// import 'package:onneai_app/utils/global.dart' as global;
// import 'package:onneai_app/controllers/splash_controller.dart';
// import 'package:onneai_app/theme/native_theme.dart' as theme;

// // ignore: must_be_immutable
// class SplashScreen extends StatefulWidget {
//   Uint8List? byteData;
//   // SplashScreen({super.key, a, o}) : super(a: a, o: o, r: 'SplashScreen');
//   SplashScreen({super.key, this.byteData});

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   Uint8List? byteData;
//   SplashController splashController = Get.put(SplashController());
//   LifeCycleController lifeCycleController = Get.put(LifeCycleController());

//   @override
//   void initState() {
//     // Timer(Duration(seconds: 3), () {
//     //   Get.to(() => HomeScreen());
//     // });

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       splashController.init();
//     });
//     super.initState();
//   }

//   final controller = CropController();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         backgroundColor: theme.secondaryBlueColor,
//         body: CropPreview(controller: controller, bytes: this.byteData!)
//         // bottomNavigationBar: Container(
//         //   margin: const EdgeInsets.only(bottom: 10),
//         //   height: 20,
//         //   width: Get.width,
//         //   alignment: Alignment.center,
//         //   // color: Colors.red,
//         //   child: const Text(
//         //     "1.0.0",
//         //     style: TextStyle(fontSize: 16),
//         //   ),
//         // ),
//         );
//   }
// }
