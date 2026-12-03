import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../data/services/network_spot_service.dart';
import '../widgets/page_theme.dart';

class NetworkSpotsPage extends StatefulWidget {
  const NetworkSpotsPage({super.key});

  @override
  State<NetworkSpotsPage> createState() => _NetworkSpotsPageState();
}

class _NetworkSpotsPageState extends State<NetworkSpotsPage> {
  static const _accentColor = Color(0xFF00B8D9);

  final _service = NetworkSpotService();
  Position? _position;
  List<NetworkSpot> _spots = [];
  bool _loadingLocation = true;
  bool _loadingSpots = false;
  String? _locationError;
  String? _placesError;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  @override
  void dispose() {
    _service.close();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _loadingLocation = true;
      _locationError = null;
      _placesError = null;
    });

    late final Position position;
    try {
      position = await _service.currentPosition();
    } on LocationAccessException catch (error) {
      if (!mounted) return;
      setState(() {
        _locationError = error.message;
        _loadingLocation = false;
      });
      return;
    } catch (error) {
      debugPrint('Gagal mendapatkan lokasi perangkat (${error.runtimeType}).');
      if (!mounted) return;
      setState(() {
        _locationError = 'Lokasi perangkat tidak dapat diperoleh. Periksa layanan lokasi dan izin aplikasi.';
        _loadingLocation = false;
      });
      return;
    }

    if (!mounted) return;
    setState(() {
      _position = position;
      _loadingLocation = false;
    });
    await _loadSpots(position);
  }

  Future<void> _loadSpots(Position position) async {
    setState(() {
      _loadingSpots = true;
      _placesError = null;
    });
    try {
      final spots = await _service.nearbySpots(position);
      if (!mounted) return;
      setState(() => _spots = spots);
    } on NetworkSpotException catch (error) {
      if (!mounted) return;
      setState(() => _placesError = error.message);
    } catch (error) {
      debugPrint('Pencarian tempat gagal (${error.runtimeType}).');
      if (!mounted) return;
      setState(() {
        _placesError = 'Pencarian tempat gagal. Peta tetap dapat digunakan; coba lagi nanti.';
      });
    } finally {
      if (mounted) setState(() => _loadingSpots = false);
    }
  }

  Future<void> _retryPlaces() async {
    final position = _position;
    if (position == null) {
      await _refresh();
      return;
    }
    await _loadSpots(position);
  }

  @override
  Widget build(BuildContext context) {
    return PageTheme(
      accentColor: _accentColor,
      child: Builder(
        builder: (context) {
          final position = _position;
          final colorScheme = Theme.of(context).colorScheme;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Network Spots',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const Text('Tempat umum di sekitar Anda'),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Perbarui lokasi dan tempat',
                      onPressed: _loadingLocation || _loadingSpots
                          ? null
                          : _refresh,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
              ),
              if (position == null && _loadingLocation)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (position == null)
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_off_outlined, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            _locationError ??
                                'Lokasi perangkat belum tersedia.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: _refresh,
                            icon: const Icon(Icons.my_location),
                            label: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: Column(
                    children: [
                      if (_loadingLocation || _loadingSpots)
                        const LinearProgressIndicator(minHeight: 2),
                      if (_locationError != null)
                        _NetworkErrorCard(
                          message: _locationError!,
                          onRetry: _refresh,
                        ),
                      if (_placesError != null)
                        _NetworkErrorCard(
                          message: _placesError!,
                          onRetry: _loadingSpots ? null : _retryPlaces,
                        ),
                      SizedBox(
                        height: 245,
                        child: FlutterMap(
                          options: MapOptions(
                            initialCenter: LatLng(
                              position.latitude,
                              position.longitude,
                            ),
                            initialZoom: 14,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName:
                                  'com.magnetflow.magnetflow_lite',
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: LatLng(
                                    position.latitude,
                                    position.longitude,
                                  ),
                                  width: 42,
                                  height: 42,
                                  child: Icon(
                                    Icons.my_location,
                                    color: colorScheme.primary,
                                    size: 34,
                                  ),
                                ),
                                ..._spots.map(
                                  (spot) => Marker(
                                    point: spot.position,
                                    width: 38,
                                    height: 38,
                                    child: Icon(
                                      Icons.location_on,
                                      color: colorScheme.error,
                                      size: 34,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const RichAttributionWidget(
                              attributions: [
                                TextSourceAttribution(
                                  '© OpenStreetMap contributors',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Tempat sekitar (${_spots.length})',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              '${position.latitude.toStringAsFixed(3)}, ${position.longitude.toStringAsFixed(3)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: _loadingSpots && _spots.isEmpty
                            ? const Center(
                                child: Text(
                                  'Mencari tempat di sekitar Anda...',
                                ),
                              )
                            : _spots.isEmpty
                            ? const Center(
                                child: Text(
                                  'Belum ada tempat yang tercatat dekat sini.',
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  0,
                                  12,
                                  12,
                                ),
                                itemCount: _spots.length,
                                itemBuilder: (context, index) {
                                  final spot = _spots[index];
                                  final distance = spot.distanceMeters < 1000
                                      ? '${spot.distanceMeters.round()} m'
                                      : '${(spot.distanceMeters / 1000).toStringAsFixed(1)} km';
                                  return Card(
                                    child: ListTile(
                                      leading: const CircleAvatar(
                                        child: Icon(Icons.place_outlined),
                                      ),
                                      title: Text(spot.name),
                                      subtitle: Text(
                                        '${spot.category} · Wi-Fi ${spot.wifi ? 'tercatat di OpenStreetMap' : 'tidak diketahui'}',
                                      ),
                                      trailing: Text(distance),
                                    ),
                                  );
                                },
                              ),
                      ),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(12, 0, 12, 10),
                        child: Text(
                          'Data tempat dari OpenStreetMap. Ketersediaan Wi-Fi tidak dijamin.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _NetworkErrorCard extends StatelessWidget {
  const _NetworkErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.errorContainer,
    margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
    child: ListTile(
      dense: true,
      leading: const Icon(Icons.cloud_off_outlined),
      title: Text(message),
      trailing: IconButton(
        tooltip: 'Coba lagi',
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
      ),
    ),
  );
}
