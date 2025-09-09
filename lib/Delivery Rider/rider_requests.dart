// lib/delivery_rider/rider_requests.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RiderRequests extends StatefulWidget {
  const RiderRequests({Key? key}) : super(key: key);

  @override
  State<RiderRequests> createState() => _RiderRequestsState();
}

class _RiderRequestsState extends State<RiderRequests> {
  final primary = const Color(0xFFD81B60);

  Future<void> _acceptOrder(String orderId) async {
    final riderId = FirebaseAuth.instance.currentUser?.uid;
    if (riderId == null) return;

    await FirebaseFirestore.instance.collection('orders').doc(orderId).update({
      'status': 'Accepted',
      'riderId': riderId,
      'acceptedAt': FieldValue.serverTimestamp(),
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Order accepted!")),
    );
  }

  Future<void> _rejectOrder(String orderId) async {
    await FirebaseFirestore.instance.collection('orders').doc(orderId).update({
      'status': 'Rejected',
      'rejectedAt': FieldValue.serverTimestamp(),
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Order rejected.")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Requests'),
        backgroundColor: Colors.white,
        foregroundColor: primary,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Motivational banner
          Container(
            width: double.infinity,
            color: primary.withOpacity(0.08),
            padding: const EdgeInsets.all(12),
            child: const Text(
              "“Every delivery is a step closer to your success 🚴‍♂️”",
              textAlign: TextAlign.center,
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => setState(() {}),
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('orders')
                    .where('status', isEqualTo: 'Pending')
                    .snapshots(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snap.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Center(
                      child: Text("No requests right now 👌"),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(12),
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemCount: docs.length,
                    itemBuilder: (context, i) {
                      final d = docs[i].data() as Map<String, dynamic>;
                      final id = docs[i].id;

                      return Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Restaurant + Status
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor:
                                            primary.withOpacity(0.15),
                                        child: const Icon(Icons.restaurant,
                                            color: Colors.pink),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        d['restaurantName'] ?? 'Restaurant',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade100,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text(
                                      "Pending",
                                      style: TextStyle(color: Colors.orange),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Order details
                              Text("Order ID: $id",
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.grey)),
                              Text("Total: \$${d['totalPrice'] ?? '0'}",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              if (d['pickupAddress'] != null)
                                Text("Pickup: ${d['pickupAddress']}",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                              if (d['deliveryAddress'] != null)
                                Text("Drop: ${d['deliveryAddress']}",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),

                              const SizedBox(height: 14),

                              // Action buttons
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () => _rejectOrder(id),
                                    icon: const Icon(Icons.close,
                                        color: Colors.red),
                                    label: const Text("Reject",
                                        style: TextStyle(color: Colors.red)),
                                  ),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primary,
                                    ),
                                    onPressed: () =>
                                        context.go('/rider/request-details',
                                            extra: id),
                                    icon: const Icon(Icons.remove_red_eye),
                                    label: const Text("View"),
                                  ),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                    ),
                                    onPressed: () => _acceptOrder(id),
                                    icon: const Icon(Icons.check),
                                    label: const Text("Accept"),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
