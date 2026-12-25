import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vpn_hm_pri/features/servers/data/github_sync_service.dart';
import 'package:vpn_hm_pri/features/servers/data/server_repository.dart';
import 'package:vpn_hm_pri/features/servers/models/subscription_payload.dart';

class _InMemorySyncStore implements EncryptedSyncStore {
  final Map<String, String> _data = <String, String>{};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async {
    _data[key] = value;
  }
}

String _validPayloadJson({
  String version = '2026.12.25-1',
  String nodeId = 'de-fra-01',
  String city = 'Frankfurt',
  String host = 'de-fra-1.vpn.example',
}) =>
    jsonEncode(<String, dynamic>{
      'version': version,
      'updated_at': '2026-12-25T09:50:00Z',
      'ttl_seconds': 10800,
      'nodes': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': nodeId,
          'name': '$city Edge 01',
          'country_code': 'DE',
          'country': 'Germany',
          'city': city,
          'protocol': 'vless',
          'host': host,
          'port': 443,
          'load': 20,
          'credentials': <String, dynamic>{
            'uuid': '00000000-0000-4000-8000-000000000001',
          },
        },
      ],
    });

void main() {
  const repoUrl =
      'https://raw.githubusercontent.com/example/vpn-nodes/main/public/servers.json';

  group('SubscriptionPayload schema validation', () {
    test('accepts valid schema and sanitizes fields', () {
      final raw = _validPayloadJson();
      final payload = SubscriptionPayload.parseAndValidate(raw);
      expect(payload.version, '2026.12.25-1');
      expect(payload.ttlSeconds, 10800);
      expect(payload.nodes.length, 1);
      expect(payload.nodes.first.countryCode, 'DE');
    });

    test('rejects missing version, invalid ttl, duplicate IDs, and injections', () {
      expect(
        () => SubscriptionPayload.parseAndValidate(
          jsonEncode(<String, dynamic>{
            'updated_at': '2026-12-25T09:50:00Z',
            'ttl_seconds': 10800,
            'nodes': <dynamic>[],
          }),
        ),
        throwsFormatException,
      );

      expect(
        () => SubscriptionPayload.parseAndValidate(
          jsonEncode(<String, dynamic>{
            'version': '1',
            'updated_at': '2026-12-25T09:50:00Z',
            'ttl_seconds': 5, // below minimum 60
            'nodes': <dynamic>[],
          }),
        ),
        throwsFormatException,
      );

      final duplicateJson = jsonEncode(<String, dynamic>{
        'version': '1',
        'updated_at': '2026-12-25T09:50:00Z',
        'ttl_seconds': 3600,
        'nodes': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'dup-1',
            'country_code': 'DE',
            'country': 'Germany',
            'city': 'Berlin',
            'protocol': 'trojan',
            'host': 'de-1.vpn.example',
            'port': 443,
            'credentials': <String, dynamic>{'password': 'secret'},
          },
          <String, dynamic>{
            'id': 'dup-1',
            'country_code': 'DE',
            'country': 'Germany',
            'city': 'Berlin',
            'protocol': 'trojan',
            'host': 'de-2.vpn.example',
            'port': 443,
            'credentials': <String, dynamic>{'password': 'secret'},
          },
        ],
      });
      expect(
        () => SubscriptionPayload.parseAndValidate(duplicateJson),
        throwsFormatException,
      );

      final injectionJson = jsonEncode(<String, dynamic>{
        'version': '1',
        'updated_at': '2026-12-25T09:50:00Z',
        'ttl_seconds': 3600,
        'nodes': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'bad-1',
            'country_code': 'DE',
            'country': '<script>alert(1)</script>',
            'city': 'Berlin',
            'protocol': 'trojan',
            'host': 'de-1.vpn.example',
            'port': 443,
            'credentials': <String, dynamic>{'password': 'secret'},
          },
        ],
      });
      expect(
        () => SubscriptionPayload.parseAndValidate(injectionJson),
        throwsFormatException,
      );
    });

    test('rejects SHA-256 checksum mismatch', () {
      final raw = _validPayloadJson();
      expect(
        () => SubscriptionPayload.parseAndValidate(
          raw,
          expectedSha256Hex:
              '0000000000000000000000000000000000000000000000000000000000000000',
        ),
        throwsFormatException,
      );
    });
  });

  group('GitHubSyncService conditional HTTP & fallback cache', () {
    test('handles 200 -> ETag stored -> 304 Not Modified cleanly', () async {
      final store = _InMemorySyncStore();
      final bodyV1 = _validPayloadJson();
      final shaV1 = sha256.convert(utf8.encode(bodyV1)).toString();
      var callCount = 0;
      String? sentIfNoneMatch;
      String? sentIfModifiedSince;

      final client = MockClient((http.Request req) async {
        callCount++;
        if (callCount == 1) {
          return http.Response(
            bodyV1,
            200,
            headers: <String, String>{
              'etag': '"etag-v1"',
              'last-modified': 'Fri, 25 Dec 2026 09:50:00 GMT',
              'x-checksum-sha256': shaV1,
            },
          );
        }
        sentIfNoneMatch = req.headers['If-None-Match'];
        sentIfModifiedSince = req.headers['If-Modified-Since'];
        return http.Response('', 304);
      });

      final service = GitHubSyncService(store: store, httpClient: client);

      final first = await service.syncFromGitHub(
        repoUrl,
        pingNewOrChanged: false,
      );
      expect(first.status, SyncOutcomeStatus.updated);
      expect(first.nodes.length, 1);
      expect(first.metadata.etag, '"etag-v1"');
      expect(first.diff?.added, 1);

      final second = await service.syncFromGitHub(
        repoUrl,
        pingNewOrChanged: false,
      );
      expect(second.status, SyncOutcomeStatus.notModified);
      expect(sentIfNoneMatch, '"etag-v1"');
      expect(sentIfModifiedSince, 'Fri, 25 Dec 2026 09:50:00 GMT');
      expect(second.nodes.length, 1);
    });

    test('preserves last known-good cache on SHA-256 mismatch and server error', () async {
      final store = _InMemorySyncStore();
      final bodyV1 = _validPayloadJson(nodeId: 'good-node-1');
      var step = 0;

      final client = MockClient((http.Request req) async {
        step++;
        if (step == 1) {
          return http.Response(bodyV1, 200, headers: <String, String>{
            'etag': '"v1"',
          });
        }
        if (step == 2) {
          return http.Response(
            _validPayloadJson(nodeId: 'tampered-node'),
            200,
            headers: const <String, String>{
              'x-checksum-sha256':
                  'ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff',
            },
          );
        }
        return http.Response('Internal Error', 500);
      });

      final service = GitHubSyncService(store: store, httpClient: client);

      final initial = await service.syncFromGitHub(repoUrl, pingNewOrChanged: false);
      expect(initial.status, SyncOutcomeStatus.updated);

      final tampered = await service.syncFromGitHub(repoUrl, pingNewOrChanged: false);
      expect(tampered.status, SyncOutcomeStatus.rejected);
      expect(tampered.nodes.single.id, 'good-node-1');

      final failed = await service.syncFromGitHub(repoUrl, pingNewOrChanged: false);
      expect(failed.status, SyncOutcomeStatus.networkError);
      expect(failed.nodes.single.id, 'good-node-1');
    });

    test('computes diff and flags activeNodeRemoved without dropping tunnel', () async {
      final store = _InMemorySyncStore();
      var step = 0;
      final client = MockClient((http.Request req) async {
        step++;
        if (step == 1) {
          return http.Response(_validPayloadJson(nodeId: 'old-node'), 200);
        }
        return http.Response(
          _validPayloadJson(version: '2026.12.25-2', nodeId: 'new-node'),
          200,
        );
      });

      final service = GitHubSyncService(store: store, httpClient: client);
      final repo = ServerRepository(syncService: service);

      await repo.syncNow(repoUrl, force: true, pingNewOrChanged: false);
      final second = await repo.syncNow(
        repoUrl,
        force: true,
        currentlyConnectedNodeId: 'old-node',
        pingNewOrChanged: false,
      );
      expect(second.diff?.added, 1);
      expect(second.diff?.removed, 1);
      expect(repo.latest?.activeNodeRemoved, isTrue);
      expect(repo.latest?.grouped.containsKey('Germany'), isTrue);
      expect(repo.latest?.grouped['Germany']?.containsKey('Frankfurt'), isTrue);

      repo.dispose();
    });
  });
}
