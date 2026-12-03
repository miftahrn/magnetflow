import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class NetworkSpot {
  const NetworkSpot({
    required this.name,
    required this.category,
    required this.position,
    required this.distanceMeters,
    required this.wifi,
  });

  final String name;
  final String category;
  final LatLng position;
  final double distanceMeters;
  final bool wifi;
}

class LocationAccessException implements Exception {
  const LocationAccessException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NetworkSpotException implements Exception {
  const NetworkSpotException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class NetworkSpotService {
  NetworkSpotService({http.Client? client}) : _client = client ?? http.Client();

  static const _endpoints = [
    'https://ovp.dresel.systems/api-as/interpreter',
    'https://overpass-api.de/api/interpreter',
    'https://overpass.kumi.systems/api/interpreter',
  ];
  static const _requestTimeout = Duration(seconds: 20);
  final http.Client _client;

  void close() => _client.close();

  Future<Position> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationAccessException(
        'Layanan lokasi perangkat sedang nonaktif. Aktifkan lokasi lalu coba lagi.',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const LocationAccessException(
        'Izin lokasi belum diberikan. Izinkan akses lokasi di pengaturan aplikasi.',
      );
    }
    try {
      return await Geolocator.getCurrentPosition();
    } catch (error) {
      debugPrint('Gagal mendapatkan posisi perangkat (${error.runtimeType}).');
      throw const LocationAccessException(
        'Lokasi perangkat tidak dapat diperoleh. Periksa layanan lokasi lalu coba lagi.',
      );
    }
  }

  Future<List<NetworkSpot>> nearbySpots(Position position) async {
    final query = _buildQuery(position);
    Object? lastFailure;

    for (final endpoint in _endpoints) {
      try {
        final response = await _client
            .post(
              Uri.parse(endpoint),
              headers: const {
                'User-Agent': 'MagnetFlowLite/1.0 (Android; Flutter)',
                'Accept': 'application/json',
              },
              body: {'data': query},
            )
            .timeout(_requestTimeout);
        debugPrint(
          'Overpass ${Uri.parse(endpoint).host} returned HTTP ${response.statusCode}.',
        );
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw _OverpassHttpFailure(response.statusCode);
        }

        final decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic> || decoded['elements'] is! List) {
          throw const FormatException('Invalid Overpass JSON structure.');
        }
        return _parseElements(decoded['elements'] as List<dynamic>, position);
      } on TimeoutException {
        debugPrint('Overpass ${Uri.parse(endpoint).host} request timed out.');
        lastFailure = const _OverpassTimeoutFailure();
      } on http.ClientException catch (error) {
        debugPrint(
          'Overpass ${Uri.parse(endpoint).host} network request failed '
          '(${error.runtimeType}).',
        );
        lastFailure = error;
      } on _OverpassHttpFailure catch (error) {
        lastFailure = error;
      } on FormatException catch (error) {
        debugPrint(
          'Overpass ${Uri.parse(endpoint).host} returned invalid JSON '
          '(${error.runtimeType}).',
        );
        lastFailure = error;
      }
    }

    throw _toNetworkSpotException(lastFailure);
  }

  String _buildQuery(Position position) {
    const queryRadius = 4500;
    return '''
[out:json][timeout:15];
(
  node(around:$queryRadius,${position.latitude},${position.longitude})[amenity~"cafe|library|coworking_space|internet_cafe"];
  way(around:$queryRadius,${position.latitude},${position.longitude})[amenity~"cafe|library|coworking_space|internet_cafe"];
  relation(around:$queryRadius,${position.latitude},${position.longitude})[amenity~"cafe|library|coworking_space|internet_cafe"];
);
out center tags 30;
''';
  }

  List<NetworkSpot> _parseElements(List<dynamic> elements, Position position) {
    final spots = <NetworkSpot>[];
    for (final raw in elements) {
      if (raw is! Map<String, dynamic>) continue;
      final tags = raw['tags'];
      final tagMap = tags is Map<String, dynamic> ? tags : const {};
      final rawCenter = raw['center'];
      final center = rawCenter is Map<String, dynamic> ? rawCenter : raw;
      final latitude = center['lat'];
      final longitude = center['lon'];
      if (latitude is! num || longitude is! num) continue;

      final lat = latitude.toDouble();
      final lon = longitude.toDouble();
      final location = LatLng(lat, lon);
      final amenity = tagMap['amenity'] as String? ?? 'place';
      spots.add(
        NetworkSpot(
          name: tagMap['name'] as String? ?? 'Tempat tanpa nama',
          category: _categoryName(amenity),
          position: location,
          distanceMeters: Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            lat,
            lon,
          ),
          wifi:
              tagMap['internet_access'] == 'wlan' ||
              tagMap['internet_access'] == 'yes',
        ),
      );
    }
    spots.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return spots;
  }

  NetworkSpotException _toNetworkSpotException(Object? failure) {
    if (failure is _OverpassHttpFailure) {
      final status = failure.statusCode;
      final message = status >= 500
          ? 'Layanan pencarian tempat sedang bermasalah (HTTP $status). Peta tetap dapat digunakan.'
          : 'Permintaan pencarian tempat ditolak layanan (HTTP $status). Peta tetap dapat digunakan.';
      return NetworkSpotException(message, statusCode: status);
    }
    if (failure is _OverpassTimeoutFailure) {
      return const NetworkSpotException(
        'Pencarian tempat melewati batas waktu. Peta tetap dapat digunakan; coba lagi nanti.',
      );
    }
    if (failure is FormatException) {
      return const NetworkSpotException(
        'Respons pencarian tempat tidak dapat dibaca. Peta tetap dapat digunakan.',
      );
    }
    return const NetworkSpotException(
      'Tidak dapat terhubung ke layanan pencarian tempat. Peta tetap dapat digunakan; periksa koneksi lalu coba lagi.',
    );
  }

  String _categoryName(String category) => switch (category) {
    'cafe' => 'Kafe',
    'library' => 'Perpustakaan',
    'coworking_space' => 'Coworking',
    'internet_cafe' => 'Internet kafe',
    _ => 'Tempat umum',
  };
}

class _OverpassHttpFailure implements Exception {
  const _OverpassHttpFailure(this.statusCode);

  final int statusCode;
}

class _OverpassTimeoutFailure implements Exception {
  const _OverpassTimeoutFailure();
}
