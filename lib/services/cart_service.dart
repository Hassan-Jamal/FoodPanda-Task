import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:food_panda/model/core_models.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get menu item by ID
  Future<MenuItem?> getMenuItem(String restaurantId, String menuItemId) async {
    try {
      final doc = await _firestore
          .collection('restaurants')
          .doc(restaurantId)
          .collection('menu')
          .doc(menuItemId)
          .get();

      if (doc.exists) {
        return MenuItem.fromMap(doc.data()!);
      }
    } catch (e) {
      print('Error getting menu item: $e');
    }
    return null;
  }

  // Get multiple menu items by IDs
  Future<List<MenuItem>> getMenuItems(String restaurantId, List<String> menuItemIds) async {
    final List<MenuItem> items = [];
    
    for (final id in menuItemIds) {
      final item = await getMenuItem(restaurantId, id);
      if (item != null) {
        items.add(item);
      }
    }
    
    return items;
  }

  // Calculate cart total
  double calculateCartTotal(List<CartItemWithDetails> cartItems) {
    return cartItems.fold(0.0, (total, item) => total + item.totalPrice);
  }

  // Calculate delivery fee (PKR pricing)
  double calculateDeliveryFee(double subtotal) {
    if (subtotal >= 1000.0) {
      return 0.0; // Free delivery for orders over PKR 1000
    }
    return 150.0; // Standard delivery fee PKR 150
  }

  // Calculate tax (16% tax rate for Pakistan)
  double calculateTax(double subtotal) {
    return subtotal * 0.16;
  }

  // Get cart summary
  Map<String, double> getCartSummary(List<CartItemWithDetails> cartItems) {
    final subtotal = calculateCartTotal(cartItems);
    final deliveryFee = calculateDeliveryFee(subtotal);
    final tax = calculateTax(subtotal);
    final total = subtotal + deliveryFee + tax;

    return {
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'tax': tax,
      'total': total,
    };
  }

  // Validate cart items (check if all items are still available)
  Future<List<String>> validateCartItems(List<CartItemWithDetails> cartItems) async {
    final List<String> unavailableItems = [];
    
    for (final cartItem in cartItems) {
      final menuItem = await getMenuItem(cartItem.menuItem.restaurantId, cartItem.menuItemId);
      if (menuItem == null) {
        unavailableItems.add(cartItem.menuItem.name);
      }
    }
    
    return unavailableItems;
  }

  // Get restaurant from cart items
  String? getRestaurantIdFromCart(List<CartItemWithDetails> cartItems) {
    if (cartItems.isEmpty) return null;
    
    // All items should be from the same restaurant
    return cartItems.first.menuItem.restaurantId;
  }

  // Check if cart has items from multiple restaurants
  bool hasMultipleRestaurants(List<CartItemWithDetails> cartItems) {
    if (cartItems.isEmpty) return false;
    
    final restaurantId = cartItems.first.menuItem.restaurantId;
    return cartItems.any((item) => item.menuItem.restaurantId != restaurantId);
  }
}
