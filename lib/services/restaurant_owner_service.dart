import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/core_models.dart' as app_models;
import 'dart:io';

class RestaurantOwnerService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current restaurant
  Future<app_models.Restaurant?> getCurrentRestaurant() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final query = await _firestore
        .collection('restaurants')
        .where('ownerId', isEqualTo: user.uid)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      return app_models.Restaurant.fromMap(query.docs.first.data());
    }
    return null;
  }

  // Update restaurant profile
  Future<void> updateRestaurant(app_models.Restaurant restaurant) async {
    await _firestore.collection('restaurants').doc(restaurant.id).set(restaurant.toMap());
  }

  // Upload image to Firebase Storage
  Future<String> uploadImage(File image, String path) async {
    final ref = _storage.ref().child(path);
    final uploadTask = await ref.putFile(image);
    return await uploadTask.ref.getDownloadURL();
  }

  // Dish Management
  Future<List<app_models.MenuItem>> getDishes() async {
    final restaurant = await getCurrentRestaurant();
    if (restaurant == null) return [];

    final query = await _firestore
        .collection('menuItems')
        .where('restaurantId', isEqualTo: restaurant.id)
        .orderBy('createdAt', descending: true)
        .get();

    return query.docs.map((doc) => app_models.MenuItem.fromMap(doc.data())).toList();
  }

  Future<void> addDish(app_models.MenuItem dish) async {
    await _firestore.collection('menuItems').doc(dish.id).set(dish.toMap());
  }

  Future<void> updateDish(app_models.MenuItem dish) async {
    await _firestore.collection('menuItems').doc(dish.id).update(dish.toMap());
  }

  Future<void> deleteDish(String dishId) async {
    await _firestore.collection('menuItems').doc(dishId).delete();
  }

  Future<void> toggleDishAvailability(String dishId, bool isAvailable) async {
    await _firestore.collection('menuItems').doc(dishId).update({
      'isAvailable': isAvailable,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  // Orders Management
  Future<List<app_models.OrderWithDetails>> getOrders() async {
    final restaurant = await getCurrentRestaurant();
    if (restaurant == null) return [];

    final query = await _firestore
        .collection('orders')
        .where('restaurantId', isEqualTo: restaurant.id)
        .orderBy('createdAt', descending: true)
        .get();

    List<app_models.OrderWithDetails> ordersWithDetails = [];

    for (var doc in query.docs) {
      final order = app_models.Order.fromMap(doc.data());

      final restaurantDoc = await _firestore.collection('restaurants').doc(order.restaurantId).get();
      final restaurantData = restaurantDoc.data();
      if (restaurantData == null) continue;

      final restaurantObj = app_models.Restaurant.fromMap(restaurantData);

      List<app_models.CartItemWithDetails> itemsWithDetails = [];
      for (var item in order.items) {
        final menuItemDoc = await _firestore.collection('menuItems').doc(item.menuItemId).get();
        if (menuItemDoc.exists) {
          final menuItem = app_models.MenuItem.fromMap(menuItemDoc.data()!);
          itemsWithDetails.add(app_models.CartItemWithDetails(
            menuItemId: item.menuItemId,
            menuItem: menuItem,
            quantity: item.quantity,
          ));
        }
      }

      ordersWithDetails.add(app_models.OrderWithDetails(
        order: order,
        restaurant: restaurantObj,
        itemsWithDetails: itemsWithDetails,
      ));
    }

    return ordersWithDetails;
  }

  Stream<List<app_models.OrderWithDetails>> getOrdersStream() {
    return _firestore
        .collection('orders')
        .where('restaurantId', isEqualTo: _auth.currentUser?.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
      List<app_models.OrderWithDetails> ordersWithDetails = [];

      for (var doc in snapshot.docs) {
        final order = app_models.Order.fromMap(doc.data());
        final restaurantDoc = await _firestore.collection('restaurants').doc(order.restaurantId).get();
        final restaurantData = restaurantDoc.data();
        if (restaurantData == null) continue;

        final restaurantObj = app_models.Restaurant.fromMap(restaurantData);
        List<app_models.CartItemWithDetails> itemsWithDetails = [];

        for (var item in order.items) {
          final menuItemDoc = await _firestore.collection('menuItems').doc(item.menuItemId).get();
          if (menuItemDoc.exists) {
            final menuItem = app_models.MenuItem.fromMap(menuItemDoc.data()!);
            itemsWithDetails.add(app_models.CartItemWithDetails(
              menuItemId: item.menuItemId,
              menuItem: menuItem,
              quantity: item.quantity,
            ));
          }
        }

        ordersWithDetails.add(app_models.OrderWithDetails(
          order: order,
          restaurant: restaurantObj,
          itemsWithDetails: itemsWithDetails,
        ));
      }

      return ordersWithDetails;
    });
  }

  Future<void> updateOrderStatus(String orderId, app_models.OrderStatus status) async {
    await _firestore.collection('orders').doc(orderId).update({'status': status.name});
  }

  Future<void> acceptOrder(String orderId) async =>
      updateOrderStatus(orderId, app_models.OrderStatus.accepted);

  Future<void> rejectOrder(String orderId) async =>
      updateOrderStatus(orderId, app_models.OrderStatus.cancelled);

  // Reviews Management
  Future<List<app_models.Review>> getReviews() async {
    final restaurant = await getCurrentRestaurant();
    if (restaurant == null) return [];

    final query = await _firestore
        .collection('reviews')
        .where('restaurantId', isEqualTo: restaurant.id)
        .orderBy('createdAt', descending: true)
        .get();

    return query.docs.map((doc) => app_models.Review.fromMap(doc.data())).toList();
  }

  Stream<List<app_models.Review>> getReviewsStream() {
    return _firestore
        .collection('reviews')
        .where('restaurantId', isEqualTo: _auth.currentUser?.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => app_models.Review.fromMap(doc.data())).toList());
  }

  // Analytics
  Future<app_models.RestaurantAnalytics?> getAnalytics() async {
    final restaurant = await getCurrentRestaurant();
    if (restaurant == null) return null;

    final snapshot = await _firestore
        .collection('analytics')
        .doc(restaurant.id)
        .get();

    if (!snapshot.exists) return null;
    return app_models.RestaurantAnalytics.fromMap(snapshot.data()!);
  }

  Future<app_models.RestaurantAnalytics?> getAnalyticsForPeriod(DateTime startDate, DateTime endDate) async {
    final restaurant = await getCurrentRestaurant();
    if (restaurant == null) return null;

    final snapshot = await _firestore
        .collection('analytics')
        .doc(restaurant.id)
        .get();

    if (!snapshot.exists) return null;

    final analytics = app_models.RestaurantAnalytics.fromMap(snapshot.data()!);
    // Filter analytics for the period if needed
    analytics.filterByPeriod(startDate, endDate);
    return analytics;
  }

  Future<List<app_models.DishAnalytics>> getDishAnalytics() async {
    final restaurant = await getCurrentRestaurant();
    if (restaurant == null) return [];

    final query = await _firestore
        .collection('dishAnalytics')
        .where('restaurantId', isEqualTo: restaurant.id)
        .get();

    return query.docs.map((doc) => app_models.DishAnalytics.fromMap(doc.data())).toList();
  }
}
