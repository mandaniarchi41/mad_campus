import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

class ARScreen extends StatefulWidget {
  final String destinationName;

  const ARScreen({Key? key, required this.destinationName}) : super(key: key);

  @override
  State<ARScreen> createState() => _ARScreenState();
}

class _ARScreenState extends State<ARScreen> with SingleTickerProviderStateMixin {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInit = false;
  bool _cameraError = false;
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _controller = CameraController(_cameras![0], ResolutionPreset.max);
        await _controller!.initialize();
        if (mounted) {
          setState(() {
            _isInit = true;
          });
        }
      } else {
        setState(() { _cameraError = true; });
      }
    } catch (e) {
      debugPrint("Camera Error: $e");
      if (mounted) {
        setState(() { _cameraError = true; });
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(12)),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_isInit && _controller != null) 
              CameraPreview(_controller!)
          else if (_cameraError)
              Container(
                color: const Color(0xFF1E1E2C), 
                child: const Center(
                  child: Text('Camera Access Denied/Unavailable\n(Simulating AR Environment)', 
                  textAlign: TextAlign.center, 
                  style: TextStyle(color: Colors.white70, fontSize: 18))
                )
              )
          else 
              Container(color: Colors.black, child: const Center(child: CircularProgressIndicator(color: Colors.white))),
              
          // Dark Filter over camera for glowing effect visibility
          Container(color: Colors.black.withOpacity(0.3)),
              
          // Simulated AR Overlay Content
          Positioned(
            bottom: 120,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _animController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, 15 * _animController.value),
                      child: child,
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: const Color(0xFF673AB7).withOpacity(0.8), blurRadius: 40, spreadRadius: 10)
                      ]
                    ),
                    child: const Icon(
                      Icons.keyboard_double_arrow_up_rounded,
                      color: Color(0xFFD0BCFF),
                      size: 160,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: const Color(0xFF673AB7).withOpacity(0.5), width: 2),
                    boxShadow: [BoxShadow(color: const Color(0xFF673AB7).withOpacity(0.3), blurRadius: 20)]
                  ),
                  child: Text(
                    'Move forward 50m to ${widget.destinationName}',
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
