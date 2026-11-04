import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';

class PageKiblat extends StatefulWidget {
  const PageKiblat({super.key});
  @override
  State<PageKiblat> createState() => _PageKiblatState();
}

class _PageKiblatState extends State<PageKiblat> {
  static const double _kaabaLat = 21.4225;
  static const double _kaabaLon = 39.8262;
  Position? _position;
  String? _error;
  bool _loading = true;
  double? _bearing;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    setState(() { _loading = true; _error = null; });
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) throw Exception('Aktifkan GPS/lokasi perangkat terlebih dahulu.');
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        throw Exception('Izin lokasi diperlukan untuk menghitung arah kiblat.');
      }
      final position = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
      if (!mounted) return;
      setState(() {
        _position = position;
        _bearing = _calculateBearing(position.latitude, position.longitude);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString().replaceFirst('Exception: ', ''); _loading = false; });
    }
  }

  double _calculateBearing(double lat, double lon) {
    final phi1 = lat * math.pi / 180;
    final phi2 = _kaabaLat * math.pi / 180;
    final delta = (_kaabaLon - lon) * math.pi / 180;
    final y = math.sin(delta);
    final x = math.cos(phi1) * math.tan(phi2) - math.sin(phi1) * math.cos(delta);
    return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Arah Kiblat', style: TextStyle(fontWeight: FontWeight.bold))),
      body: Center(
        child: _loading
            ? const CircularProgressIndicator()
            : _error != null
                ? Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.location_off_rounded, size: 52, color: Colors.orange),
                    const SizedBox(height: 12), Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 16), FilledButton.icon(onPressed: _loadLocation, icon: const Icon(Icons.refresh), label: const Text('Coba lagi')),
                  ]))
                : StreamBuilder<CompassEvent>(
                    stream: FlutterCompass.events,
                    builder: (context, snapshot) {
                      final heading = snapshot.data?.heading;
                      if (heading == null) {
                        return const Padding(padding: EdgeInsets.all(24), child: Text('Sensor kompas tidak tersedia pada perangkat ini. Coba gunakan perangkat yang memiliki sensor magnetometer.', textAlign: TextAlign.center));
                      }
                      final rotation = ((_bearing! - heading) * math.pi / 180);
                      return ListView(padding: const EdgeInsets.all(24), children: [
                        const Text('Arahkan bagian atas ponsel mengikuti panah menuju Ka’bah.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
                        const SizedBox(height: 28),
                        Container(
                          width: 270, height: 270,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFFEAF0E4), border: Border.all(color: const Color(0xFF526B45), width: 5)),
                          child: Stack(alignment: Alignment.center, children: [
                            const Positioned(top: 14, child: Text('U', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF526B45), fontSize: 18))),
                            Transform.rotate(angle: rotation, child: const Icon(Icons.navigation_rounded, size: 150, color: Color(0xFF526B45))),
                            const CircleAvatar(radius: 25, backgroundColor: Colors.white, child: Icon(Icons.mosque_rounded, color: Color(0xFF526B45), size: 27)),
                          ]),
                        ),
                        const SizedBox(height: 24),
                        Center(child: Text('${_bearing!.toStringAsFixed(1)}° dari utara', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF263326)))),
                        const SizedBox(height: 8),
                        Center(child: Text('Kompas perangkat: ${heading.toStringAsFixed(1)}°', style: const TextStyle(color: Colors.black54))),
                        const SizedBox(height: 18),
                        Card(child: Padding(padding: const EdgeInsets.all(16), child: Text('Lokasi: ${_position!.latitude.toStringAsFixed(5)}, ${_position!.longitude.toStringAsFixed(5)}\n\nCatatan: jauhkan ponsel dari magnet, casing magnetik, dan benda elektronik. Kalibrasikan kompas dengan menggerakkan ponsel membentuk angka 8.', style: const TextStyle(height: 1.5)))),
                        TextButton.icon(onPressed: _loadLocation, icon: const Icon(Icons.my_location), label: const Text('Perbarui lokasi')),
                      ]);
                    },
                  ),
      ),
    );
  }
}
