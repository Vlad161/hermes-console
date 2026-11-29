import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Manages secure storage for Cloudflare Access headers associated with connections.
class CloudflareAccessStorage {
  final FlutterSecureStorage _storage;

  CloudflareAccessStorage() : _storage = const FlutterSecureStorage();

  static String _key(String connectionId) => 'cf_access_headers_$connectionId';

  /// Reads Cloudflare Access headers for a given connection ID.
  /// Returns a map of headers, or an empty map if no headers are found.
  Future<Map<String, String>> readCloudflareAccessHeaders(String connectionId) async {
    final jsonString = await _storage.read(key: _key(connectionId));
    if (jsonString == null || jsonString.isEmpty) {
      return {};
    }
    try {
      final Map<String, dynamic> decoded = jsonDecode(jsonString);
      return decoded.map((key, value) => MapEntry(key, value.toString()));
    } catch (e) {
      // Handle potential decoding errors
      print('Error decoding Cloudflare Access headers: $e');
      return {};
    }
  }

  /// Writes Cloudflare Access headers for a given connection ID.
  Future<void> writeCloudflareAccessHeaders(String connectionId, Map<String, String> headers) {
    final jsonString = jsonEncode(headers);
    return _storage.write(key: _key(connectionId), value: jsonString);
  }

  /// Deletes Cloudflare Access headers for a given connection ID.
  Future<void> deleteCloudflareAccessHeaders(String connectionId) {
    return _storage.delete(key: _key(connectionId));
  }
}
