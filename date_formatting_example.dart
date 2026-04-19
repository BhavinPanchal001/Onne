// Example demonstrating locale-based date formatting
// This shows how dates are formatted differently based on device locale

import 'dart:io';
import 'package:intl/intl.dart';

void main() {
  // Example date: December 25, 1990
  DateTime exampleDate = DateTime(1990, 12, 25);

  print("=== Locale-Based Date Formatting Example ===\n");

  // Simulate US locale
  print("US Locale (en_US):");
  print("Format: MM/DD/YYYY");
  print("Output: ${DateFormat('MM/dd/yyyy').format(exampleDate)}");
  print("Example: 12/25/1990\n");

  // Simulate UK/Other locales
  print("UK/Other Locales:");
  print("Format: DD/MM/YYYY");
  print("Output: ${DateFormat('dd/MM/yyyy').format(exampleDate)}");
  print("Example: 25/12/1990\n");

  // Show current device locale
  print("Current Device Locale: ${Platform.localeName}");

  // Show what format would be used
  String currentFormat =
      Platform.localeName.startsWith('en_US') ? "MM/DD/YYYY (US Format)" : "DD/MM/YYYY (International Format)";
  print("Format being used: $currentFormat\n");

  // Additional examples
  print("=== More Date Examples ===\n");

  List<DateTime> dates = [
    DateTime(2000, 1, 1), // January 1, 2000
    DateTime(1995, 7, 15), // July 15, 1995
    DateTime(1988, 3, 30), // March 30, 1988
  ];

  for (var date in dates) {
    print("Date: ${date.toString().split(' ')[0]}");
    print("  US Format:    ${DateFormat('MM/dd/yyyy').format(date)}");
    print("  Other Format: ${DateFormat('dd/MM/yyyy').format(date)}");
    print("");
  }

  print("=== Implementation in Account Info Controller ===\n");
  print("""
The formatDateByLocale() method:
1. Detects device locale using Platform.localeName
2. Returns MM/DD/YYYY for en_US locale
3. Returns DD/MM/YYYY for all other locales
4. Has error handling with fallback to DD/MM/YYYY

Usage:
- When loading user profile data
- When user selects date from date picker
- Automatically formats based on device settings
  """);
}

// This is the actual implementation used in the app
String formatDateByLocale(DateTime date) {
  try {
    final String locale = Platform.localeName;

    if (locale.startsWith('en_US')) {
      // US format: MM/DD/YYYY
      return DateFormat('MM/dd/yyyy').format(date);
    } else {
      // Default format for other locales: DD/MM/YYYY
      return DateFormat('dd/MM/yyyy').format(date);
    }
  } catch (e) {
    print("Error formatting date by locale: $e");
    return DateFormat('dd/MM/yyyy').format(date);
  }
}
