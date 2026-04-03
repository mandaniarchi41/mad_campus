import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'models/location_model.dart';
import 'dart:ui';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:latlong2/latlong.dart' as ll;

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
    ll.LatLng userCenter = ll.LatLng(CampusData.userLocation.latitude, CampusData.userLocation.longitude);
    ll.LatLng? destCenter;
    if (widget.selectedDestination != null) {
      destCenter = ll.LatLng(widget.selectedDestination!.position.latitude, widget.selectedDestination!.position.longitude);
    }

    return fm.FlutterMap(
      options: fm.MapOptions(
        initialCenter: destCenter ?? userCenter,
        initialZoom: destCenter != null ? 18.0 : 16.5,
      ),
      children: [
        fm.TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.uni_nav_pro',
        ),
        if (widget.isNavigating && destCenter != null)
          fm.PolylineLayer(
            polylines: [
              fm.Polyline(
                points: [userCenter, destCenter],
                color: const Color(0xFF673AB7),
                strokeWidth: 6.0,
              ),
            ],
          ),
        fm.MarkerLayer(
          markers: [
            fm.Marker(
              point: userCenter,
              width: 50,
              height: 50,
              child: const Icon(Icons.my_location, color: Colors.blue, size: 40),
            ),
            ...CampusData.locations.map((loc) {
              bool isSelected = widget.selectedDestination?.id == loc.id;
              return fm.Marker(
                point: ll.LatLng(loc.position.latitude, loc.position.longitude),
                width: 40,
                height: 40,
                child: GestureDetector(
                  onTap: () => widget.onMarkerTapped(loc),
                  child: Icon(
                    Icons.location_on, 
                    color: isSelected ? Colors.red : Colors.deepPurple, 
                    size: isSelected ? 40 : 30,
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ],
    );
  }
}
