// Test to demonstrate Localizations.localeOf(context) approach
// This shows how the locale is detected from Flutter context

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Configure supported locales
      supportedLocales: [
        Locale('en', 'US'), // English (United States)
        Locale('en', 'IN'), // English (India)
        Locale('en', 'GB'), // English (United Kingdom)
        Locale('hi', 'IN'), // Hindi (India)
        Locale('fr', 'FR'), // French (France)
      ],
      // The device's locale will be used if supported
      home: LocaleTestScreen(),
    );
  }
}

class LocaleTestScreen extends StatelessWidget {
  String formatDateByLocale(DateTime date, BuildContext context) {
    try {
      // Get the actual locale from the Flutter context
      Locale locale = Localizations.localeOf(context);

      print("Detected locale: ${locale.languageCode}_${locale.countryCode}");

      // Check if US locale (en_US)
      if (locale.countryCode == 'US') {
        // US format: MM/DD/YYYY
        return DateFormat('MM/dd/yyyy').format(date);
      } else {
        // Default format for most countries: DD/MM/YYYY
        return DateFormat('dd/MM/yyyy').format(date);
      }
    } catch (e) {
      print("Error formatting date by locale: $e");
      return DateFormat('dd/MM/yyyy').format(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get the current locale
    Locale currentLocale = Localizations.localeOf(context);

    // Test date: December 25, 1990
    DateTime testDate = DateTime(1990, 12, 25);
    String formattedDate = formatDateByLocale(testDate, context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Locale Detection Test'),
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Locale Detection Results',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text(
              'Language Code: ${currentLocale.languageCode}',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 10),
            Text(
              'Country Code: ${currentLocale.countryCode}',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 10),
            Text(
              'Full Locale: ${currentLocale.languageCode}_${currentLocale.countryCode}',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 30),
            Divider(),
            SizedBox(height: 20),
            Text(
              'Date Formatting Test',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text(
              'Test Date: December 25, 1990',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 10),
            Text(
              'Formatted: $formattedDate',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            SizedBox(height: 20),
            Text(
              currentLocale.countryCode == 'US'
                  ? '✅ Using US format (MM/DD/YYYY)'
                  : '✅ Using International format (DD/MM/YYYY)',
              style: TextStyle(fontSize: 16, color: Colors.green),
            ),
            SizedBox(height: 30),
            Divider(),
            SizedBox(height: 20),
            Text(
              'Expected Results:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text('• India (en_IN): 25/12/1990'),
            Text('• US (en_US): 12/25/1990'),
            Text('• UK (en_GB): 25/12/1990'),
            Text('• France (fr_FR): 25/12/1990'),
          ],
        ),
      ),
    );
  }
}
