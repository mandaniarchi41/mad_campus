import 'package:flutter/material.dart';
import '../models/location_model.dart';

class LocationDetailsCard extends StatelessWidget {
  final LocationModel location;
  final VoidCallback onStartNav;
  final VoidCallback onClose;

  const LocationDetailsCard({
    Key? key,
    required this.location,
    required this.onStartNav,
    required this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 30, offset: const Offset(0, 10))]
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location.name,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF2D3748)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      location.description,
                      style: TextStyle(color: Colors.grey[600], fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                Container(
                  decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle),
                  child: IconButton(icon: const Icon(Icons.close_rounded, color: Colors.grey), onPressed: onClose),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Icon(Icons.directions_walk_rounded, color: Colors.grey, size: 20),
                const SizedBox(width: 8),
                const Text('Est. Distance: 350m', style: TextStyle(fontWeight: FontWeight.w600)),
                const Spacer(),
                const Icon(Icons.schedule_rounded, color: Colors.grey, size: 20),
                const SizedBox(width: 8),
                const Text('4 mins', style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF673AB7))),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF673AB7),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shadowColor: Colors.transparent, // Disable default shadow to use custom if needed or none
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: onStartNav,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.navigation_rounded),
                    SizedBox(width: 8),
                    Text('Start Navigation', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
