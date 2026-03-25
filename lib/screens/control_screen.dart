import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class ControlScreen extends StatefulWidget {
  final BluetoothDevice device;
  const ControlScreen({super.key, required this.device});

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  BluetoothCharacteristic? _controlCharacteristic;
  bool _ready = false;
  String _status = "Discovering ESP32 services...";

  // Must match the ESP32 code exactly
  final Guid serviceUuid =
  Guid("12345678-1234-1234-1234-1234567890ab");
  final Guid characteristicUuid =
  Guid("abcd1234-5678-1234-5678-abcdef123456");

  @override
  void initState() {
    super.initState();
    _discoverServices();
  }

  Future<void> _discoverServices() async {
    try {
      final services = await widget.device.discoverServices();

      for (final service in services) {
        if (service.uuid == serviceUuid) {
          for (final characteristic in service.characteristics) {
            if (characteristic.uuid == characteristicUuid) {
              setState(() {
                _controlCharacteristic = characteristic;
                _ready = true;
                _status = "Connected to ESP32. Ready to send commands.";
              });
              return;
            }
          }
        }
      }

      setState(() {
        _status = "Control characteristic not found.";
      });
    } catch (e) {
      setState(() {
        _status = "Service discovery failed: $e";
      });
    }
  }

  Future<void> _sendCommand(String cmd, String label) async {
    if (_controlCharacteristic == null) {
      setState(() {
        _status = "Characteristic not ready.";
      });
      return;
    }

    try {
      await _controlCharacteristic!.write(
        utf8.encode(cmd),
        withoutResponse: false,
      );

      setState(() {
        _status = "Sent: $label ($cmd)";
      });
    } catch (e) {
      setState(() {
        _status = "Failed to send $label ($cmd): $e";
      });
    }
  }

  Widget _controlButton({
    required String text,
    required String command,
    double width = 130,
    double height = 58,
  }) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: _ready ? () => _sendCommand(command, text) : null,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 15),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final deviceName = widget.device.platformName.isNotEmpty
        ? widget.device.platformName
        : widget.device.remoteId.str;

    return Scaffold(
      appBar: AppBar(
        title: Text("Wagon Control - $deviceName"),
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
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _controlButton(
                      text: "Manual On",
                      command: "M",
                    ),
                    const SizedBox(width: 16),
                    _controlButton(
                      text: "Manual Off",
                      command: "N",
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _controlButton(
                      text: "Follow On",
                      command: "O",
                    ),
                    const SizedBox(width: 16),
                    _controlButton(
                      text: "Follow Off",
                      command: "P",
                    ),
                  ],
                ),

                const Spacer(),

                _controlButton(
                  text: "Forward",
                  command: "F",
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _controlButton(
                      text: "Left",
                      command: "L",
                    ),
                    const SizedBox(width: 16),
                    _controlButton(
                      text: "Stop",
                      command: "S",
                    ),
                    const SizedBox(width: 16),
                    _controlButton(
                      text: "Right",
                      command: "R",
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                _controlButton(
                  text: "Backward",
                  command: "B",
                ),

                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}