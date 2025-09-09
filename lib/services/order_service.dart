import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:food_panda/model/core_models.dart' as models;

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Create a new order
  Future<String?> createOrder({
    required String restaurantId,
    required List<models.CartItem> items,
    required double subtotal,
    required double deliveryFee,
    required double total,
    required String deliveryAddress,
    required models.PaymentMethod paymentMethod,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return 'No user logged in';

      final orderId = _firestore.collection('orders').doc().id;

      final order = models.Order(
        id: orderId,
        customerId: user.uid,
        restaurantId: restaurantId,
        items: items,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        total: total,
        deliveryAddress: deliveryAddress,
        status: models.OrderStatus.placed,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('orders').doc(orderId).set(order.toMap());

      return orderId; // Success
    } catch (e) {
      return 'Failed to create order: $e';
    }
  }

  // Get customer orders
  Stream<List<models.Order>> getCustomerOrders() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collection('orders')
        .where('customerId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => models.Order.fromMap(doc.data()))
            .toList());
  }

  // Get order by ID
  Future<models.Order?> getOrderById(String orderId) async {
    try {
      final doc = await _firestore.collection('orders').doc(orderId).get();
      if (doc.exists) {
        return models.Order.fromMap(doc.data()!);
      }
    } catch (e) {
      print('Error getting order: $e');
    }
    return null;
  }

  // Get order with details (restaurant and menu items)
  Future<models.OrderWithDetails?> getOrderWithDetails(String orderId) async {
    try {
      final order = await getOrderById(orderId);
      if (order == null) return null;

      // Get restaurant details
      final restaurantDoc = await _firestore
          .collection('restaurants')
          .doc(order.restaurantId)
          .get();

      if (!restaurantDoc.exists) return null;

      final restaurant = models.Restaurant.fromMap(restaurantDoc.data()!);

      // Get menu items with details
      final List<models.CartItemWithDetails> itemsWithDetails = [];
      for (final cartItem in order.items) {
        final menuItemDoc = await _firestore
            .collection('restaurants')
            .doc(order.restaurantId)
            .collection('menu')
            .doc(cartItem.menuItemId)
            .get();

        if (menuItemDoc.exists) {
          final menuItem = models.MenuItem.fromMap(menuItemDoc.data()!);
          itemsWithDetails.add(models.CartItemWithDetails(
            menuItemId: cartItem.menuItemId,
            menuItem: menuItem,
            quantity: cartItem.quantity,
          ));
        }
      }

      return models.OrderWithDetails(
        order: order,
        restaurant: restaurant,
        itemsWithDetails: itemsWithDetails,
      );
    } catch (e) {
      print('Error getting order with details: $e');
      return null;
    }
  }

  // Get all orders with details for customer
  Stream<List<models.OrderWithDetails>> getCustomerOrdersWithDetails() {
    return getCustomerOrders().asyncMap((orders) async {
      final List<models.OrderWithDetails> ordersWithDetails = [];

      for (final order in orders) {
        final orderWithDetails = await getOrderWithDetails(order.id);
        if (orderWithDetails != null) {
          ordersWithDetails.add(orderWithDetails);
        }
      }

      return ordersWithDetails;
    });
  }

  // Cancel order (only if status is 'placed')
  Future<String?> cancelOrder(String orderId) async {
    try {
      final order = await getOrderById(orderId);
      if (order == null) return 'Order not found';

      if (order.status != models.OrderStatus.placed) {
        return 'Cannot cancel order. Order status: ${order.status.name}';
      }

      await _firestore.collection('orders').doc(orderId).update({
        'status': models.OrderStatus.cancelled.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return null; // Success
    } catch (e) {
      return 'Failed to cancel order: $e';
    }
  }

  // Reorder items (add to cart)
  Future<List<models.CartItemWithDetails>> reorderItems(
      models.OrderWithDetails orderWithDetails) async {
    return orderWithDetails.itemsWithDetails;
  }

  // Get order status updates in real-time
  Stream<models.OrderStatus> getOrderStatusUpdates(String orderId) {
    return _firestore
        .collection('orders')
        .doc(orderId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists) {
        final data = snapshot.data()!;
        return models.OrderStatus.values.firstWhere(
          (status) => status.name == data['status'],
          orElse: () => models.OrderStatus.placed,
        );
      }
      return models.OrderStatus.placed;
    });
  }

  // Get order tracking info
  Map<String, dynamic> getOrderTrackingInfo(models.OrderStatus status) {
    switch (status) {
      case models.OrderStatus.placed:
        return {
          'title': 'Order Placed',
          'description':
              'Your order has been placed and is waiting for restaurant confirmation.',
          'icon': '📝',
          'color': 0xFF2196F3,
        };
      case models.OrderStatus.accepted:
        return {
          'title': 'Order Accepted',
          'description':
              'Restaurant has accepted your order and is preparing it.',
          'icon': '✅',
          'color': 0xFF4CAF50,
        };
      case models.OrderStatus.preparing:
        return {
          'title': 'Preparing',
          'description': 'Your order is being prepared by the restaurant.',
          'icon': '👨‍🍳',
          'color': 0xFFFF9800,
        };
      case models.OrderStatus.onTheWay:
        return {
          'title': 'On the Way',
          'description': 'Your order is out for delivery and will arrive soon.',
          'icon': '🚚',
          'color': 0xFF9C27B0,
        };
      case models.OrderStatus.delivered:
        return {
          'title': 'Delivered',
          'description': 'Your order has been delivered successfully.',
          'icon': '🎉',
          'color': 0xFF4CAF50,
        };
      case models.OrderStatus.cancelled:
        return {
          'title': 'Cancelled',
          'description': 'Your order has been cancelled.',
          'icon': '❌',
          'color': 0xFFF44336,
        };
    }
  }
}
