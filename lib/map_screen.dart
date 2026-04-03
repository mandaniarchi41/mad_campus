import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'models/location_model.dart';
import 'dart:ui';

class MapScreen extends StatefulWidget {
  final LocationModel? selectedDestination;
  final bool isNavigating;
  final Function(LocationModel) onMarkerTapped;

  const MapScreen({
    Key? key,
    this.selectedDestination,
    this.isNavigating = false,
    required this.onMarkerTapped,
  }) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _updateCamera();
  }

  @override
  void didUpdateWidget(covariant MapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDestination != widget.selectedDestination ||
        oldWidget.isNavigating != widget.isNavigating) {
      _updateCamera();
    }
  }

  void _updateCamera() {
    if (_mapController == null) return;
    
    if (widget.selectedDestination != null) {
      if (widget.isNavigating) {
        // Zoom to show both start and destination
        LatLngBounds bounds;
        LatLng p1 = CampusData.userLocation;
        LatLng p2 = widget.selectedDestination!.position;
        if (p1.latitude > p2.latitude && p1.longitude > p2.longitude) {
          bounds = LatLngBounds(southwest: p2, northeast: p1);
        } else if (p1.latitude > p2.latitude) {
          bounds = LatLngBounds(
              southwest: LatLng(p2.latitude, p1.longitude),
              northeast: LatLng(p1.latitude, p2.longitude));
        } else if (p1.longitude > p2.longitude) {
          bounds = LatLngBounds(
              southwest: LatLng(p1.latitude, p2.longitude),
              northeast: LatLng(p2.latitude, p1.longitude));
        } else {
          bounds = LatLngBounds(southwest: p1, northeast: p2);
        }
        _mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80));
      } else {
        _mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(widget.selectedDestination!.position, 18.0)
        );
      }
    } else {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(CampusData.userLocation, 16.5)
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isUnsupported = kIsWeb || 
        defaultTargetPlatform == TargetPlatform.windows || 
        defaultTargetPlatform == TargetPlatform.linux || 
        defaultTargetPlatform == TargetPlatform.macOS;

    if (isUnsupported) {
      return _buildOfflineFallback();
    }

    Set<Marker> markers = {
      Marker(
        markerId: const MarkerId('user_loc'),
        position: CampusData.userLocation,
        infoWindow: const InfoWindow(title: 'You are here'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      )
    };

    for (var loc in CampusData.locations) {
      markers.add(
        Marker(
          markerId: MarkerId(loc.id),
          position: loc.position,
          infoWindow: InfoWindow(title: loc.name, snippet: loc.description),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            widget.selectedDestination?.id == loc.id ? BitmapDescriptor.hueRed : BitmapDescriptor.hueViolet
          ),
          onTap: () => widget.onMarkerTapped(loc),
        ),
      );
    }

    Set<Polyline> polylines = {};
    if (widget.isNavigating && widget.selectedDestination != null) {
      polylines.add(
        Polyline(
          polylineId: const PolylineId('route_primary'),
          points: [CampusData.userLocation, widget.selectedDestination!.position],
          color: const Color(0xFF673AB7),
          width: 6,
          geodesic: true,
          patterns: [PatternItem.dash(30), PatternItem.gap(15)],
        ),
      );
    }

    return GoogleMap(
      onMapCreated: _onMapCreated,
      initialCameraPosition: const CameraPosition(
        target: CampusData.userLocation,
        zoom: 16.5,
      ),
      markers: markers,
      polylines: polylines,
      myLocationEnabled: false,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: false,
    );
  }

  Widget _buildOfflineFallback() {
    return Container(
      decoration: const BoxDecoration(
         gradient: LinearGradient(
           colors: [Color(0xFFE2E2E2), Color(0xFFC9D6FF)],
           begin: Alignment.topLeft,
           end: Alignment.bottomRight,
         ),
      ),
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 50),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.5),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.7), width: 1.5),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.indigo.withOpacity(0.1)),
                    padding: const EdgeInsets.all(20),
                    child: const Icon(Icons.location_off_rounded, size: 60, color: Colors.indigo),
                  ),
                  const SizedBox(height: 24),
                  const Text('Offline Mode Active', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.indigo)),
                  const SizedBox(height: 12),
                  const Text('Simulating map navigation visually\nbecause real-time tiles are unsupported.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
                  if (widget.selectedDestination != null) ...[
                     const SizedBox(height: 32),
                     Container(
                       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                       decoration: BoxDecoration(color: Colors.indigo, borderRadius: BorderRadius.circular(20)),
                       child: Column(
                         children: [
                           Text(widget.selectedDestination!.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
                           if (widget.isNavigating)
                             const Padding(
                               padding: EdgeInsets.only(top: 8.0),
                               child: Text('Routing...', style: TextStyle(color: Colors.white70)),
                             ),
                         ],
                       ),
                     )
                  ]
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
