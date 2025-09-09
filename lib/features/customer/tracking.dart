import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TrackingScreen extends StatefulWidget {
  final String orderId;

  TrackingScreen({Key? key, required this.orderId}) : super(key: key);

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  // Hardcoded steps
  final List<String> steps = [
    'Placed',
    'Accepted',
    'Preparing',
    'On the Way',
    'Delivered',
  ];

  // Hardcoded mock order
  late final Map<String, dynamic> order;

  @override
  void initState() {
    super.initState();
    // Example mock order
    order = {
      'id': widget.orderId,
      'status': 'On the Way', // Change this to test different statuses
      'total': 45.75,
      'items': [
        {'name': 'Cheese Burger', 'quantity': 2, 'price': 8.50},
        {'name': 'French Fries', 'quantity': 1, 'price': 5.25},
        {'name': 'Coke', 'quantity': 2, 'price': 3.25},
      ],
      'deliveryAddress': '123, Flutter Street, Code City',
    };
  }

  @override
  Widget build(BuildContext context) {
    final currentStepIndex =
        steps.indexOf(order['status'] ?? 'Placed');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Tracking'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Order ID: ${order['id'].substring(0, 8)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Stepper(
                type: StepperType.vertical,
                currentStep: currentStepIndex >= 0 ? currentStepIndex : 0,
                controlsBuilder: (context, _) => const SizedBox.shrink(),
                steps: steps.map((step) {
                  final index = steps.indexOf(step);
                  return Step(
                    title: Text(step),
                    content: Text(
                      index <= currentStepIndex ? 'Completed' : 'Pending...',
                    ),
                    isActive: index <= currentStepIndex,
                    state: index < currentStepIndex
                        ? StepState.complete
                        : index == currentStepIndex
                            ? StepState.editing
                            : StepState.indexed,
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            // Order Items
            Text(
              'Order Items',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: order['items'].length,
                itemBuilder: (context, index) {
                  final item = order['items'][index];
                  final totalPrice = item['quantity'] * item['price'];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(item['name']),
                      subtitle: Text('Qty: ${item['quantity']}'),
                      trailing:
                          Text('\$${totalPrice.toStringAsFixed(2)}'),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            // Delivery Address
            Text(
              'Delivery Address',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(order['deliveryAddress']),
          ],
        ),
      ),
    );
  }
}
