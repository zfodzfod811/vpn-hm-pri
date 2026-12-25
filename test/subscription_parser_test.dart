import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_hm_pri/data/parsers/subscription_parser.dart';
import 'package:vpn_hm_pri/domain/entities/vpn_server.dart';

void main() {
  group('SubscriptionParser', () {
    test('parses hierarchical Country -> City -> Node JSON', () {
      const jsonPayload = '''
      {
        "countries": [
          {
            "code": "DE",
            "name": "Germany",
            "cities": [
              {
                "name": "Frankfurt",
                "nodes": [
                  {
                    "id": "de-1",
                    "name": "Edge 01",
                    "host": "de.vpn.example",
                    "port": 443,
                    "protocol": "vless_reality",
                    "load": 15,
                    "credentials": {
                      "uuid": "00000000-0000-4000-8000-000000000001"
                    }
                  }
                ]
              }
            ]
          }
        ]
      }
      ''';

      final nodes = SubscriptionParser.parsePayload(jsonPayload);
      expect(nodes.length, 1);
      expect(nodes.first.countryCode, 'DE');
      expect(nodes.first.city, 'Frankfurt');
      expect(nodes.first.protocol, VpnProtocol.vlessReality);
      expect(nodes.first.loadPercent, 15);
    });

    test('parses Base64-encoded URI bundle and filters invalid nodes', () {
      const rawUris = '''
vless://00000000-0000-4000-8000-000000000001@de-fra-1.vpn.example:443?sni=www.cloudflare.com&flow=xtls-rprx-vision#DE-Frankfurt-01
hysteria2://secretPass@tr-ist-1.vpn.example:443?sni=tr-ist-1.vpn.example#TR-Istanbul-01
vless://bad-uuid@127.0.0.1:443#INVALID-LOOPBACK
''';
      final b64 = base64.encode(utf8.encode(rawUris));

      final nodes = SubscriptionParser.parsePayload(b64);
      expect(nodes.length, 2);
      expect(nodes.first.countryCode, 'DE');
      expect(nodes.last.protocol, VpnProtocol.hysteria2);
    });

    test('parses Clash-compatible YAML proxies', () {
      const yaml = '''
proxies:
  - name: "Trojan Node"
    type: trojan
    server: nl-ams-1.vpn.example
    port: 443
    password: strong-password
    sni: nl-ams-1.vpn.example
''';
      final nodes = SubscriptionParser.parsePayload(yaml);
      expect(nodes.length, 1);
      expect(nodes.first.protocol, VpnProtocol.trojan);
    });

    test('generates hardened sing-box JSON config with DoH and IPv6 block', () {
      const server = VpnServer(
        id: 'de-1',
        name: 'Frankfurt 01',
        countryCode: 'DE',
        countryName: 'Germany',
        city: 'Frankfurt',
        host: 'de.vpn.example',
        port: 443,
        protocol: VpnProtocol.vlessReality,
        credentials: <String, dynamic>{
          'uuid': '00000000-0000-4000-8000-000000000001',
          'sni': 'www.cloudflare.com',
        },
      );
      final configJson = server.toSingBoxConfigJson(
        dnsLeakProtection: true,
        blockIpv6Leaks: true,
      );
      final decoded = jsonDecode(configJson) as Map<String, dynamic>;
      final dnsServers =
          (decoded['dns'] as Map<String, dynamic>)['servers'] as List<dynamic>;
      expect(
        (dnsServers.first as Map<String, dynamic>)['address'],
        'https://1.1.1.1/dns-query',
      );
      expect(configJson.contains('::/0'), isTrue);
    });
  });
}
