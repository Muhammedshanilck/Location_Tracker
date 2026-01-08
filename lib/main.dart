import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

void
main() {
  runApp(
    const MyApp(),
  );
}

class MyApp
    extends
        StatelessWidget {
  const MyApp({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LocationTrackerScreen(),
    );
  }
}

class LocationTrackerScreen
    extends
        StatefulWidget {
  const LocationTrackerScreen({
    super.key,
  });

  @override
  State<
    LocationTrackerScreen
  >
  createState() => _LocationTrackerScreenState();
}

class _LocationTrackerScreenState
    extends
        State<
          LocationTrackerScreen
        > {
  GoogleMapController? _mapController;
  StreamSubscription<
    Position
  >?
  _positionStream;

  Marker? _userMarker;
  final List<
    LatLng
  >
  _pathPoints = [];

  bool _isTracking = false;

  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<
    void
  >
  _initializeLocation() async {
    bool permissionGranted = await _requestPermission();
    if (!permissionGranted) return;

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Geolocator.openLocationSettings();
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(
      () {
        _userMarker = _buildMarker(
          position,
        );
      },
    );

    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(
          position.latitude,
          position.longitude,
        ),
        16,
      ),
    );
  }

  Future<
    bool
  >
  _requestPermission() async {
    var status = await Permission.location.request();
    if (status.isDenied ||
        status.isPermanentlyDenied) {
      openAppSettings();
      return false;
    }
    return true;
  }


  void _startTracking() async {
    if (_isTracking) return;

    bool permissionGranted = await _requestPermission();
    if (!permissionGranted) return;

    setState(
      () {
        _isTracking = true;
        _pathPoints.clear();
      },
    );

    _positionStream =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.bestForNavigation,
            distanceFilter: 5,
          ),
        ).listen(
          (
            Position position,
          ) {
            LatLng latLng = LatLng(
              position.latitude,
              position.longitude,
            );

            setState(
              () {
                _pathPoints.add(
                  latLng,
                );
                _userMarker = _buildMarker(
                  position,
                );
              },
            );

            _mapController?.animateCamera(
              CameraUpdate.newLatLng(
                latLng,
              ),
            );
          },
        );
  }

  void _stopTracking() {
    _positionStream?.cancel();
    _positionStream = null;

    setState(
      () {
        _isTracking = false;
      },
    );
  }

  Marker _buildMarker(
    Position position,
  ) {
    return Marker(
      markerId: const MarkerId(
        'user',
      ),
      position: LatLng(
        position.latitude,
        position.longitude,
      ),
      icon: BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueBlue,
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: const CameraPosition(
              target: LatLng(
                0,
                0,
              ),
              zoom: 2,
            ),
            onMapCreated:
                (
                  controller,
                ) {
                  _mapController = controller;
                },
            markers:
                _userMarker !=
                    null
                ? {
                    _userMarker!,
                  }
                : {},
            polylines:
                _pathPoints.length >
                    1
                ? {
                    Polyline(
                      polylineId: const PolylineId(
                        'movement_path',
                      ),
                      points: _pathPoints,
                      color: Colors.blue,
                      width: 5,
                    ),
                  }
                : {},
            zoomControlsEnabled: true,
            compassEnabled: true,
            myLocationEnabled: false,
          ),

          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  16,
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.all(
                  12,
                ),
                child: Center(
                  child: Text(
                    'Real-Time Location',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _isTracking
                      ? null
                      : _startTracking,
                  icon: const Icon(
                    Icons.play_arrow,
                  ),
                  label: const Text(
                    'Start Tracking',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _isTracking
                      ? _stopTracking
                      : null,
                  icon: const Icon(
                    Icons.stop,
                  ),
                  label: const Text(
                    'Stop Tracking',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
