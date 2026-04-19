// Test file to verify date format detection
// Run this to see what pattern your device is using

import 'package:intl/intl.dart';

void main() {
  print("=== Date Format Detection Test ===\n");

  // Get the device's date pattern
  final String? pattern = DateFormat.yMd().pattern;
  print("Detected pattern: $pattern");

  // Determine which format will be used
  if (pattern != null && pattern.startsWith('M')) {
    print("Format: MM/DD/YYYY (US style)");
    print("Example: 12/25/1990");
  } else {
    print("Format: DD/MM/YYYY (International style)");
    print("Example: 25/12/1990");
  }

  print("\n=== Test with Sample Dates ===\n");

  // Test dates
  List<DateTime> testDates = [
    DateTime(1990, 12, 25), // December 25, 1990
    DateTime(2000, 1, 5), // January 5, 2000
    DateTime(1995, 7, 15), // July 15, 1995
  ];

  for (var date in testDates) {
    String formatted = formatDateByLocale(date);
    print("Date: ${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}");
    print("Formatted: $formatted\n");
  }

  print("=== Pattern Examples ===\n");
  print("US patterns (will use MM/DD/YYYY):");
  print("  - M/d/y");
  print("  - MM/dd/yyyy");
  print("  - M/d/yyyy\n");

  print("International patterns (will use DD/MM/YYYY):");
  print("  - d/M/y");
  print("  - dd/MM/yyyy");
  print("  - d/M/yyyy");
  print("  - dd/MM/yy\n");

  print("Your device is using: ${pattern ?? 'default (dd/MM/yyyy)'}");
}

// This is the actual implementation from account_info_controller.dart
String formatDateByLocale(DateTime date) {
  try {
    // Use intl package to get the actual date format pattern
    final String datePattern = DateFormat.yMd().pattern ?? 'dd/MM/yyyy';

    // Check if pattern starts with 'M' (US format)
    if (datePattern.startsWith('M')) {
      // US format: MM/DD/YYYY
      return DateFormat('MM/dd/yyyy').format(date);
    } else {
      // International format: DD/MM/YYYY
      return DateFormat('dd/MM/yyyy').format(date);
    }
  } catch (e) {
    print("Error formatting date by locale: $e");
    return DateFormat('dd/MM/yyyy').format(date);
  }
}
