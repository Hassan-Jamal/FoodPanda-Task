// lib/delivery_rider/rider_request_details.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class RiderRequestDetails extends StatefulWidget {
  final String orderId;
  const RiderRequestDetails({Key? key, required this.orderId}) : super(key: key);

  @override
  State<RiderRequestDetails> createState() => _RiderRequestDetailsState();
}

class _RiderRequestDetailsState extends State<RiderRequestDetails> {
  bool _loading = false;

  Future<void> _acceptOrder() async {
    setState(() => _loading = true);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance.collection('orders').doc(widget.orderId).update({
      'status': 'Accepted',
      'riderId': uid,
      'acceptedAt': FieldValue.serverTimestamp(),
    });
    setState(() => _loading = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order accepted')));
    context.go('/rider/map', extra: widget.orderId);
  }

  Future<void> _rejectOrder() async {
    setState(() => _loading = true);
    await FirebaseFirestore.instance.collection('orders').doc(widget.orderId).update({
      'status': 'Rejected',
    });
    setState(() => _loading = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order rejected')));
    context.pop();
  }

  Future<void> _openMaps(double lat, double lng) async {
    final uri = Uri.parse('google.navigation:q=$lat,$lng');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      // Fallback to Google Maps web
      final webUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
      if (await canLaunchUrl(webUri)) await launchUrl(webUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFFD81B60);
    return Scaffold(
      appBar: AppBar(title: const Text('Request Details'), backgroundColor: Colors.white, foregroundColor: primary, elevation: 0),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('orders').doc(widget.orderId).get(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final data = snap.data!.data() as Map<String, dynamic>;
          final pickup = data['pickupLocation'] as Map<String, dynamic>?;
          final drop = data['deliveryLocation'] as Map<String, dynamic>?;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order #${widget.orderId}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 12),
                Text('Customer: ${data['customerName'] ?? '-'}'),
                Text('Total: \$${data['totalPrice'] ?? '-'}'),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    title: const Text('Pickup'),
                    subtitle: Text(pickup?['address'] ?? data['pickupAddress'] ?? '-'),
                    trailing: IconButton(
                      icon: const Icon(Icons.navigation),
                      onPressed: pickup != null ? () => _openMaps((pickup['lat'] ?? 0) + 0.0, (pickup['lng'] ?? 0) + 0.0) : null,
                    ),
                  ),
                ),
                Card(
                  child: ListTile(
                    title: const Text('Delivery'),
                    subtitle: Text(drop?['address'] ?? data['deliveryAddress'] ?? '-'),
                    trailing: IconButton(
                      icon: const Icon(Icons.navigation),
                      onPressed: drop != null ? () => _openMaps((drop['lat'] ?? 0) + 0.0, (drop['lng'] ?? 0) + 0.0) : null,
                    ),
                  ),
                ),
                const Spacer(),
                if (_loading) const Center(child: CircularProgressIndicator()),
                if (!_loading)
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _acceptOrder,
                          style: ElevatedButton.styleFrom(backgroundColor: primary),
                          child: const Text('Accept'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _rejectOrder,
                          child: const Text('Reject'),
                        ),
                      ),
                    ],
                  )
              ],
            ),
          );
        },
      ),
    );
  }
}
