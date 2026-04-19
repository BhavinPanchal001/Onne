import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/controllers/inapp_purchase_controller.dart';
import 'package:onneai_app/controllers/life_cycle_controller.dart';
import 'package:onneai_app/utils/global.dart' as global;
import 'package:onneai_app/controllers/splash_controller.dart';
import 'package:onneai_app/theme/native_theme.dart' as theme;
import 'package:onneai_app/widgets/common_curve.dart';
import 'package:onneai_app/widgets/primary_button.dart';
import 'package:webview_flutter/webview_flutter.dart';

// ignore: must_be_immutable
class TermsOfServiceScreen extends StatefulWidget {
  // TermsOfServiceScreen({super.key, a, o}) : super(a: a, o: o, r: 'TermsOfServiceScreen');
  const TermsOfServiceScreen({super.key});

  @override
  State<TermsOfServiceScreen> createState() => _TermsOfServiceScreenState();
}

class _TermsOfServiceScreenState extends State<TermsOfServiceScreen> {
  InAppPurchaseController inAppPurchaseController = Get.put(InAppPurchaseController());
  SplashController splashController = Get.put(SplashController());
  LifeCycleController lifeCycleController = Get.put(LifeCycleController());
  bool isContentLoaded = false;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Update loading bar.
          },
          onPageStarted: (String url) {
            print("page loaded");
            // isContentLoaded = true;
            chageContentAvailability();
          },
          onPageFinished: (String url) {},
          onHttpError: (HttpResponseError error) {},
          onWebResourceError: (WebResourceError error) {},

          // onNavigationRequest: (NavigationRequest request) {
          //   if (request.url.startsWith('https://www.youtube.com/')) {
          //     return NavigationDecision.prevent;
          //   }
          //   return NavigationDecision.navigate;
          // },
        ),
      )
      ..loadRequest(Uri.parse('https://onne.ai/terms_of_service'));
  }

  chageContentAvailability() {
    isContentLoaded = true;
    setState(() {});
  }

  WebViewController? _controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: CommonCurve(
            isForPrivacyPolicy: true,
            appbarWidget: Padding(
              padding: EdgeInsets.only(top: 15, left: global.commonPadding, right: global.commonPadding),
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "TERMS OF SERVICE",
                          // style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                          style: Theme.of(context).appBarTheme.titleTextStyle!.copyWith(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Get.back();
                    },
                    child: CircleAvatar(
                      backgroundColor: const Color(0xFF242548),
                      // backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                      radius: 22,
                      child: Center(
                        child: Image.asset(
                          "assets/images/direction-left 01.png",
                          height: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            child: isContentLoaded
                ? Container(
                    margin: EdgeInsets.only(top: 15),
                    // padding: const EdgeInsets.only(top: 25, left: 15),
                    // decoration: BoxDecoration(
                    //   borderRadius: BorderRadius.circular(25),
                    //   color: Colors.red,
                    // ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(80)),
                      child: WebViewWidget(
                        controller: _controller!,
                      ),
                    ),
                  )
                : Center(
                    child: CircularProgressIndicator(),
                  )));
  }
}
