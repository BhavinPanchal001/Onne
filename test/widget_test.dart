// The previous content of this file was the default Flutter counter-app
// stub (`MyApp` with `Icons.add`, "0" / "1" counter assertions), which does
// not match the actual `MyApp` in `lib/main.dart`. Running it against this
// project threw at `pumpWidget(const MyApp())` because the real `MyApp`
// depends on `GetMaterialApp`, Firebase, SignalR, `NetworkBinding`, etc.,
// and cannot be booted from a unit test without heavy fakes.
//
// Until a proper test harness is in place (Firebase fake, Get bindings,
// HTTP mock), this smoke test only verifies that the widget-test runner
// itself is healthy and that `flutter test` exits 0 on a clean checkout.
// Replace with real widget / integration tests as they get written.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('smoke: widget test harness boots', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('onneai_app')),
        ),
      ),
    );

    expect(find.text('onneai_app'), findsOneWidget);
  });
}
