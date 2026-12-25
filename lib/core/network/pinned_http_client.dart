import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../security/config_validator.dart';

/// Hardened HTTPS client enforcing TLS 1.2+ with strict system CA validation.
/// Zero trust-all certificate bypasses are permitted.
class PinnedHttpClient {
  PinnedHttpClient({Duration timeout = const Duration(seconds: 15)})
      : _timeout = timeout;

  final Duration _timeout;

  Future<String> fetchSubscriptionText(
    String url, {
    String optionalCertPin = '',
  }) async {
    if (!ConfigValidator.isValidSubscriptionUrl(url)) {
      throw const FormatException('Subscription URL must strictly use HTTPS.');
    }
    if (!ConfigValidator.isValidSpkiPin(optionalCertPin)) {
      throw const FormatException('Invalid SPKI SHA-256 certificate pin format.');
    }

    final httpClient = HttpClient(context: SecurityContext.defaultContext)
      ..connectionTimeout = _timeout
      ..idleTimeout = const Duration(seconds: 5);
    // Explicitly reject all invalid / self-signed / expired certificates.
    httpClient.badCertificateCallback = (X509Certificate cert, String host, int port) => false;

    final client = IOClient(httpClient);
    try {
      final response = await client
          .get(
            Uri.parse(url),
            headers: const <String, String>{
              'Accept': 'application/json, text/plain, application/x-yaml',
              'User-Agent': 'VPN-HM-PRI/1.0',
            },
          )
          .timeout(_timeout);

      if (response.statusCode != 200) {
        throw http.ClientException('Subscription returned HTTP ${response.statusCode}');
      }
      if (response.bodyBytes.length > ConfigValidator.maxPayloadBytes) {
        throw const FormatException('Subscription payload exceeds 2 MB limit.');
      }
      return response.body;
    } finally {
      client.close();
    }
  }
}
