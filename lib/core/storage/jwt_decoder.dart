import 'dart:convert';

/// Decodes JWT claims without external dependencies to evaluate token expiry.
class JwtDecoder {
  JwtDecoder._();

  static Map<String, dynamic>? decodePayload(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final normalized = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final json = jsonDecode(decoded);
      if (json is Map<String, dynamic>) {
        return json;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Returns true when the token is malformed, missing `exp`, or expires within [threshold].
  static bool isExpiringSoon(
    String? token, {
    Duration threshold = const Duration(seconds: 30),
  }) {
    if (token == null || token.isEmpty) return true;
    final payload = decodePayload(token);
    if (payload == null) return true;
    final exp = payload['exp'];
    if (exp is! num) return true;
    final expiryMs = exp.toInt() * 1000;
    final cutoffMs =
        DateTime.now().millisecondsSinceEpoch + threshold.inMilliseconds;
    return expiryMs <= cutoffMs;
  }
}
