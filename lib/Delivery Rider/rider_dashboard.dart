// lib/delivery_rider/rider_dashboard.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RiderDashboard extends ConsumerWidget {
  const RiderDashboard({Key? key}) : super(key: key);

  Future<String?> _getRiderName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    final doc =
        await FirebaseFirestore.instance.collection('riders').doc(user.uid).get();
    if (doc.exists && (doc.data() ?? {}).containsKey('name')) {
      return (doc.data() ?? {})['name'] as String?;
    }
    return user.email;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const primary = Color(0xFFD81B60); // Foodpanda pink
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.person, color: primary),
          onPressed: () => context.go('/rider/profile'),
        ),
        title: Row(
          children: [
            Image.asset('assets/logo.png', width: 36, height: 36),
            const SizedBox(width: 12),
            Text(
              'Rider Hub',
              style: TextStyle(color: primary, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            color: primary,
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              context.go('/');
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FutureBuilder<String?>(
            future: _getRiderName(),
            builder: (context, snap) {
              final name = (snap.connectionState == ConnectionState.done &&
                      snap.hasData)
                  ? snap.data
                  : null;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name != null ? 'Welcome, $name' : 'Welcome',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),

                  // Motivational Quote
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      '"Every delivery brings a smile – you’re making someone’s day brighter!"',
                      style: TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  Text(
                    'Ready to deliver?',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 20),

                  // 3 Vertical Action Cards
                  Expanded(
                    child: ListView(
                      children: [
                        _LongActionCard(
                          color: primary,
                          icon: Icons.delivery_dining,
                          label: 'Accept Requests',
                          onTap: () => context.go('/rider/requests'),
                        ),
                        _LongActionCard(
                          color: primary,
                          icon: Icons.map,
                          label: 'Live Map Navigation',
                          onTap: () => context.go('/rider/map'),
                        ),
                        _LongActionCard(
                          color: primary,
                          icon: Icons.update,
                          label: 'Update Delivery Status',
                          onTap: () => context.go('/rider/status'),
                        ),
                      ],
                    ),
                  ),

                  // Active Order Summary
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('orders')
                        .where('riderId',
                            isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                        .where('status',
                            whereIn: ['Accepted', 'Picked Up', 'On the Way'])
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      final doc = snapshot.data!.docs.first;
                      final data = doc.data() as Map<String, dynamic>;
                      return Container(
                        margin: const EdgeInsets.only(top: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: primary.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: primary.withOpacity(0.12)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.local_shipping,
                                color: Colors.pink),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Active: Order #${doc.id}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text(
                                      '${data['restaurantName'] ?? 'Restaurant'} → ${data['customerName'] ?? 'Customer'}',
                                      style: TextStyle(
                                          color: Colors.grey[700])),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: primary),
                              onPressed: () => context.go(
                                  '/rider/request-details',
                                  extra: doc.id),
                              child: const Text('Open'),
                            )
                          ],
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LongActionCard extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _LongActionCard({
    Key? key,
    required this.color,
    required this.icon,
    required this.label,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        elevation: 3,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: color.withOpacity(0.12),
                  child: Icon(icon, color: color, size: 30),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                const Icon(Icons.arrow_forward_ios,
                    size: 18, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
