import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:food_panda/model/core_models.dart';

class RestaurantRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Restaurant>> getRestaurants() {
    return _firestore
        .collection('restaurants')
        .where('isOpen', isEqualTo: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Restaurant.fromMap(doc.data())).toList());
  }

  Stream<List<Restaurant>> getRestaurantsByCategory(String category) {
    return _firestore
        .collection('restaurants')
        .where('category', isEqualTo: category)
        .where('isOpen', isEqualTo: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Restaurant.fromMap(doc.data())).toList());
  }

  Stream<List<Restaurant>> searchRestaurants(String query) {
    return _firestore
        .collection('restaurants')
        .where('isOpen', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Restaurant.fromMap(doc.data()))
            .where((restaurant) =>
                restaurant.name.toLowerCase().contains(query.toLowerCase()) ||
                restaurant.description.toLowerCase().contains(query.toLowerCase()))
            .toList());
  }

  Stream<List<MenuItem>> getMenuItems(String restaurantId) {
    return _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('menu')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => MenuItem.fromMap(doc.data())).toList());
  }

  Stream<List<MenuItem>> searchMenuItems(String query) {
    return _firestore.collectionGroup('menu').snapshots().map((snapshot) =>
        snapshot.docs
            .map((doc) => MenuItem.fromMap(doc.data()))
            .where((item) =>
                item.name.toLowerCase().contains(query.toLowerCase()) ||
                item.description.toLowerCase().contains(query.toLowerCase()))
            .toList());
  }

  Future<void> addSampleData() async {
    // Add sample restaurants
    final restaurants = [
      Restaurant(
        id: '1',
        name: 'McDonald\'s',
        category: 'Fast Food',
        description: 'Burgers, fries, and more',
        coverImageUrl: 'assets/burger.jpg',
        rating: 4.2,
        ratingCount: 150,
        isOpen: true,
        ownerId: 'owner1',
        address: '123 Main Street, City',
        latitude: 40.7128,
        longitude: -74.0060,
      ),
      Restaurant(
        id: '2',
        name: 'Pizza Palace',
        category: 'Pizza',
        description: 'Authentic Italian pizza',
        coverImageUrl: 'assets/pizza.jpg',
        rating: 4.5,
        ratingCount: 89,
        isOpen: true,
        ownerId: 'owner2',
        address: '456 Oak Avenue, City',
        latitude: 40.7589,
        longitude: -73.9851,
      ),
      Restaurant(
        id: '3',
        name: 'Dragon Garden',
        category: 'Chinese',
        description: 'Traditional Chinese cuisine',
        coverImageUrl: 'assets/chinese.jpg',
        rating: 4.3,
        ratingCount: 67,
        isOpen: true,
        ownerId: 'owner3',
        address: '789 Pine Street, City',
        latitude: 40.7505,
        longitude: -73.9934,
      ),
      Restaurant(
        id: '4',
        name: 'Sweet Dreams',
        category: 'Desserts',
        description: 'Delicious cakes and desserts',
        coverImageUrl: 'assets/cake.jpg',
        rating: 4.7,
        ratingCount: 45,
        isOpen: true,
        ownerId: 'owner4',
        address: '321 Elm Street, City',
        latitude: 40.7614,
        longitude: -73.9776,
      ),
    ];

    final now = DateTime.now();

    for (final restaurant in restaurants) {
      // Add restaurant to Firestore
      await _firestore
          .collection('restaurants')
          .doc(restaurant.id)
          .set(restaurant.toMap());

      // Add sample menu items
      final menuItems = [
        MenuItem(
          id: '${restaurant.id}_1',
          restaurantId: restaurant.id,
          name: '${restaurant.name} Special',
          description: 'Our signature dish',
          price: 12.99,
          imageUrl: restaurant.coverImageUrl,
          tags: ['popular', 'signature'],
          category: 'Specials',
          createdAt: now,
          updatedAt: now,
        ),
        MenuItem(
          id: '${restaurant.id}_2',
          restaurantId: restaurant.id,
          name: 'Classic Combo',
          description: 'Traditional favorite',
          price: 9.99,
          imageUrl: restaurant.coverImageUrl,
          tags: ['combo', 'classic'],
          category: 'Combo',
          createdAt: now,
          updatedAt: now,
        ),
      ];

      for (final item in menuItems) {
        await _firestore
            .collection('restaurants')
            .doc(restaurant.id)
            .collection('menu')
            .doc(item.id)
            .set(item.toMap());
      }
    }
  }
}
