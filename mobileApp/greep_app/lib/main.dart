import 'package:flutter/material.dart';
import 'device_link.dart';
import 'scan_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'BLE Controller',
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: ControlPage(),
      );
}

class ControlPage extends StatefulWidget {
  ControlPage({super.key});
  final DeviceLink link = FakeLink(); // swap for the real HM-20 class later
  @override
  State<ControlPage> createState() => _ControlPageState();
}

class _ControlPageState extends State<ControlPage> {
  final List<String> log = [];

  Future<void> _send(String cmd) async {
    await widget.link.send(cmd);
    setState(() => log.insert(0, 'Sent: $cmd'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BLE Controller'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bluetooth_searching),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ScanPage()),
            ),
          ),
        ],
      ), 
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ValueListenableBuilder<bool>(
          valueListenable: widget.link.connected,
          builder: (context, isConnected, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Icon(Icons.circle, size: 14, color: isConnected ? Colors.green : Colors.red),
                const SizedBox(width: 8),
                Text(isConnected ? 'Connected' : 'Disconnected'),
                const Spacer(),
                FilledButton(
                  onPressed: isConnected ? widget.link.disconnect : widget.link.connect,
                  child: Text(isConnected ? 'Disconnect' : 'Connect'),
                ),
              ]),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: isConnected ? () => _send('LED_ON\n') : null,
                child: const Text('Command 1 (LED_ON)'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: isConnected ? () => _send('LED_OFF\n') : null,
                child: const Text('Command 2 (LED_OFF)'),
              ),
              const Divider(height: 32),
              Expanded(
                child: ListView(children: [for (final l in log) Text(l)]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}