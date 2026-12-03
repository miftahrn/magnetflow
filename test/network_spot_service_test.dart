import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:magnetflow/data/services/network_spot_service.dart';

Position _testPosition() => Position(
  longitude: -0.1278,
  latitude: 51.5074,
  timestamp: DateTime.utc(2025),
  accuracy: 5,
  altitude: 0,
  altitudeAccuracy: 1,
  heading: 0,
  headingAccuracy: 1,
  speed: 0,
  speedAccuracy: 0,
);

void main() {
  test(
    'POSTs form-encoded Overpass QL and falls back after primary failure',
    () async {
      final requests = <http.Request>[];
      final service = NetworkSpotService(
        client: MockClient((request) async {
          requests.add(request);
          if (request.url.host == 'ovp.dresel.systems') {
            return http.Response('temporarily unavailable', 502);
          }
          return http.Response(
            jsonEncode({
              'elements': [
                {
                  'type': 'node',
                  'lat': 51.508,
                  'lon': -0.128,
                  'tags': {
                    'amenity': 'cafe',
                    'name': 'Example Cafe',
                    'internet_access': 'wlan',
                  },
                },
              ],
            }),
            200,
          );
        }),
      );
      addTearDown(service.close);

      final spots = await service.nearbySpots(_testPosition());

      expect(requests, hasLength(2));
      expect(requests[0].method, 'POST');
      expect(requests.map((request) => request.url.host), [
        'ovp.dresel.systems',
        'overpass-api.de',
      ]);
      expect(requests.map((request) => request.url.path), [
        '/api-as/interpreter',
        '/api/interpreter',
      ]);
      for (final request in requests) {
        expect(request.url.path, contains('/interpreter'));
        expect(request.headers['user-agent'], contains('MagnetFlowLite'));
        expect(request.headers['accept'], 'application/json');
        expect(
          request.headers['content-type'],
          startsWith('application/x-www-form-urlencoded'),
        );
        expect(request.bodyFields.keys, ['data']);
        expect(request.bodyFields['data'], contains('[out:json][timeout:15]'));
        expect(request.bodyFields['data'], contains('amenity~"cafe|library'));
        expect(request.bodyFields['data'], contains('out center tags 30;'));
      }
      expect(spots.single.name, 'Example Cafe');
      expect(spots.single.wifi, isTrue);
    },
  );

  test('does not contact fallback when primary returns valid JSON', () async {
    var requestCount = 0;
    final service = NetworkSpotService(
      client: MockClient((_) async {
        requestCount++;
        return http.Response(jsonEncode({'elements': []}), 200);
      }),
    );
    addTearDown(service.close);

    final spots = await service.nearbySpots(_testPosition());

    expect(spots, isEmpty);
    expect(requestCount, 1);
  });

  test('returns an Indonesian error with the final HTTP status', () async {
    final service = NetworkSpotService(
      client: MockClient((request) async {
        return http.Response(
          'unavailable',
          request.url.host == 'overpass-api.de' ? 400 : 503,
        );
      }),
    );
    addTearDown(service.close);

    await expectLater(
      service.nearbySpots(_testPosition()),
      throwsA(
        isA<NetworkSpotException>()
            .having((error) => error.statusCode, 'statusCode', 503)
            .having((error) => error.message, 'message', contains('HTTP 503')),
      ),
    );
  });
}
