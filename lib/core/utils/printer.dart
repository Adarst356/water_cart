import 'dart:convert';
import 'package:flutter/foundation.dart';

mixin SupabasePrinter {

  void printRequest({
    required String method,
    required String endpoint,
    Map<String, dynamic>? body,
  }) {
    if (!kDebugMode) return;

    print("╔═╣ Request ║ $method");
    print("║");
    print("║  $endpoint");
    print("║");

    if (body != null) {
      print(
          "║═╣ Body ║══════════════════════════════════════════════════════");

      const encoder = JsonEncoder.withIndent('  ');
      print(encoder.convert(body));
    }

    print(
        "╚══════════════════════════════════════════════════════════════");
  }

  void printResponse(dynamic response) {
    if (!kDebugMode) return;

    print("╔═╣ Response");
    print("║");

    const encoder = JsonEncoder.withIndent('  ');
    print(encoder.convert(response));

    print(
        "╚══════════════════════════════════════════════════════════════");
  }

  void printError(dynamic error) {
    if (!kDebugMode) return;

    print("╔═╣ Error");
    print(error);
    print(
        "╚══════════════════════════════════════════════════════════════");
  }
}