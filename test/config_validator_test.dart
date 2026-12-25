import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_hm_pri/core/security/config_validator.dart';
import 'package:vpn_hm_pri/domain/entities/vpn_server.dart';

void main() {
  group('ConfigValidator', () {
    test('enforces HTTPS-only non-loopback subscription URLs', () {
      expect(
        ConfigValidator.isValidSubscriptionUrl('https://sub.vpnhmpri.example/nodes.json'),
        isTrue,
      );
      expect(
        ConfigValidator.isValidSubscriptionUrl('http://sub.vpnhmpri.example/nodes.json'),
        isFalse,
      );
      expect(
        ConfigValidator.isValidSubscriptionUrl('https://localhost/nodes.json'),
        isFalse,
      );
      expect(
        ConfigValidator.isValidSubscriptionUrl('https://127.0.0.1/nodes.json'),
        isFalse,
      );
    });

    test('validates SPKI SHA-256 certificate pin format', () {
      expect(ConfigValidator.isValidSpkiPin(''), isTrue);
      expect(
        ConfigValidator.isValidSpkiPin(
          'sha256/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
        ),
        isTrue,
      );
      expect(ConfigValidator.isValidSpkiPin('md5/invalid'), isFalse);
    });

    test('validates ports, hosts, UUIDs, and servers strictly', () {
      expect(ConfigValidator.isValidPort(443), isTrue);
      expect(ConfigValidator.isValidPort(0), isFalse);
      expect(ConfigValidator.isValidPort(70000), isFalse);
      expect(ConfigValidator.isValidHost('de-fra-1.vpn.example'), isTrue);
      expect(ConfigValidator.isValidHost('bad host with space'), isFalse);

      const validVless = VpnServer(
        id: '1',
        name: 'DE',
        countryCode: 'DE',
        countryName: 'Germany',
        city: 'Frankfurt',
        host: 'de-fra-1.vpn.example',
        port: 443,
        protocol: VpnProtocol.vlessReality,
        credentials: <String, dynamic>{
          'uuid': '00000000-0000-4000-8000-000000000001',
        },
      );
      expect(ConfigValidator.isValidServer(validVless), isTrue);

      final invalidUuid = validVless.copyWith(
        credentials: <String, dynamic>{'uuid': 'not-a-uuid'},
      );
      expect(ConfigValidator.isValidServer(invalidUuid), isFalse);
    });
  });
}
