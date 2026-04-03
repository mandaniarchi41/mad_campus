import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocationModel {
  final String id;
  final String name;
  final LatLng position;
  final String description;
  final String category;

  const LocationModel({
    required this.id,
    required this.name,
    required this.position,
    required this.description,
    required this.category,
  });
}

class CampusData {
  static const LatLng userLocation = LatLng(37.422131, -122.084801); // Mock User Location
  
  static const List<LocationModel> locations = [
    LocationModel(
      id: "class_a",
      name: "Classroom A",
      position: LatLng(37.4225, -122.0841),
      description: "Main building, 1st Floor",
      category: "Classroom"
    ),
    LocationModel(
      id: "library",
      name: "Library",
      position: LatLng(37.4218, -122.0853),
      description: "Quiet study area & books",
      category: "Facility"
    ),
    LocationModel(
      id: "admin",
      name: "Admin Office",
      position: LatLng(37.4229, -122.0850),
      description: "Registration & Enquiries",
      category: "Office"
    ),
    LocationModel(
      id: "science",
      name: "Science Lab",
      position: LatLng(37.4215, -122.0845),
      description: "North Wing, Room 302",
      category: "Lab"
    ),
  ];
}
