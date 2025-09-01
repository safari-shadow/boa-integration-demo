import 'dart:convert';

class JsonServices {
  /// Decodes a JWT and returns a map with header, payload, and signature.
  static Map<String, dynamic> decodeJWT(String token) {
    final parts = token.split('.');
    if (parts.length != 3) {
      throw Exception('Invalid JWT: expected 3 parts');
    }

    String normalize(String str) => base64Url.normalize(str);
    String decodeBase64(String str) =>
        utf8.decode(base64Url.decode(normalize(str)));

    final header = json.decode(decodeBase64(parts[0]));
    final payload = json.decode(decodeBase64(parts[1]));

    return {'header': header, 'payload': payload, 'signature': parts[2]};
  }

  static Map<String, dynamic> decodePareq(String pareq) {
    try {
      String normalizedInput = base64Url.normalize(pareq);
      final bytes = base64Url.decode(normalizedInput);
      return json.decode(utf8.decode(bytes)) as Map<String, dynamic>;
    } catch (e) {
      print('Error decoding PAREQ: $e');
      return {};
    }
  }
}
