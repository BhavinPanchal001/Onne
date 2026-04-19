// import 'package:appinio_swiper/appinio_swiper.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:onneai_app/controllers/color_controller.dart';
// import 'package:onneai_app/controllers/home_controller.dart';

// import 'package:onneai_app/utils/global.dart' as global;

// class AppinioSwiperWiget extends StatefulWidget {
//   final AppinioSwiperController? controllerForTodayOnne;
  
//    AppinioSwiperWiget({
//     Key? key,
//     this.padding,
//     this.child,
//     this.controllerForTodayOnne,
//   }) : super(key: key);

//   final EdgeInsetsGeometry? padding;
//   final Widget? child;

//   @override
//   State<AppinioSwiperWiget> createState() => _AppinioSwiperWigetState();
// }

// class _AppinioSwiperWigetState extends State<AppinioSwiperWiget> {
//   ColorController colorController = Get.find<ColorController>();
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//                                         // color: Colors.red,
//                                         height: Get.height * 0.52,
//                                         width: Get.width,
//                                         margin: EdgeInsets.only(left: global.commonPadding + 10, right: global.commonPadding + 10, top: 80),
//                                         // decoration: BoxDecoration(color: Color(0xFFC9E9E7)),
//                                         child: GetBuilder<HomeController>(builder: (c) {
//                                           return AppinioSwiper(
//                                             onEnd: () {
//                                               print("OnEnd Called");
//                                               homeController.currentCardStepForTodayOnne = 1;
//                                               homeController.update();
//                                             },
//                                             backgroundCardOffset: const Offset(0, -35),
//                                             backgroundCardCount: 2,
//                                             allowUnSwipe: true,
//                                             controller: widget.controllerForTodayOnne,
//                                             allowUnlimitedUnSwipe: true,
//                                             initialIndex: 0,
//                                             swipeOptions: const SwipeOptions.only(up: false, right: false, down: false, left: false),
//                                             invertAngleOnBottomDrag: true,
//                                             onSwipeEnd: (previousIndex, targetIndex, activity) {
//                                               homeController.currentSwipePageIndexForTodayOnne = targetIndex;
//                                               setState(() {});
//                                             },
//                                             cardBuilder: (BuildContext context, int index) {
//                                               return Stack(
//                                                 alignment: Alignment.centerRight,
//                                                 clipBehavior: Clip.none,
//                                                 children: [
//                                                   CustomPaint(
//                                                     painter: RPSCustomPainter(
//                                                         color: homeController.currentSwipePageIndexForTodayOnne == index
//                                                             ? const Color(0xFFC9E9E7)
//                                                             : index == homeController.currentSwipePageIndexForTodayOnne + 1
//                                                                 ? const Color(0xFFA0D5D2)
//                                                                 : const Color(0xFF74BCB8)),
//                                                     child: Container(
//                                                       width: Get.width,
//                                                       padding: const EdgeInsets.all(20),
//                                                       decoration: const BoxDecoration(),
//                                                       child: Column(
//                                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                         crossAxisAlignment: CrossAxisAlignment.center,
//                                                         children: [
//                                                           Padding(
//                                                             padding: const EdgeInsets.only(),
//                                                             child: Stack(
//                                                               alignment: Alignment.centerRight,
//                                                               children: [
//                                                                 Row(
//                                                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                                                   children: [
//                                                                     Container(
//                                                                         padding: const EdgeInsets.all(0.7),
//                                                                         decoration: BoxDecoration(border: Border.all(color: const Color(0xFF6692AF)), shape: BoxShape.circle),
//                                                                         height: 50,
//                                                                         width: 50,
//                                                                         child: Center(
//                                                                           child: ClipRRect(
//                                                                               borderRadius: BorderRadius.circular(50),
//                                                                               child: Image.asset(
//                                                                                 "assets/images/userImage.png",
//                                                                                 fit: BoxFit.fill,
//                                                                               )),
//                                                                         )),
//                                                                     Padding(
//                                                                       padding: const EdgeInsets.only(left: 15),
//                                                                       child: Column(
//                                                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                                                         children: [
//                                                                           Text(
//                                                                             "Kevin Dalvi",
//                                                                             style: Theme.of(context).primaryTextTheme.titleMedium!.copyWith(color: colorController.secondaryBlueColor),
//                                                                           ),
//                                                                           Padding(
//                                                                             padding: const EdgeInsets.only(top: 0),
//                                                                             child: Text(
//                                                                               "May 14, 2024",
//                                                                               style: Theme.of(context).primaryTextTheme.displaySmall,
//                                                                             ),
//                                                                           )
//                                                                         ],
//                                                                       ),
//                                                                     )
//                                                                   ],
//                                                                 ),
//                                                                 CircleAvatar(
//                                                                   radius: 20,
//                                                                   backgroundColor: const Color(0xFFD2EDEB),
//                                                                   child: Center(
//                                                                     child: Image.asset(
//                                                                       "assets/images/upload.png",
//                                                                       height: 20,
//                                                                     ),
//                                                                   ),
//                                                                 )
//                                                               ],
//                                                             ),
//                                                           ),
//                                                           Padding(
//                                                             padding: EdgeInsets.only(bottom: 30),
//                                                             child: Column(
//                                                               children: [
//                                                                 Padding(
//                                                                   padding: EdgeInsets.only(top: 0, left: global.commonPadding, right: global.commonPadding),
//                                                                   child: Text(
//                                                                     "Lorem ipsum dolor sit amet, consectetur adipisci elit, sed do eiusmod tempo incididunt ut labore et dolo magna aliqua.",
//                                                                     textAlign: TextAlign.center,
//                                                                     style: Theme.of(context).primaryTextTheme.bodyMedium,
//                                                                   ),
//                                                                 ),
//                                                                 Padding(
//                                                                   padding: EdgeInsets.only(top: 20, left: 20, right: 20),
//                                                                   child: Text(
//                                                                     "Lorem ipsum dolor sit amet, consectetur adipisci elit, sed do eiusmod tem.",
//                                                                     textAlign: TextAlign.center,
//                                                                     style: Theme.of(context).primaryTextTheme.bodyMedium,
//                                                                   ),
//                                                                 ),
//                                                               ],
//                                                             ),
//                                                           ),
//                                                           Padding(
//                                                             padding: const EdgeInsets.only(bottom: 15),
//                                                             child: RichText(
//                                                               text: TextSpan(
//                                                                 text: "Prepared with ",
//                                                                 style: Theme.of(context).primaryTextTheme.displaySmall!.copyWith(
//                                                                       color: const Color(0xFF201913).withOpacity(0.5),
//                                                                       fontSize: 10.8,
//                                                                     ),
//                                                                 children: [
//                                                                   TextSpan(
//                                                                     text: "🖤",
//                                                                     style: Theme.of(context).primaryTextTheme.displaySmall!.copyWith(color: const Color(0xFF201913), fontSize: 10.8),
//                                                                   ),
//                                                                   TextSpan(
//                                                                     text: " by Onne",
//                                                                     style: Theme.of(context).primaryTextTheme.displaySmall!.copyWith(color: const Color(0xFF201913).withOpacity(0.5), fontSize: 10.8),
//                                                                   ),
//                                                                 ],
//                                                               ),
//                                                             ),
//                                                           )
//                                                         ],
//                                                       ),
//                                                     ),
//                                                   ),
//                                                   homeController.currentSwipePageIndexForTodayOnne == index
//                                                       ? Positioned(
//                                                           right: -20,
//                                                           child: InkWell(
//                                                             onTap: () {
//                                                               homeController.currentSwipePageIndexForTodayOnne++;
//                                                               //  swipeRightButton(controllerForTodayOnne);
//                                                               controllerForTodayOnne.swipeLeft();
//                                                               // controllerForTodayOnne.swipe(Offset(30, 0), duration: Duration(milliseconds: 500), curve: Curves.bounceIn);l
//                                                             },
//                                                             child: const CircleAvatar(
//                                                               backgroundColor: Colors.white,
//                                                               radius: 25,
//                                                               child: Center(
//                                                                 child: Icon(Icons.arrow_forward_sharp),
//                                                               ),
//                                                             ),
//                                                           ))
//                                                       : const SizedBox(),
//                                                   (homeController.currentSwipePageIndexForTodayOnne == index && index != 0)
//                                                       ? Positioned(
//                                                           left: -20,
//                                                           child: InkWell(
//                                                             onTap: () async {
//                                                               // await controllerForTodayOnne.swipeLeft();
//                                                               // currentSwipePageIndexForTodayOnne--;
//                                                               // setState(() {});
//                                                              widget.controllerForTodayOnne.unswipe();
//                                                               // controllerForTodayOnne.setCardIndex(currentSwipePageIndexForTodayOnne);
//                                                               // controllerForTodayOnne.
//                                                               // controllerForTodayOnne.animateTo(Offset(-Get.width, 0), duration: Duration(milliseconds: 100), curve: Curves.bounceIn).then(
//                                                               //       (value) {},
//                                                               //     );
//                                                             },
//                                                             child: const CircleAvatar(
//                                                               backgroundColor: Colors.white,
//                                                               radius: 25,
//                                                               child: Center(
//                                                                 child: Icon(Icons.arrow_back_rounded),
//                                                               ),
//                                                             ),
//                                                           ))
//                                                       : const SizedBox()
//                                                 ],
//                                               );
//                                             },
//                                             cardCount: 5,
//                                           );
//                                         }),
//                                       )
                                    
//   }
// }

// class RPSCustomPainter extends CustomPainter {
//   RPSCustomPainter({this.color});
//   Color? color;
//   @override
//   void paint(Canvas canvas, Size size) {
//     // Layer 1

//     Paint paint_fill_0 = Paint()
//       ..color = color!
//       ..style = PaintingStyle.fill
//       ..strokeWidth = size.width * 0.01
//       ..strokeCap = StrokeCap.butt
//       ..strokeJoin = StrokeJoin.miter;

//     // Path path_0 = Path();
//     // path_0.moveTo(size.width * 0.1333333, 0);
//     // path_0.quadraticBezierTo(size.width * 0.0083333, size.height * 0.0073171, size.width * 0.0200000, size.height * 0.1268293);
//     // path_0.quadraticBezierTo(size.width * 0.0200000, size.height * 0.3109756, size.width * 0.0533333, size.height * 0.8585366);
//     // path_0.quadraticBezierTo(size.width * 0.0650000, size.height * 0.9768293, size.width * 0.1666667, size.height * 0.9756098);
//     // path_0.cubicTo(size.width * 0.3483333, size.height * 0.9756098, size.width * 0.6516667, size.height * 0.9707317, size.width * 0.8333333, size.height * 0.9707317);
//     // path_0.quadraticBezierTo(size.width * 0.9733333, size.height * 0.9719512, size.width * 0.9866667, size.height * 0.8585366);
//     // path_0.quadraticBezierTo(size.width * 1.0200000, size.height * 0.3109756, size.width * 1.0200000, size.height * 0.1268293);
//     // path_0.quadraticBezierTo(size.width * 1.0400000, size.height * 0.0073171, size.width * 0.8600000, 0);
//     // path_0.lineTo(size.width * 0.1333333, 0);
//     // path_0.close();

//     // canvas.drawPath(path_0, paint_fill_0);
//     Path path_0 = Path();
//     path_0.moveTo(size.width * 0.0733333, 0);
//     path_0.quadraticBezierTo(size.width * -0.0104667, size.height * 0.0068293, 0, size.height * 0.1024390);
//     path_0.quadraticBezierTo(size.width * 0.0066667, size.height * 0.3036585, size.width * 0.0266667, size.height * 0.9073171);
//     path_0.quadraticBezierTo(size.width * 0.0292000, size.height * 0.9650732, size.width * 0.1133333, size.height * 0.9756098);
//     path_0.cubicTo(size.width * 0.3066667, size.height * 0.9756098, size.width * 0.6933333, size.height * 0.9756098, size.width * 0.8866667, size.height * 0.9756098);
//     path_0.quadraticBezierTo(size.width * 0.9619333, size.height * 0.9650732, size.width * 0.9733333, size.height * 0.9073171);
//     path_0.quadraticBezierTo(size.width * 1.0033333, size.height * 0.3036585, size.width * 1.0133333, size.height * 0.1024390);
//     path_0.quadraticBezierTo(size.width * 1.0184667, size.height * 0.0167805, size.width * 0.9266667, size.height * -0.0048780);
//     path_0.lineTo(size.width * 0.0733333, 0);
//     path_0.close();

//     canvas.drawPath(path_0, paint_fill_0);
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) {
//     return true;
//   }
// }
