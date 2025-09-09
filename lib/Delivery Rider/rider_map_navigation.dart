// lib/Delivery Rider/rider_map_navigation.dart
import 'package:flutter/material.dart';

class RiderMapNavigation extends StatefulWidget {
  final String orderId;
  final String riderId;
  final String pickupAddress;
  final String dropAddress;

  const RiderMapNavigation({
    Key? key,
    required this.orderId,
    required this.riderId,
    required this.pickupAddress,
    required this.dropAddress,
  }) : super(key: key);

  @override
  State<RiderMapNavigation> createState() => _RiderMapNavigationState();
}

class _RiderMapNavigationState extends State<RiderMapNavigation> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Delivery Route"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.pink,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green, width: 2),
                ),
                child: Center(
                  child: ListTile(
                    leading: const Icon(Icons.store, color: Colors.green, size: 40),
                    title: const Text(
                      "Pickup Location",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(widget.pickupAddress),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue, width: 2),
                ),
                child: const Center(
                  child: ListTile(
                    leading: Icon(Icons.directions_bike, color: Colors.blue, size: 40),
                    title: Text(
                      "You (Rider)",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("On the way"),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.red, width: 2),
                ),
                child: Center(
                  child: ListTile(
                    leading: const Icon(Icons.home, color: Colors.red, size: 40),
                    title: const Text(
                      "Delivery Location",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(widget.dropAddress),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // TODO: Update order status in backend
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text("Start Delivery"),
            ),
            const SizedBox(height: 12),
            const Text(
              "“Every ride brings you closer to success 🚴‍♂️💨”",
              style: TextStyle(fontStyle: FontStyle.italic, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
