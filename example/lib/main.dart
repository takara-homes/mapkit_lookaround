import 'package:flutter/material.dart';
import 'package:mapkit_lookaround/mapkit_lookaround.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool? _isAvailable;

  @override
  void initState() {
    super.initState();
    _checkAvailability();
  }

  Future<void> _checkAvailability() async {
    final isAvailable = await LookAroundPreview.isLookAroundAvailable(
      latitude: 36.35580,
      longitude: 139.08764,
    );
    setState(() {
      _isAvailable = isAvailable;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('MapKit Lookaround Example')),
        body: Stack(
          children: [
            // Main content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isAvailable == null)
                    const CircularProgressIndicator()
                  else if (!_isAvailable!)
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        'Look Around not available.\nRequires iOS 17+ or location not supported.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                ],
              ),
            ),

            // Look Around preview - positioned at bottom left
            if (_isAvailable == true)
              Positioned(
                bottom: 80,
                left: 16,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const LookAroundPreview(
                      latitude: 36.35580,
                      longitude: 139.08764,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
