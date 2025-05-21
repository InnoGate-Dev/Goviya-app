import 'package:flutter/material.dart';

class BleDevice {
  final String name;
  final String id;
  final int rssi;
  final bool isConnected;

  BleDevice({
    required this.name,
    required this.id,
    required this.rssi,
    this.isConnected = false,
  });
}

class BleDeviceList extends StatelessWidget {
  final List<BleDevice> devices;
  final Function(BleDevice) onConnect;

  const BleDeviceList({
    super.key,
    required this.devices,
    required this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: devices.length,
      itemBuilder: (context, index) {
        final device = devices[index];

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 3,
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Icon(Icons.bluetooth, color: device.isConnected ? Colors.green : Colors.blue),
            title: Text(device.name.isNotEmpty ? device.name : 'Unknown Device',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ID: ${device.id}', style: const TextStyle(fontSize: 12)),
                Text('RSSI: ${device.rssi} dBm', style: const TextStyle(fontSize: 12)),
              ],
            ),

          ),
        );
      },
    );
  }
}

class BleDeviceScreen extends StatefulWidget {
  const BleDeviceScreen({super.key});

  @override
  State<BleDeviceScreen> createState() => _BleDeviceScreenState();
}

class _BleDeviceScreenState extends State<BleDeviceScreen> {
  List<BleDevice> _devices = [
    BleDevice(name: 'SmartWatch', id: '00:11:22:33:44:55', rssi: -45),
    BleDevice(name: 'Fitness Band', id: '11:22:33:44:55:66', rssi: -60),
    BleDevice(name: '', id: '22:33:44:55:66:77', rssi: -80),
    BleDevice(name: 'SmartWatch', id: '00:11:22:33:44:55', rssi: -45),
    BleDevice(name: 'Fitness Band', id: '11:22:33:44:55:66', rssi: -60),
    BleDevice(name: '', id: '22:33:44:55:66:77', rssi: -80),
    BleDevice(name: 'SmartWatch', id: '00:11:22:33:44:55', rssi: -45),
    BleDevice(name: 'Fitness Band', id: '11:22:33:44:55:66', rssi: -60),
    BleDevice(name: '', id: '22:33:44:55:66:77', rssi: -80),
    BleDevice(name: 'SmartWatch', id: '00:11:22:33:44:55', rssi: -45),
    BleDevice(name: 'Fitness Band', id: '11:22:33:44:55:66', rssi: -60),
    BleDevice(name: '', id: '22:33:44:55:66:77', rssi: -80),
    BleDevice(name: 'SmartWatch', id: '00:11:22:33:44:55', rssi: -45),
    BleDevice(name: 'Fitness Band', id: '11:22:33:44:55:66', rssi: -60),
    BleDevice(name: '', id: '22:33:44:55:66:77', rssi: -80),
    BleDevice(name: 'SmartWatch', id: '00:11:22:33:44:55', rssi: -45),
    BleDevice(name: 'Fitness Band', id: '11:22:33:44:55:66', rssi: -60),
    BleDevice(name: '', id: '22:33:44:55:66:77', rssi: -80),
  ];

  void _handleConnect(BleDevice device) {
    setState(() {
      _devices = _devices.map((d) {
        if (d.id == device.id) {
          return BleDevice(name: d.name, id: d.id, rssi: d.rssi, isConnected: true);
        }
        return d;
      }).toList();
    });

    // Add actual BLE connection logic here
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Connecting to ${device.name.isEmpty ? "Unknown Device" : device.name}...')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BleDeviceList(
        devices: _devices,
        onConnect: _handleConnect,
      ),
    );
  }
}