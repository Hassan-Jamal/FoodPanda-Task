// lib/features/customer/order_tracking_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class OrderTrackingScreen extends StatelessWidget {
  final String orderId;

  const OrderTrackingScreen({
    Key? key,
    required this.orderId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Hardcoded order data
    final orderTotal = 45.0;
    final orderDate = DateTime.now().subtract(const Duration(days: 1));
    final deliveryAddress = '123 Main Street, Lahore, Pakistan';

    // Hardcoded items
    final itemsWithDetails = [
      {
        'name': 'Burger',
        'image': 'https://via.placeholder.com/50',
        'quantity': 2,
        'price': 10.0,
      },
      {
        'name': 'Pizza',
        'image': 'https://via.placeholder.com/50',
        'quantity': 1,
        'price': 25.0,
      },
    ];

    // Hardcoded order status
    final statuses = [
      'Placed',
      'Accepted',
      'Preparing',
      'On the Way',
      'Delivered',
    ];

    // Simulate current status
    final currentStatusIndex = 2; // Preparing

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Tracking'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #$orderId',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('Order Total: \$${orderTotal.toStringAsFixed(2)}'),
                    const SizedBox(height: 8),
                    Text(
                        'Ordered on: ${orderDate.day}/${orderDate.month}/${orderDate.year} at ${orderDate.hour}:${orderDate.minute.toString().padLeft(2, '0')}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Order Status
            Text(
              'Order Status',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildStatusTimeline(context, statuses, currentStatusIndex),
            const SizedBox(height: 24),

            // Order Items
            Text(
              'Order Items',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...itemsWithDetails.map(
              (item) {
                final name = item['name'] as String;
                final imageUrl = item['image'] as String;
                final quantity = item['quantity'] as int;
                final price = item['price'] as double;

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(
                            imageUrl: imageUrl,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              width: 50,
                              height: 50,
                              color: Colors.grey[300],
                              child: const Icon(Icons.fastfood),
                            ),
                            errorWidget: (context, url, error) => Container(
                              width: 50,
                              height: 50,
                              color: Colors.grey[300],
                              child: const Icon(Icons.fastfood),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              Text('Qty: $quantity'),
                            ],
                          ),
                        ),
                        Text(
                          '\$${(quantity * price).toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // Delivery Address
            Text(
              'Delivery Address',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.grey[600]),
                    const SizedBox(width: 12),
                    Expanded(child: Text(deliveryAddress)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusTimeline(
      BuildContext context, List<String> statuses, int currentIndex) {
    return Column(
      children: statuses.asMap().entries.map((entry) {
        final index = entry.key;
        final status = entry.value;
        final isCompleted = index < currentIndex;
        final isCurrent = index == currentIndex;
        final isLast = index == statuses.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timeline indicator
            Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? Theme.of(context).colorScheme.primary
                        : isCurrent
                            ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
                            : Colors.grey[300],
                    shape: BoxShape.circle,
                    border: isCurrent
                        ? Border.all(
                            color: Theme.of(context).colorScheme.primary, width: 3)
                        : null,
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check, color: Colors.white, size: 18)
                      : isCurrent
                          ? Icon(Icons.radio_button_checked,
                              color: Theme.of(context).colorScheme.primary, size: 18)
                          : Icon(Icons.radio_button_unchecked,
                              color: Colors.grey[600], size: 18),
                ),
                if (!isLast)
                  Container(
                    width: 3,
                    height: 50,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 16),

            // Status text
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                child: Text(
                  status,
                  style: TextStyle(
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                    color: isCurrent
                        ? Theme.of(context).colorScheme.primary
                        : isCompleted
                            ? Colors.grey[800]
                            : Colors.grey[500],
                  ),
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}
