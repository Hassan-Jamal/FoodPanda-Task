// lib/providers/customer_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_panda/services/customer_profile_service.dart';
import 'package:food_panda/services/restaurant_service.dart';
import 'package:food_panda/services/cart_service.dart';
import 'package:food_panda/services/order_service.dart';
import 'package:food_panda/services/review_service.dart';
import 'package:food_panda/model/core_models.dart';

// ---------------- Service Providers ----------------
final customerProfileServiceProvider = Provider<CustomerProfileService>((ref) {
  return CustomerProfileService();
});

final restaurantServiceProvider = Provider<RestaurantService>((ref) {
  return RestaurantService();
});

final cartServiceProvider = Provider<CartService>((ref) {
  return CartService();
});

final orderServiceProvider = Provider<OrderService>((ref) {
  return OrderService();
});

final reviewServiceProvider = Provider<ReviewService>((ref) {
  return ReviewService();
});

// ---------------- Customer Profile ----------------
final customerProfileProvider = FutureProvider<CustomerProfile?>((ref) {
  return ref.watch(customerProfileServiceProvider).getCurrentCustomerProfile();
});

// ---------------- Restaurant Providers ----------------
final restaurantsProvider = StreamProvider<List<Restaurant>>((ref) {
  return ref.watch(restaurantServiceProvider).getRestaurants();
});

final restaurantsByCategoryProvider =
    StreamProvider.family<List<Restaurant>, String>((ref, category) {
  return ref.watch(restaurantServiceProvider).getRestaurantsByCategory(category);
});

final searchRestaurantsProvider =
    StreamProvider.family<List<Restaurant>, String>((ref, query) {
  return ref.watch(restaurantServiceProvider).searchRestaurants(query);
});

final restaurantProvider =
    FutureProvider.family<Restaurant?, String>((ref, restaurantId) {
  return ref.watch(restaurantServiceProvider).getRestaurantById(restaurantId);
});

final restaurantMenuProvider =
    StreamProvider.family<List<MenuItem>, String>((ref, restaurantId) {
  return ref.watch(restaurantServiceProvider).getRestaurantMenu(restaurantId);
});

final searchDishesProvider =
    StreamProvider.family<List<MenuItem>, String>((ref, query) {
  return ref.watch(restaurantServiceProvider).searchDishes(query);
});

// ---------------- Cart Provider ----------------
class CartNotifier extends StateNotifier<List<CartItemWithDetails>> {
  CartNotifier() : super([]);

  void addItem(MenuItem menuItem, int quantity) {
    final existingIndex =
        state.indexWhere((item) => item.menuItemId == menuItem.id);

    if (existingIndex != -1) {
      // Update existing item quantity
      final updatedItems = List<CartItemWithDetails>.from(state);
      updatedItems[existingIndex] = CartItemWithDetails(
        menuItemId: menuItem.id,
        menuItem: menuItem,
        quantity: updatedItems[existingIndex].quantity + quantity,
      );
      state = updatedItems;
    } else {
      // Add new item
      state = [
        ...state,
        CartItemWithDetails(
          menuItemId: menuItem.id,
          menuItem: menuItem,
          quantity: quantity,
        ),
      ];
    }
  }

  void updateQuantity(String menuItemId, int quantity) {
    if (quantity <= 0) {
      removeItem(menuItemId);
      return;
    }

    final updatedItems = state.map((item) {
      if (item.menuItemId == menuItemId) {
        return CartItemWithDetails(
          menuItemId: item.menuItemId,
          menuItem: item.menuItem,
          quantity: quantity,
        );
      }
      return item;
    }).toList();

    state = updatedItems;
  }

  void removeItem(String menuItemId) {
    state = state.where((item) => item.menuItemId != menuItemId).toList();
  }

  void clearCart() {
    state = [];
  }

  double get subtotal =>
      state.fold(0.0, (total, item) => total + item.totalPrice);

  int get itemCount => state.fold(0, (total, item) => total + item.quantity);

  bool get isEmpty => state.isEmpty;

  String? get restaurantId {
    if (state.isEmpty) return null;
    return state.first.menuItem.restaurantId;
  }
}

final cartProvider =
    StateNotifierProvider<CartNotifier, List<CartItemWithDetails>>((ref) {
  return CartNotifier();
});

// Cart Summary Provider
final cartSummaryProvider = Provider<Map<String, double>>((ref) {
  final cartItems = ref.watch(cartProvider);
  final cartService = ref.watch(cartServiceProvider);
  return cartService.getCartSummary(cartItems);
});

// ---------------- Order Providers ----------------
final customerOrdersProvider = StreamProvider<List<Order>>((ref) {
  return ref.watch(orderServiceProvider).getCustomerOrders();
});

final customerOrdersWithDetailsProvider =
    StreamProvider<List<OrderWithDetails>>((ref) {
  return ref.watch(orderServiceProvider).getCustomerOrdersWithDetails();
});

// ✅ This is what TrackingScreen uses
final orderProvider = FutureProvider.family<Order?, String>((ref, orderId) {
  return ref.watch(orderServiceProvider).getOrderById(orderId);
});

final orderWithDetailsProvider =
    FutureProvider.family<OrderWithDetails?, String>((ref, orderId) {
  return ref.watch(orderServiceProvider).getOrderWithDetails(orderId);
});

final orderStatusProvider =
    StreamProvider.family<OrderStatus, String>((ref, orderId) {
  return ref.watch(orderServiceProvider).getOrderStatusUpdates(orderId);
});

// ---------------- Review Providers ----------------
final restaurantReviewsProvider =
    StreamProvider.family<List<Review>, String>((ref, restaurantId) {
  return ref.watch(reviewServiceProvider).getRestaurantReviews(restaurantId);
});

final dishReviewsProvider = StreamProvider.family<List<Review>,
    ({String restaurantId, String dishId})>((ref, params) {
  return ref
      .watch(reviewServiceProvider)
      .getDishReviews(params.restaurantId, params.dishId);
});

final userReviewsProvider = StreamProvider<List<Review>>((ref) {
  return ref.watch(reviewServiceProvider).getUserReviews();
});

final hasUserReviewedRestaurantProvider =
    FutureProvider.family<bool, String>((ref, restaurantId) {
  return ref
      .watch(reviewServiceProvider)
      .hasUserReviewedRestaurant(restaurantId);
});

final hasUserReviewedDishProvider =
    FutureProvider.family<bool, ({String restaurantId, String dishId})>(
        (ref, params) {
  return ref
      .watch(reviewServiceProvider)
      .hasUserReviewedDish(params.restaurantId, params.dishId);
});

// ---------------- Favorites ----------------
final isFavoriteProvider = FutureProvider.family<bool, String>((ref, restaurantId) {
  return ref.watch(customerProfileServiceProvider).isFavorite(restaurantId);
});
