import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:food_panda/model/core_models.dart' as models;
import 'package:food_panda/providers/auth_provider.dart';

class OrderListScreen extends ConsumerStatefulWidget {
  const OrderListScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends ConsumerState<OrderListScreen> {
  String? _restaurantId;

  @override
  void initState() {
    super.initState();
    _loadRestaurantId();
  }

  Future<void> _loadRestaurantId() async {
    final userProfile =
        await ref.read(authRepositoryProvider).getCurrentUserProfile();
    if (userProfile?.role == models.UserRole.restaurant_owner) {
      final query = await FirebaseFirestore.instance
          .collection('restaurants')
          .where('ownerId', isEqualTo: userProfile!.id)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        setState(() {
          _restaurantId = query.docs.first.id;
        });
      }
    }
  }

  Future<void> _updateOrderStatus(
      String orderId, models.OrderStatus newStatus) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({'status': newStatus.name});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order status updated to ${newStatus.name}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating order: $e')),
      );
    }
  }

  String _getStatusColor(models.OrderStatus status) {
    switch (status) {
      case models.OrderStatus.placed:
        return 'orange';
      case models.OrderStatus.accepted:
        return 'blue';
      case models.OrderStatus.preparing:
        return 'purple';
      case models.OrderStatus.onTheWay:
        return 'green';
      case models.OrderStatus.delivered:
        return 'green';
      case models.OrderStatus.cancelled:
        return 'red';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_restaurantId == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('restaurantId', isEqualTo: _restaurantId)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final orders = snapshot.data?.docs
                  .map((doc) =>
                      models.Order.fromMap(doc.data() as Map<String, dynamic>))
                  .toList() ??
              [];

          if (orders.isEmpty) {
            return const Center(
              child: Text('No orders found'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: ExpansionTile(
                  title: Text('Order #${order.id.substring(0, 8)}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total: \$${order.total.toStringAsFixed(2)}'),
                      Text('Status: ${order.status.name}'),
                      Text(
                          'Date: ${order.createdAt.toString().substring(0, 16)}'),
                    ],
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order Items:',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 8),
                          ...order.items.map((item) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                    '• ${item.quantity}x Item ${item.menuItemId}'),
                              )),
                          const SizedBox(height: 16),
                          Text(
                            'Delivery Address:',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(order.deliveryAddress),
                          const SizedBox(height: 16),
                          Text(
                            'Order Summary:',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                              'Subtotal: \$${order.subtotal.toStringAsFixed(2)}'),
                          Text(
                              'Delivery Fee: \$${order.deliveryFee.toStringAsFixed(2)}'),
                          Text('Total: \$${order.total.toStringAsFixed(2)}'),
                          const SizedBox(height: 16),
                          if (order.status == models.OrderStatus.placed)
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => _updateOrderStatus(
                                        order.id, models.OrderStatus.accepted),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                    ),
                                    child: const Text('Accept'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => _updateOrderStatus(
                                        order.id, models.OrderStatus.cancelled),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                    ),
                                    child: const Text('Reject'),
                                  ),
                                ),
                              ],
                            ),
                          if (order.status == models.OrderStatus.accepted)
                            ElevatedButton(
                              onPressed: () => _updateOrderStatus(
                                  order.id, models.OrderStatus.preparing),
                              child: const Text('Start Preparing'),
                            ),
                          if (order.status == models.OrderStatus.preparing)
                            ElevatedButton(
                              onPressed: () => _updateOrderStatus(
                                  order.id, models.OrderStatus.onTheWay),
                              child: const Text('Ready for Pickup'),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
