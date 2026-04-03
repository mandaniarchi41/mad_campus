import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:uni_nav_pro/screens/tabs/home_tab.dart';
import 'package:uni_nav_pro/screens/tabs/map_tab.dart';
import 'package:uni_nav_pro/screens/tabs/profile_tab.dart';
import '../models/location_model.dart';

class MainDashboard extends StatefulWidget {
  const MainDashboard({Key? key}) : super(key: key);

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  int _currentIndex = 0;
  
  // Track destination if passed from Home Tab to Map Tab
  LocationModel? _pendingDestination;

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _navigateToMapWithDestination(LocationModel destination) {
    setState(() {
      _pendingDestination = destination;
      _currentIndex = 1; // 1 is the Map Tab index
    });
  }

  @override
  Widget build(BuildContext context) {
    // We use an IndexedStack to keep states alive (like the map)
    final List<Widget> pages = [
      HomeTab(onNavigateRequest: _navigateToMapWithDestination),
      MapTab(key: ValueKey(_pendingDestination?.id), initialDestination: _pendingDestination),
      const ProfileTab(),
    ];

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // Background Gradient (visible mostly on Home & Profile)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFF7FAFC), Color(0xFFEDF2F7)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
              ),
            ),
          ),
          
          IndexedStack(
            index: _currentIndex,
            children: pages,
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(icon: Icons.dashboard_rounded, label: 'Home', index: 0),
                _buildNavItem(icon: Icons.map_rounded, label: 'Navigate', index: 1),
                _buildNavItem(icon: Icons.person_rounded, label: 'Profile', index: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({required IconData icon, required String label, required int index}) {
    bool isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => _onTabTapped(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF673AB7).withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF673AB7) : Colors.grey[500],
              size: 26,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF673AB7),
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              )
            ]
          ],
        ),
      ),
    );
  }
}
