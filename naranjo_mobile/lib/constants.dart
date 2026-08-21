import 'package:flutter_dotenv/flutter_dotenv.dart';

String get host {
  try {
    if (dotenv.isInitialized) {
      return dotenv.env['HOST'] ?? 'https://dummyjson.com';
    }
  } catch (_) {}
  return 'https://dummyjson.com';
}