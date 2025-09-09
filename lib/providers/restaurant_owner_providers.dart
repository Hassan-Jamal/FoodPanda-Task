import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/core_models.dart';
import '../services/restaurant_owner_service.dart';

// Restaurant Owner Service Provider
final restaurantOwnerServiceProvider = Provider<RestaurantOwnerService>((ref) {
  return RestaurantOwnerService();
});

// Current Restaurant Provider
final currentRestaurantProvider = FutureProvider<Restaurant?>((ref) async {
  final service = ref.read(restaurantOwnerServiceProvider);
  return await service.getCurrentRestaurant();
});

// Restaurant Profile Provider
final restaurantProfileProvider = StateNotifierProvider<RestaurantProfileNotifier, AsyncValue<Restaurant?>>((ref) {
  return RestaurantProfileNotifier(ref.read(restaurantOwnerServiceProvider));
});

class RestaurantProfileNotifier extends StateNotifier<AsyncValue<Restaurant?>> {
  final RestaurantOwnerService _service;

  RestaurantProfileNotifier(this._service) : super(const AsyncValue.loading()) {
    loadRestaurant();
  }

  Future<void> loadRestaurant() async {
    try {
      state = const AsyncValue.loading();
      final restaurant = await _service.getCurrentRestaurant();
      state = AsyncValue.data(restaurant);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> updateRestaurant(Restaurant restaurant) async {
    try {
      await _service.updateRestaurant(restaurant);
      state = AsyncValue.data(restaurant);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

// Dishes Provider
final dishesProvider = StateNotifierProvider<DishesNotifier, AsyncValue<List<MenuItem>>>((ref) {
  return DishesNotifier(ref.read(restaurantOwnerServiceProvider));
});

class DishesNotifier extends StateNotifier<AsyncValue<List<MenuItem>>> {
  final RestaurantOwnerService _service;

  DishesNotifier(this._service) : super(const AsyncValue.loading()) {
    loadDishes();
  }

  Future<void> loadDishes() async {
    try {
      state = const AsyncValue.loading();
      final dishes = await _service.getDishes();
      state = AsyncValue.data(dishes);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> addDish(MenuItem dish) async {
    try {
      await _service.addDish(dish);
      await loadDishes();
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> updateDish(MenuItem dish) async {
    try {
      await _service.updateDish(dish);
      await loadDishes();
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> deleteDish(String dishId) async {
    try {
      await _service.deleteDish(dishId);
      await loadDishes();
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> toggleDishAvailability(String dishId, bool isAvailable) async {
    try {
      await _service.toggleDishAvailability(dishId, isAvailable);
      await loadDishes();
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

// Orders Provider
final ordersProvider = StateNotifierProvider<OrdersNotifier, AsyncValue<List<OrderWithDetails>>>((ref) {
  return OrdersNotifier(ref.read(restaurantOwnerServiceProvider));
});

class OrdersNotifier extends StateNotifier<AsyncValue<List<OrderWithDetails>>> {
  final RestaurantOwnerService _service;

  OrdersNotifier(this._service) : super(const AsyncValue.loading()) {
    loadOrders();
  }

  Future<void> loadOrders() async {
    try {
      state = const AsyncValue.loading();
      final orders = await _service.getOrders();
      state = AsyncValue.data(orders);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      await _service.updateOrderStatus(orderId, status);
      await loadOrders();
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> acceptOrder(String orderId) async {
    try {
      await _service.acceptOrder(orderId);
      await loadOrders();
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> rejectOrder(String orderId) async {
    try {
      await _service.rejectOrder(orderId);
      await loadOrders();
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

// Reviews Provider
final reviewsProvider = StateNotifierProvider<ReviewsNotifier, AsyncValue<List<Review>>>((ref) {
  return ReviewsNotifier(ref.read(restaurantOwnerServiceProvider));
});

class ReviewsNotifier extends StateNotifier<AsyncValue<List<Review>>> {
  final RestaurantOwnerService _service;

  ReviewsNotifier(this._service) : super(const AsyncValue.loading()) {
    loadReviews();
  }

  Future<void> loadReviews() async {
    try {
      state = const AsyncValue.loading();
      final reviews = await _service.getReviews();
      state = AsyncValue.data(reviews);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

// Analytics Provider
final analyticsProvider = StateNotifierProvider<AnalyticsNotifier, AsyncValue<RestaurantAnalytics?>>((ref) {
  return AnalyticsNotifier(ref.read(restaurantOwnerServiceProvider));
});

class AnalyticsNotifier extends StateNotifier<AsyncValue<RestaurantAnalytics?>> {
  final RestaurantOwnerService _service;

  AnalyticsNotifier(this._service) : super(const AsyncValue.loading()) {
    loadAnalytics();
  }

  Future<void> loadAnalytics() async {
    try {
      state = const AsyncValue.loading();
      final analytics = await _service.getAnalytics();
      state = AsyncValue.data(analytics);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> loadAnalyticsForPeriod(DateTime startDate, DateTime endDate) async {
    try {
      state = const AsyncValue.loading();
      final analytics = await _service.getAnalyticsForPeriod(startDate, endDate);
      state = AsyncValue.data(analytics);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

// Dish Analytics Provider
final dishAnalyticsProvider = StateNotifierProvider<DishAnalyticsNotifier, AsyncValue<List<DishAnalytics>>>((ref) {
  return DishAnalyticsNotifier(ref.read(restaurantOwnerServiceProvider));
});

class DishAnalyticsNotifier extends StateNotifier<AsyncValue<List<DishAnalytics>>> {
  final RestaurantOwnerService _service;

  DishAnalyticsNotifier(this._service) : super(const AsyncValue.loading()) {
    loadDishAnalytics();
  }

  Future<void> loadDishAnalytics() async {
    try {
      state = const AsyncValue.loading();
      final analytics = await _service.getDishAnalytics();
      state = AsyncValue.data(analytics);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

// Real-time Orders Stream Provider
final ordersStreamProvider = StreamProvider<List<OrderWithDetails>>((ref) {
  final service = ref.read(restaurantOwnerServiceProvider);
  return service.getOrdersStream();
});

// Real-time Reviews Stream Provider
final reviewsStreamProvider = StreamProvider<List<Review>>((ref) {
  final service = ref.read(restaurantOwnerServiceProvider);
  return service.getReviewsStream();
});
