import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'map_screen.dart';
import 'models/location_model.dart';
import 'widgets/search_bar.dart';
import 'widgets/location_card.dart';
import 'ar_screen.dart'; 

import 'package:flutter_tts/flutter_tts.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const UniNavProApp());
}

class UniNavProApp extends StatelessWidget {
  const UniNavProApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniNav Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF673AB7),
        scaffoldBackgroundColor: const Color(0xFFF7FAFC),
        fontFamily: 'Inter',
      ),
      home: const NavigationHome(),
    );
  }
}

class NavigationHome extends StatefulWidget {
  const NavigationHome({Key? key}) : super(key: key);

  @override
  State<NavigationHome> createState() => _NavigationHomeState();
}

class _NavigationHomeState extends State<NavigationHome> with SingleTickerProviderStateMixin {
  LocationModel? _selectedDestination;
  bool _isNavigating = false;
  final FlutterTts flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _initTts();
  }
  
  Future<void> _initTts() async {
    await flutterTts.setLanguage("en-US");
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setVolume(1.0);
    await flutterTts.setPitch(1.0);
  }

  void _onLocationSelected(LocationModel loc) {
    setState(() {
      _selectedDestination = loc;
      _isNavigating = false;
    });
  }

  void _startNavigation() {
    setState(() {
      _isNavigating = true;
    });
    flutterTts.speak('Navigation started. Navigating to ${_selectedDestination!.name}. Continue straight for 100 meters.');
  }

  void _cancelNavigation() {
    setState(() {
      _isNavigating = false;
      _selectedDestination = null;
    });
    flutterTts.stop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          MapScreen(
            selectedDestination: _selectedDestination,
            isNavigating: _isNavigating,
            onMarkerTapped: _onLocationSelected,
          ),
          
          // Gradient fading app bar area
          Positioned(
            top: 0, left: 0, right: 0,
            height: 120,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white.withOpacity(0.8), Colors.white.withOpacity(0.0)],
                  )
                ),
              ),
            ),
          ),
          
          // Search Bar or Navigation Header
          Positioned(
             top: MediaQuery.of(context).padding.top + 10,
             left: 20, right: 20,
             child: !_isNavigating 
                 ? CustomSearchBar(onSelected: _onLocationSelected)
                 : _buildNavHeader(),
          ),

          // Chips for Quick Access
          if (!_isNavigating)
             Positioned(
               top: MediaQuery.of(context).padding.top + 80,
               left: 0, right: 0,
               child: SizedBox(
                 height: 40,
                 child: ListView.builder(
                   padding: const EdgeInsets.symmetric(horizontal: 20),
                   scrollDirection: Axis.horizontal,
                   itemCount: CampusData.locations.length,
                   itemBuilder: (context, idx) {
                     final loc = CampusData.locations[idx];
                     return Padding(
                       padding: const EdgeInsets.only(right: 10),
                       child: ActionChip(
                         avatar: const Icon(Icons.place_rounded, size: 16),
                         label: Text(loc.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                         backgroundColor: Colors.white.withOpacity(0.9),
                         elevation: 2,
                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                         onPressed: () => _onLocationSelected(loc),
                       ),
                     );
                   }
                 )
               )
             ),

          // AR Button & Current Location
          Positioned(
            right: 20,
            bottom: _isNavigating ? 300 : (_selectedDestination != null ? 240 : 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!_isNavigating)
                  FloatingActionButton(
                    heroTag: 'ar_btn',
                    backgroundColor: const Color(0xFF673AB7),
                    foregroundColor: Colors.white,
                    mini: true,
                    elevation: 4,
                    onPressed: () {
                      if (_selectedDestination == null) {
                         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select destination first!')));
                         return;
                      }
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ARScreen(destinationName: _selectedDestination!.name)));
                    },
                    child: const Icon(Icons.view_in_ar_rounded),
                  ),
                const SizedBox(height: 15),
                FloatingActionButton(
                  heroTag: 'loc_btn',
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF673AB7),
                  elevation: 4,
                  onPressed: () {},
                  child: const Icon(Icons.my_location_rounded),
                ),
              ],
            ),
          ),
          
          // Bottom Navigation Card or Draggable Sheet
          if (_selectedDestination != null && !_isNavigating)
            Positioned(
              left: 0, right: 0, bottom: 0,
              child: LocationDetailsCard(
                location: _selectedDestination!,
                onStartNav: _startNavigation,
                onClose: _cancelNavigation,
              ),
            ),

          if (_isNavigating)
             _buildInteractiveBottomSheet(),
        ],
      ),
    );
  }

  Widget _buildNavHeader() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF673AB7).withOpacity(0.85),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.navigation_rounded, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text('Navigating to ${_selectedDestination!.name}', 
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInteractiveBottomSheet() {
    return DraggableScrollableSheet(
      initialChildSize: 0.35,
      minChildSize: 0.2,
      maxChildSize: 0.6,
      builder: (BuildContext context, ScrollController scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, -5))]
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: Container(
                  width: 40, height: 5,
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
                )
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.turn_right_rounded, color: Colors.blue, size: 32),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Turn right', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text('In 50m, turn right at the courtyard.', style: TextStyle(color: Colors.grey, fontSize: 16)),
                      ],
                    ),
                  )
                ],
              ),
              const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Divider()),
              const ListTile(
                leading: Icon(Icons.straight_rounded),
                title: Text('Continue straight for 100m', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
              const ListTile(
                leading: Icon(Icons.turn_left_rounded),
                title: Text('Turn left near fountain', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))
                ),
                onPressed: _cancelNavigation, 
                icon: const Icon(Icons.close_rounded), 
                label: const Text('End Route', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))
              )
            ],
          ),
        );
      },
    );
  }
}
