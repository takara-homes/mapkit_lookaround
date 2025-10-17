import 'package:flutter/material.dart';
import 'package:mapkit_lookaround/mapkit_lookaround.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('MapKit Lookaround Example')),
        body: const Center(
          child: SizedBox(
            height: 300,
            child: LookAroundPreview(latitude: 37.3348, longitude: -122.0089),
          ),
        ),
      ),
    );
  }
}
