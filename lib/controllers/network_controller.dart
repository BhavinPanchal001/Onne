// ignore_for_file: unused_field

import 'dart:async';
import 'dart:developer';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:onneai_app/utils/global.dart' as global;

class NetworkController extends GetxController {
  var connectionStatus = 0.obs;
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  @override
  void onInit() {
    // initConnectivity();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(updateConnectionStatus);
    super.onInit();
  }

  Future<void> initConnectivity() async {
    late List<ConnectivityResult> result;
    try {
      await Future.delayed(Duration(seconds: 1));
      result = await _connectivity.checkConnectivity();
      print("result for network : " + result.toString());
      return updateConnectionStatus(result);
    } on PlatformException catch (e) {
      log(e.toString());
    }
  }

  updateConnectionStatus(List<ConnectivityResult> result) {
    switch (result[0]) {
      case ConnectivityResult.wifi:
        connectionStatus.value = 1;
        break;
      case ConnectivityResult.mobile:
        connectionStatus.value = 2;
        break;
      case ConnectivityResult.bluetooth:
        connectionStatus.value = 3;
        break;
      case ConnectivityResult.ethernet:
        connectionStatus.value = 4;
        break;
      case ConnectivityResult.none:
        connectionStatus.value = 0;
        global.showSnackBar(Text("No internet connection"), false);
        break;
      default:

        // Get.snackbar("Network Error", "Failed to get network connection");
        global.showSnackBar(Text("Failed to get network connection"), false);
        break;
    }
    update();
  }
}
