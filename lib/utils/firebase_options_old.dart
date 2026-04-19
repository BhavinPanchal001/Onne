import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptionsOld {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;

      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyBxTkogRXzi1VkhCiz6Oqn72iGiES3u108",
    authDomain: "onni-6448a.firebaseapp.com",
    projectId: "onni-6448a",
    messagingSenderId: "496903088064",
    appId: "1:496903088064:android:a62ab252362c73bc958a25",
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyBxTkogRXzi1VkhCiz6Oqn72iGiES3u108",
    authDomain: "onni-6448a.firebaseapp.com",
    projectId: "onni-6448a",
    // storageBucket: "matrimonial-app-cdc42.appspot.com",
    messagingSenderId: "496903088064",
    appId: "1:496903088064:ios:636bc5d0337c8f43958a25",
    // androidClientId: '1068316719216-ukddovts8kkncjrmqht4s54i969fgbsu.apps.googleusercontent.com',
    iosClientId: '1068316719216-ukddovts8kkncjrmqht4s54i969fgbsu.apps.googleusercontent.com',
    iosBundleId: 'com.onneai.app',
  );
  // static const FirebaseOptions web = FirebaseOptions(
  //   apiKey: "AIzaSyDzCA__9bdUVNL6GgJZhdAemy4GeKHgges",
  //   authDomain: "nativeoffer.firebaseapp.com",
  //   databaseURL: "https://nativeoffer.firebaseio.com",
  //   projectId: "nativeoffer",
  //   storageBucket: "nativeoffer.appspot.com",
  //   messagingSenderId: "670304736368",
  //   appId: "1:670304736368:web:7bc64d508b4105b12a10b5",
  //   measurementId: "G-PVK0TJ6W6X",
  // );
}
