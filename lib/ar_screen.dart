import 'package:flutter/material.dart';

class ARScreen extends StatelessWidget {
  final String destinationName;
  const ARScreen({Key? key, required this.destinationName}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
             const Icon(Icons.keyboard_double_arrow_up_rounded, color: Colors.greenAccent, size: 100),
             const SizedBox(height: 20),
             Text('AR Mode Placeholder\nTarget: $destinationName', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 20)),
          ],
        ),
      )
    );
  }
}
