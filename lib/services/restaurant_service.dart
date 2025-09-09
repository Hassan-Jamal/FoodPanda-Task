import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:food_panda/model/core_models.dart';

class RestaurantService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all restaurants
  Stream<List<Restaurant>> getRestaurants() {
    return _firestore
        .collection('restaurants')
        .where('isOpen', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Restaurant.fromMap(doc.data()))
            .toList());
  }

  // Get restaurants by category
  Stream<List<Restaurant>> getRestaurantsByCategory(String category) {
    if (category == 'All') {
      return getRestaurants();
    }

    return _firestore
        .collection('restaurants')
        .where('category', isEqualTo: category)
        .where('isOpen', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Restaurant.fromMap(doc.data()))
            .toList());
  }

  // Search restaurants by name
  Stream<List<Restaurant>> searchRestaurants(String query) {
    if (query.isEmpty) {
      return getRestaurants();
    }

    return _firestore
        .collection('restaurants')
        .where('isOpen', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Restaurant.fromMap(doc.data()))
            .where((restaurant) =>
                restaurant.name.toLowerCase().contains(query.toLowerCase()) ||
                restaurant.description
                    .toLowerCase()
                    .contains(query.toLowerCase()))
            .toList());
  }

  // Get restaurant by ID
  Future<Restaurant?> getRestaurantById(String restaurantId) async {
    try {
      final doc =
          await _firestore.collection('restaurants').doc(restaurantId).get();

      if (doc.exists) {
        return Restaurant.fromMap(doc.data()!);
      }
    } catch (e) {
      print('Error getting restaurant: $e');
    }
    return null;
  }

  // Get menu items for a restaurant
  Stream<List<MenuItem>> getRestaurantMenu(String restaurantId) {
    return _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('menu')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => MenuItem.fromMap(doc.data())).toList());
  }

  // Search dishes by name
  Stream<List<MenuItem>> searchDishes(String query) {
    if (query.isEmpty) {
      return Stream.value([]);
    }

    return _firestore.collectionGroup('menu').snapshots().map((snapshot) =>
        snapshot
            .docs
            .map((doc) => MenuItem.fromMap(doc.data()))
            .where((item) =>
                item.name.toLowerCase().contains(query.toLowerCase()) ||
                item.description.toLowerCase().contains(query.toLowerCase()))
            .toList());
  }

  // Get restaurant reviews
  Stream<List<Review>> getRestaurantReviews(String restaurantId) {
    return _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Review.fromMap(doc.data())).toList());
  }

  // Get dish reviews
  Stream<List<Review>> getDishReviews(String restaurantId, String dishId) {
    return _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('menu')
        .doc(dishId)
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Review.fromMap(doc.data())).toList());
  }

  // Add sample data for testing
  Future<void> addSampleRestaurants() async {
    final restaurants = [
      {
        'id': 'rest1',
        'name': 'McDonald\'s',
        'category': 'Fast Food',
        'description': 'Burgers, fries, and more',
        'coverImageUrl':
            'https://images.unsplash.com/photo-1571091718767-18b5b1457add?w=500',
        'rating': 4.2,
        'ratingCount': 1250,
        'isOpen': true,
        'ownerId': 'owner1',
        'address': '123 Main St, City',
        'latitude': 40.7128,
        'longitude': -74.0060,
        'logoUrl':
            'https://images.unsplash.com/photo-1571091718767-18b5b1457add?w=100',
      },
      {
        'id': 'rest2',
        'name': 'Pizza Palace',
        'category': 'Pizza',
        'description': 'Authentic Italian pizza',
        'coverImageUrl':
            'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=500',
        'rating': 4.5,
        'ratingCount': 890,
        'isOpen': true,
        'ownerId': 'owner2',
        'address': '456 Oak Ave, City',
        'latitude': 40.7589,
        'longitude': -73.9851,
        'logoUrl':
            'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=100',
      },
      {
        'id': 'rest3',
        'name': 'Dragon Garden',
        'category': 'Chinese',
        'description': 'Traditional Chinese cuisine',
        'coverImageUrl':
            'https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?w=500',
        'rating': 4.3,
        'ratingCount': 650,
        'isOpen': true,
        'ownerId': 'owner3',
        'address': '789 Pine St, City',
        'latitude': 40.7505,
        'longitude': -73.9934,
        'logoUrl':
            'https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?w=100',
      },
      {
        'id': 'rest4',
        'name': 'Sweet Dreams',
        'category': 'Desserts',
        'description': 'Delicious cakes and pastries',
        'coverImageUrl':
            'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=500',
        'rating': 4.7,
        'ratingCount': 420,
        'isOpen': true,
        'ownerId': 'owner4',
        'address': '321 Elm St, City',
        'latitude': 40.7614,
        'longitude': -73.9776,
        'logoUrl':
            'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=100',
      },
    ];

    for (final restaurant in restaurants) {
      await _firestore
          .collection('restaurants')
          .doc(restaurant['id'] as String)
          .set(restaurant);
    }

    // Add sample menu items
    await _addSampleMenuItems();
  }

  Future<void> _addSampleMenuItems() async {
    // McDonald's menu
    final mcdonaldsMenu = [
      {
        'id': 'item1',
        'restaurantId': 'rest1',
        'name': 'Big Mac',
        'description':
            'Two all-beef patties, special sauce, lettuce, cheese, pickles, onions on a sesame seed bun',
        'price': 5.99,
        'imageUrl':
            'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=300',
        'tags': ['burger', 'beef', 'popular'],
      },
      {
        'id': 'item2',
        'restaurantId': 'rest1',
        'name': 'Chicken McNuggets',
        'description': '6 pieces of tender chicken breast meat',
        'price': 4.99,
        'imageUrl':
            'https://images.unsplash.com/photo-1562967914-608f82629710?w=300',
        'tags': ['chicken', 'nuggets', 'popular'],
      },
    ];

    for (final item in mcdonaldsMenu) {
      await _firestore
          .collection('restaurants')
          .doc('rest1')
          .collection('menu')
          .doc(item['id'] as String)
          .set(item);
    }

    // Pizza Palace menu
    final pizzaMenu = [
      {
        'id': 'item3',
        'restaurantId': 'rest2',
        'name': 'Margherita Pizza',
        'description': 'Fresh mozzarella, tomato sauce, and basil',
        'price': 12.99,
        'imageUrl':
            'https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?w=300',
        'tags': ['pizza', 'vegetarian', 'classic'],
      },
      {
        'id': 'item4',
        'restaurantId': 'rest2',
        'name': 'Pepperoni Pizza',
        'description': 'Classic pepperoni with mozzarella cheese',
        'price': 14.99,
        'imageUrl':
            'https://images.unsplash.com/photo-1628840042765-356cda07504e?w=300',
        'tags': ['pizza', 'pepperoni', 'meat'],
      },
    ];

    for (final item in pizzaMenu) {
      await _firestore
          .collection('restaurants')
          .doc('rest2')
          .collection('menu')
          .doc(item['id'] as String)
          .set(item);
    }
  }
}
