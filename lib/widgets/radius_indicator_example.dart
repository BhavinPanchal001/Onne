// Example usage of RadiusIndicator widget
// This file demonstrates how to use the RadiusIndicator widget in different scenarios

import 'package:flutter/material.dart';
import 'package:onneai_app/widgets/radius_indicator.dart';

class RadiusIndicatorExample extends StatelessWidget {
  const RadiusIndicatorExample({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RadiusIndicator Examples'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'RadiusIndicator Widget Examples',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Example 1: Default radius with results
            const Text('1. Default radius with results:'),
            const SizedBox(height: 8),
            const RadiusIndicator(
              currentRadius: 50.0,
              resultCount: 25,
            ),
            const SizedBox(height: 20),

            // Example 2: Expanded radius with more results
            const Text('2. Expanded radius with more results:'),
            const SizedBox(height: 8),
            const RadiusIndicator(
              currentRadius: 200.0,
              resultCount: 87,
            ),
            const SizedBox(height: 20),

            // Example 3: Maximum radius with many results
            const Text('3. Maximum radius with many results:'),
            const SizedBox(height: 8),
            const RadiusIndicator(
              currentRadius: 500.0,
              resultCount: 150,
            ),
            const SizedBox(height: 20),

            // Example 4: Single result
            const Text('4. Single result:'),
            const SizedBox(height: 8),
            const RadiusIndicator(
              currentRadius: 100.0,
              resultCount: 1,
            ),
            const SizedBox(height: 20),

            // Example 5: No results
            const Text('5. No results found:'),
            const SizedBox(height: 8),
            const RadiusIndicator(
              currentRadius: 300.0,
              resultCount: 0,
            ),
            const SizedBox(height: 20),

            // Example 6: Force show with null radius
            const Text('6. Default search (forced show):'),
            const SizedBox(height: 8),
            const RadiusIndicator(
              currentRadius: null,
              resultCount: 42,
              forceShow: true,
            ),
            const SizedBox(height: 20),

            // Example 7: Hidden when radius is null
            const Text('7. Hidden when radius is null (should not show):'),
            const SizedBox(height: 8),
            const RadiusIndicator(
              currentRadius: null,
              resultCount: 10,
              forceShow: false,
            ),
            const Text('(Nothing should appear above this text)'),
            const SizedBox(height: 20),

            // Example 8: Custom styling
            const Text('8. Custom styling:'),
            const SizedBox(height: 8),
            RadiusIndicator(
              currentRadius: 150.0,
              resultCount: 33,
              margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              secondaryTextStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
