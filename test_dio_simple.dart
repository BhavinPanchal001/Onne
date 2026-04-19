// import 'package:dio/dio.dart';
// import 'dart:convert';

// void main() async {
//   print("Testing Dio basic functionality...");

//   try {
//     final dio = Dio(BaseOptions(
//       connectTimeout: Duration(seconds: 30),
//       receiveTimeout: Duration(seconds: 30),
//       sendTimeout: Duration(seconds: 30),
//     ));

//     print("Dio instance created successfully");

//     // Test a simple GET request
//     final response = await dio.get('https://httpbin.org/get');
//     print("Test GET request successful: ${response.statusCode}");

//     dio.close();
//     print("Dio test completed successfully!");
//   } catch (e) {
//     print("Dio test failed: $e");
//   }
// }
