import 'package:food_panda/model/core_models.dart';
import 'package:uuid/uuid.dart';

class DummyDataService {
  static const _uuid = Uuid();

  // Dummy Restaurant Data
  static Restaurant getDummyRestaurant() {
    return Restaurant(
      id: _uuid.v4(),
      name: 'Bella Vista Restaurant',
      description:
          'Authentic Italian cuisine with a modern twist. We serve fresh pasta, wood-fired pizzas, and exquisite desserts in a cozy atmosphere.',
      address: '123 Main Street, Downtown, New York, NY 10001',
      category: 'Italian',
      rating: 4.6,
      ratingCount: 127,
      isOpen: true,
      ownerId: _uuid.v4(),
      logoUrl:
          'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=400&h=400&fit=crop',
      coverImageUrl:
          'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&h=400&fit=crop',
      latitude: 40.7589,
      longitude: -73.9851,
    );
  }

  // Dummy Dishes Data
  static List<MenuItem> getDummyDishes() {
    return [
      MenuItem(
        id: _uuid.v4(),
        restaurantId: _uuid.v4(),
        name: 'Margherita Pizza',
        description:
            'Classic pizza with fresh mozzarella, tomato sauce, and basil',
        price: 18.99,
        category: 'Pizza',
        imageUrl:
            'https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?w=400&h=300&fit=crop',
        tags: ['pizza', 'italian', 'vegetarian'],
        isAvailable: true,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        updatedAt: DateTime.now(),
      ),
      MenuItem(
        id: _uuid.v4(),
        restaurantId: _uuid.v4(),
        name: 'Spaghetti Carbonara',
        description: 'Creamy pasta with pancetta, eggs, and parmesan cheese',
        price: 22.99,
        category: 'Pasta',
        imageUrl:
            'https://images.unsplash.com/photo-1621996346565-e3dbc353d2e5?w=400&h=300&fit=crop',
        tags: ['pasta', 'italian', 'creamy'],
        isAvailable: true,
        createdAt: DateTime.now().subtract(const Duration(days: 25)),
        updatedAt: DateTime.now(),
      ),
      MenuItem(
        id: _uuid.v4(),
        restaurantId: _uuid.v4(),
        name: 'Chicken Parmesan',
        description:
            'Breaded chicken breast with marinara sauce and melted mozzarella',
        price: 24.99,
        category: 'Main Course',
        imageUrl:
            'https://images.unsplash.com/photo-1562967914-608f82629710?w=400&h=300&fit=crop',
        tags: ['chicken', 'italian', 'cheese'],
        isAvailable: true,
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
        updatedAt: DateTime.now(),
      ),
      MenuItem(
        id: _uuid.v4(),
        restaurantId: _uuid.v4(),
        name: 'Caesar Salad',
        description:
            'Fresh romaine lettuce with caesar dressing, croutons, and parmesan',
        price: 14.99,
        category: 'Salad',
        imageUrl:
            'https://images.unsplash.com/photo-1546793665-c74683f339c1?w=400&h=300&fit=crop',
        tags: ['salad', 'healthy', 'fresh'],
        isAvailable: true,
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
        updatedAt: DateTime.now(),
      ),
      MenuItem(
        id: _uuid.v4(),
        restaurantId: _uuid.v4(),
        name: 'Tiramisu',
        description:
            'Classic Italian dessert with coffee-soaked ladyfingers and mascarpone',
        price: 8.99,
        category: 'Dessert',
        imageUrl:
            'https://images.unsplash.com/photo-1571877227200-a0d98ea607e9?w=400&h=300&fit=crop',
        tags: ['dessert', 'italian', 'coffee'],
        isAvailable: true,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        updatedAt: DateTime.now(),
      ),
      MenuItem(
        id: _uuid.v4(),
        restaurantId: _uuid.v4(),
        name: 'Bruschetta',
        description: 'Toasted bread with fresh tomatoes, basil, and garlic',
        price: 12.99,
        category: 'Appetizer',
        imageUrl:
            'https://images.unsplash.com/photo-1572441713132-51c75654db73?w=400&h=300&fit=crop',
        tags: ['appetizer', 'italian', 'tomato'],
        isAvailable: false,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now(),
      ),
    ];
  }

  // Dummy Orders Data
  static List<OrderWithDetails> getDummyOrders() {
    final dishes = getDummyDishes();
    final customers = getDummyCustomers();

    return [
      OrderWithDetails(
        order: Order(
          id: _uuid.v4(),
          customerId: customers[0].id,
          restaurantId: _uuid.v4(),
          items: [
            CartItem(menuItemId: dishes[0].id, quantity: 2),
            CartItem(menuItemId: dishes[1].id, quantity: 1),
          ],
          subtotal: (dishes[0].price * 2) + dishes[1].price,
          deliveryFee: 3.99,
          total: (dishes[0].price * 2) + dishes[1].price + 3.99,
          deliveryAddress:
              customers[0].address ?? '456 Oak Street, New York, NY 10001',
          status: OrderStatus.placed,
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        restaurant: getDummyRestaurant(),
        itemsWithDetails: [
          CartItemWithDetails(
            menuItemId: dishes[0].id,
            menuItem: dishes[0],
            quantity: 2,
          ),
          CartItemWithDetails(
            menuItemId: dishes[1].id,
            menuItem: dishes[1],
            quantity: 1,
          ),
        ],
      ),
      OrderWithDetails(
        order: Order(
          id: _uuid.v4(),
          customerId: customers[1].id,
          restaurantId: _uuid.v4(),
          items: [
            CartItem(menuItemId: dishes[2].id, quantity: 1),
            CartItem(menuItemId: dishes[3].id, quantity: 2),
          ],
          subtotal: dishes[2].price + (dishes[3].price * 2),
          deliveryFee: 3.99,
          total: dishes[2].price + (dishes[3].price * 2) + 3.99,
          deliveryAddress:
              customers[1].address ?? '789 Pine Avenue, New York, NY 10002',
          status: OrderStatus.accepted,
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
        restaurant: getDummyRestaurant(),
        itemsWithDetails: [
          CartItemWithDetails(
            menuItemId: dishes[2].id,
            menuItem: dishes[2],
            quantity: 1,
          ),
          CartItemWithDetails(
            menuItemId: dishes[3].id,
            menuItem: dishes[3],
            quantity: 2,
          ),
        ],
      ),
      OrderWithDetails(
        order: Order(
          id: _uuid.v4(),
          customerId: customers[2].id,
          restaurantId: _uuid.v4(),
          items: [
            CartItem(menuItemId: dishes[0].id, quantity: 1),
            CartItem(menuItemId: dishes[4].id, quantity: 1),
          ],
          subtotal: dishes[0].price + dishes[4].price,
          deliveryFee: 3.99,
          total: dishes[0].price + dishes[4].price + 3.99,
          deliveryAddress:
              customers[2].address ?? '321 Elm Street, New York, NY 10003',
          status: OrderStatus.preparing,
          createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
        ),
        restaurant: getDummyRestaurant(),
        itemsWithDetails: [
          CartItemWithDetails(
            menuItemId: dishes[0].id,
            menuItem: dishes[0],
            quantity: 1,
          ),
          CartItemWithDetails(
            menuItemId: dishes[4].id,
            menuItem: dishes[4],
            quantity: 1,
          ),
        ],
      ),
      OrderWithDetails(
        order: Order(
          id: _uuid.v4(),
          customerId: customers[3].id,
          restaurantId: _uuid.v4(),
          items: [
            CartItem(menuItemId: dishes[1].id, quantity: 1),
          ],
          subtotal: dishes[1].price,
          deliveryFee: 3.99,
          total: dishes[1].price + 3.99,
          deliveryAddress:
              customers[3].address ?? '654 Maple Drive, New York, NY 10004',
          status: OrderStatus.delivered,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        restaurant: getDummyRestaurant(),
        itemsWithDetails: [
          CartItemWithDetails(
            menuItemId: dishes[1].id,
            menuItem: dishes[1],
            quantity: 1,
          ),
        ],
      ),
    ];
  }

  // Dummy Customers Data
  static List<CustomerProfile> getDummyCustomers() {
    return [
      CustomerProfile(
        id: _uuid.v4(),
        name: 'John Smith',
        email: 'john.smith@email.com',
        phone: '+1 (555) 123-4567',
        address: '456 Oak Street, New York, NY 10001',
        deliveryAddress: '456 Oak Street, New York, NY 10001',
      ),
      CustomerProfile(
        id: _uuid.v4(),
        name: 'Sarah Johnson',
        email: 'sarah.johnson@email.com',
        phone: '+1 (555) 234-5678',
        address: '789 Pine Avenue, New York, NY 10002',
        deliveryAddress: '789 Pine Avenue, New York, NY 10002',
      ),
      CustomerProfile(
        id: _uuid.v4(),
        name: 'Mike Wilson',
        email: 'mike.wilson@email.com',
        phone: '+1 (555) 345-6789',
        address: '321 Elm Street, New York, NY 10003',
        deliveryAddress: '321 Elm Street, New York, NY 10003',
      ),
      CustomerProfile(
        id: _uuid.v4(),
        name: 'Emily Davis',
        email: 'emily.davis@email.com',
        phone: '+1 (555) 456-7890',
        address: '654 Maple Drive, New York, NY 10004',
        deliveryAddress: '654 Maple Drive, New York, NY 10004',
      ),
    ];
  }

  // Dummy Reviews Data
  static List<Review> getDummyReviews() {
    final customers = getDummyCustomers();
    final dishes = getDummyDishes();

    return [
      Review(
        id: _uuid.v4(),
        userId: customers[0].id,
        restaurantId: _uuid.v4(),
        menuItemId: dishes[0].id,
        rating: 5,
        text:
            'Amazing pizza! The crust was perfect and the ingredients were fresh.',
        userName: customers[0].name,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      Review(
        id: _uuid.v4(),
        userId: customers[1].id,
        restaurantId: _uuid.v4(),
        menuItemId: dishes[1].id,
        rating: 4,
        text: 'Great carbonara! Very creamy and flavorful.',
        userName: customers[1].name,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      Review(
        id: _uuid.v4(),
        userId: customers[2].id,
        restaurantId: _uuid.v4(),
        menuItemId: dishes[2].id,
        rating: 5,
        text: 'Best chicken parmesan I\'ve ever had! Highly recommended.',
        userName: customers[2].name,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Review(
        id: _uuid.v4(),
        userId: customers[3].id,
        restaurantId: _uuid.v4(),
        menuItemId: dishes[3].id,
        rating: 4,
        text: 'Fresh and crisp salad. The dressing was perfect.',
        userName: customers[3].name,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Review(
        id: _uuid.v4(),
        userId: customers[0].id,
        restaurantId: _uuid.v4(),
        menuItemId: dishes[4].id,
        rating: 5,
        text: 'Incredible tiramisu! The perfect ending to a great meal.',
        userName: customers[0].name,
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
      ),
    ];
  }

  // Dummy Analytics Data
  static RestaurantAnalytics getDummyAnalytics() {
    return RestaurantAnalytics(
      restaurantId: _uuid.v4(),
      date: DateTime.now(),
      totalOrders: 156,
      totalRevenue: 3847.50,
      newCustomers: 23,
      averageOrderValue: 24.66,
      ordersByStatus: {
        'placed': 5,
        'accepted': 8,
        'preparing': 12,
        'onTheWay': 3,
        'delivered': 125,
        'cancelled': 3,
      },
      revenueByCategory: {
        'Pizza': 1250.00,
        'Pasta': 980.50,
        'Main Course': 1100.25,
        'Salad': 350.75,
        'Dessert': 166.00,
      },
    );
  }

  // Dummy Dish Analytics Data
  static List<DishAnalytics> getDummyDishAnalytics() {
    final dishes = getDummyDishes();

    return [
      DishAnalytics(
        dishId: dishes[0].id,
        dishName: dishes[0].name,
        totalOrders: 45,
        totalRevenue: 854.55,
        averageRating: 4.8,
        reviewCount: 23,
        lastOrdered: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      DishAnalytics(
        dishId: dishes[1].id,
        dishName: dishes[1].name,
        totalOrders: 38,
        totalRevenue: 873.62,
        averageRating: 4.6,
        reviewCount: 19,
        lastOrdered: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      DishAnalytics(
        dishId: dishes[2].id,
        dishName: dishes[2].name,
        totalOrders: 32,
        totalRevenue: 799.68,
        averageRating: 4.9,
        reviewCount: 15,
        lastOrdered: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
      DishAnalytics(
        dishId: dishes[3].id,
        dishName: dishes[3].name,
        totalOrders: 28,
        totalRevenue: 419.72,
        averageRating: 4.4,
        reviewCount: 12,
        lastOrdered: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      DishAnalytics(
        dishId: dishes[4].id,
        dishName: dishes[4].name,
        totalOrders: 22,
        totalRevenue: 197.78,
        averageRating: 4.7,
        reviewCount: 8,
        lastOrdered: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ];
  }
}
