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
      latitude: 48.8583,
      longitude: 2.2945,
    );
    setState(() {
      _isAvailable = isAvailable;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('MapKit Lookaround Example'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isAvailable == null)
                const CircularProgressIndicator()
              else if (_isAvailable!)
                const SizedBox(
                  height: 300,
                  child: LookAroundPreview(
                    latitude: 48.8583,
                    longitude: 2.2945,
                  ),
                )
              else
                const Text('Look Around not available for this location.'),
            ],
          ),
        ),
      ),
    );
  }
}
