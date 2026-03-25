import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import 'control_screen.dart';

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  final List<ScanResult> _results = [];
  bool _scanning = false;
  StreamSubscription<List<ScanResult>>? _scanSubscription;

  @override
  void initState() {
    super.initState();
    _startScan();
  }

  @override
  void dispose() {
    _scanSubscription?.cancel();
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();
  }

  Future<void> _startScan() async {
    setState(() {
      _results.clear();
      _scanning = true;
    });

    await _requestPermissions();
    await FlutterBluePlus.stopScan();

    await _scanSubscription?.cancel();
    _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      final filtered = <ScanResult>[];

      for (final r in results) {
        final name = r.device.platformName.trim();

        // Adjust this if your ESP32 name is different
        if (name.isNotEmpty && name.contains("WagonESP32")) {
          filtered.add(r);
        }
      }

      setState(() {
        _results
          ..clear()
          ..addAll(filtered);
      });
    });

    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 8));

    if (mounted) {
      setState(() {
        _scanning = false;
      });
    }
  }

  Future<void> _connect(ScanResult r) async {
    final device = r.device;

    try {
      await FlutterBluePlus.stopScan();
      await device.connect(
        timeout: const Duration(seconds: 10),
        autoConnect: false,
      );
    } catch (_) {
      // Ignore if already connected or partially connected
    }

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ControlScreen(device: device),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Connect to Wagon"),
        actions: [
          IconButton(
            onPressed: _scanning ? null : _startScan,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0B132B),
              Color(0xFF1C2541),
              Color(0xFF3A506B),
              Color(0xFF5BC0BE),
            ],
          ),
        ),
        child: _results.isEmpty
            ? Center(
          child: Text(
            _scanning
                ? "Scanning for WagonESP32..."
                : "No ESP32 found. Tap refresh.",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
            ),
          ),
        )
            : ListView.builder(
          itemCount: _results.length,
          itemBuilder: (_, i) {
            final r = _results[i];
            final name = r.device.platformName.isNotEmpty
                ? r.device.platformName
                : "(unknown)";

            return Card(
              margin: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              child: ListTile(
                title: Text(name),
                subtitle: Text(r.device.remoteId.str),
                trailing: ElevatedButton(
                  onPressed: () => _connect(r),
                  child: const Text("Connect"),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}