import 'package:equatable/equatable.dart';

enum UserRole { customer, restaurant_owner, rider, admin }

class UserProfile extends Equatable {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String? address;
  final String? photoUrl;
  final UserRole role;
  final bool approved; // For restaurant owners

  const UserProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.role,
    this.address,
    this.photoUrl,
    this.approved = true, // Default to true for customers
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
        'photoUrl': photoUrl,
        'role': role.name,
        'approved': approved,
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
        id: map['id'] as String,
        name: map['name'] as String,
        phone: map['phone'] as String,
        email: map['email'] as String,
        address: map['address'] as String?,
        photoUrl: map['photoUrl'] as String?,
        role: UserRole.values.firstWhere((e) => e.name == map['role']),
        approved: map['approved'] as bool? ?? true,
      );

  @override
  List<Object?> get props =>
      [id, name, phone, email, address, photoUrl, role, approved];
}

// Customer Profile - extends UserProfile with customer-specific fields
class CustomerProfile extends UserProfile {
  final String? deliveryAddress;
  final List<String> favoriteRestaurants;

  const CustomerProfile({
    required super.id,
    required super.name,
    required super.phone,
    required super.email,
    super.address,
    super.photoUrl,
    super.approved = true,
    this.deliveryAddress,
    this.favoriteRestaurants = const [],
  }) : super(role: UserRole.customer);

  Map<String, dynamic> toMap() => {
        ...super.toMap(),
        'deliveryAddress': deliveryAddress,
        'favoriteRestaurants': favoriteRestaurants,
      };

  factory CustomerProfile.fromMap(Map<String, dynamic> map) => CustomerProfile(
        id: map['id'] as String,
        name: map['name'] as String,
        phone: map['phone'] as String,
        email: map['email'] as String,
        address: map['address'] as String?,
        photoUrl: map['photoUrl'] as String?,
        approved: map['approved'] as bool? ?? true,
        deliveryAddress: map['deliveryAddress'] as String?,
        favoriteRestaurants: List<String>.from(map['favoriteRestaurants'] ?? []),
      );

  @override
  List<Object?> get props => [...super.props, deliveryAddress, favoriteRestaurants];
}

// Restaurant Owner Profile
class OwnerProfile extends UserProfile {
  final String? restaurantName;
  final String? restaurantLogoUrl;
  final String? restaurantDescription;
  final String? restaurantAddress;
  final double? latitude;
  final double? longitude;

  const OwnerProfile({
    required super.id,
    required super.name,
    required super.phone,
    required super.email,
    super.address,
    super.photoUrl,
    super.approved = false, // Owners need approval
    this.restaurantName,
    this.restaurantLogoUrl,
    this.restaurantDescription,
    this.restaurantAddress,
    this.latitude,
    this.longitude,
  }) : super(role: UserRole.restaurant_owner);

  Map<String, dynamic> toMap() => {
        ...super.toMap(),
        'restaurantName': restaurantName,
        'restaurantLogoUrl': restaurantLogoUrl,
        'restaurantDescription': restaurantDescription,
        'restaurantAddress': restaurantAddress,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory OwnerProfile.fromMap(Map<String, dynamic> map) => OwnerProfile(
        id: map['id'] as String,
        name: map['name'] as String,
        phone: map['phone'] as String,
        email: map['email'] as String,
        address: map['address'] as String?,
        photoUrl: map['photoUrl'] as String?,
        approved: map['approved'] as bool? ?? false,
        restaurantName: map['restaurantName'] as String?,
        restaurantLogoUrl: map['restaurantLogoUrl'] as String?,
        restaurantDescription: map['restaurantDescription'] as String?,
        restaurantAddress: map['restaurantAddress'] as String?,
        latitude: map['latitude'] as double?,
        longitude: map['longitude'] as double?,
      );

  @override
  List<Object?> get props => [
        ...super.props,
        restaurantName,
        restaurantLogoUrl,
        restaurantDescription,
        restaurantAddress,
        latitude,
        longitude,
      ];
}

// Rider Profile
class RiderProfile extends UserProfile {
  final String? vehicleType;
  final String? vehicleNumber;
  final String? licenseNumber;
  final double? currentLatitude;
  final double? currentLongitude;
  final bool isAvailable;

  const RiderProfile({
    required super.id,
    required super.name,
    required super.phone,
    required super.email,
    super.address,
    super.photoUrl,
    super.approved = true,
    this.vehicleType,
    this.vehicleNumber,
    this.licenseNumber,
    this.currentLatitude,
    this.currentLongitude,
    this.isAvailable = false,
  }) : super(role: UserRole.rider);

  Map<String, dynamic> toMap() => {
        ...super.toMap(),
        'vehicleType': vehicleType,
        'vehicleNumber': vehicleNumber,
        'licenseNumber': licenseNumber,
        'currentLatitude': currentLatitude,
        'currentLongitude': currentLongitude,
        'isAvailable': isAvailable,
      };

  factory RiderProfile.fromMap(Map<String, dynamic> map) => RiderProfile(
        id: map['id'] as String,
        name: map['name'] as String,
        phone: map['phone'] as String,
        email: map['email'] as String,
        address: map['address'] as String?,
        photoUrl: map['photoUrl'] as String?,
        approved: map['approved'] as bool? ?? true,
        vehicleType: map['vehicleType'] as String?,
        vehicleNumber: map['vehicleNumber'] as String?,
        licenseNumber: map['licenseNumber'] as String?,
        currentLatitude: map['currentLatitude'] as double?,
        currentLongitude: map['currentLongitude'] as double?,
        isAvailable: map['isAvailable'] as bool? ?? false,
      );

  @override
  List<Object?> get props => [
        ...super.props,
        vehicleType,
        vehicleNumber,
        licenseNumber,
        currentLatitude,
        currentLongitude,
        isAvailable,
      ];
}

// Admin Profile
class AdminProfile extends UserProfile {
  final String? adminLevel;
  final List<String> permissions;

  const AdminProfile({
    required super.id,
    required super.name,
    required super.phone,
    required super.email,
    super.address,
    super.photoUrl,
    super.approved = true,
    this.adminLevel,
    this.permissions = const [],
  }) : super(role: UserRole.admin);

  Map<String, dynamic> toMap() => {
        ...super.toMap(),
        'adminLevel': adminLevel,
        'permissions': permissions,
      };

  factory AdminProfile.fromMap(Map<String, dynamic> map) => AdminProfile(
        id: map['id'] as String,
        name: map['name'] as String,
        phone: map['phone'] as String,
        email: map['email'] as String,
        address: map['address'] as String?,
        photoUrl: map['photoUrl'] as String?,
        approved: map['approved'] as bool? ?? true,
        adminLevel: map['adminLevel'] as String?,
        permissions: List<String>.from(map['permissions'] ?? []),
      );

  @override
  List<Object?> get props => [...super.props, adminLevel, permissions];
}

class Restaurant extends Equatable {
  final String id;
  final String name;
  final String category;
  final String description;
  final String coverImageUrl;
  final double rating;
  final int ratingCount;
  final bool isOpen;
  final String ownerId;
  final String address;
  final double latitude;
  final double longitude;
  final String? logoUrl;

  const Restaurant({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.coverImageUrl,
    required this.rating,
    required this.ratingCount,
    required this.isOpen,
    required this.ownerId,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.logoUrl,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'description': description,
        'coverImageUrl': coverImageUrl,
        'rating': rating,
        'ratingCount': ratingCount,
        'isOpen': isOpen,
        'ownerId': ownerId,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'logoUrl': logoUrl,
      };

  factory Restaurant.fromMap(Map<String, dynamic> map) => Restaurant(
        id: map['id'] as String,
        name: map['name'] as String,
        category: map['category'] as String,
        description: map['description'] as String,
        coverImageUrl: map['coverImageUrl'] as String,
        rating: (map['rating'] as num).toDouble(),
        ratingCount: map['ratingCount'] as int,
        isOpen: map['isOpen'] as bool,
        ownerId: map['ownerId'] as String,
        address: map['address'] as String,
        latitude: (map['latitude'] as num).toDouble(),
        longitude: (map['longitude'] as num).toDouble(),
        logoUrl: map['logoUrl'] as String?,
      );

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        description,
        coverImageUrl,
        rating,
        ratingCount,
        isOpen,
        ownerId,
        address,
        latitude,
        longitude,
        logoUrl
      ];
}

class MenuItem extends Equatable {
  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final List<String> tags;
  final String category;
  final bool isAvailable;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MenuItem({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.tags,
    required this.category,
    this.isAvailable = true,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'restaurantId': restaurantId,
        'name': name,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
        'tags': tags,
        'category': category,
        'isAvailable': isAvailable,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory MenuItem.fromMap(Map<String, dynamic> map) => MenuItem(
        id: map['id'] as String,
        restaurantId: map['restaurantId'] as String,
        name: map['name'] as String,
        description: map['description'] as String,
        price: (map['price'] as num).toDouble(),
        imageUrl: map['imageUrl'] as String,
        tags: (map['tags'] as List).cast<String>(),
        category: map['category'] as String,
        isAvailable: map['isAvailable'] as bool? ?? true,
        createdAt: DateTime.parse(map['createdAt'] as String),
        updatedAt: DateTime.parse(map['updatedAt'] as String),
      );

  MenuItem copyWith({
    String? id,
    String? restaurantId,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    List<String>? tags,
    String? category,
    bool? isAvailable,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MenuItem(
      id: id ?? this.id,
      restaurantId: restaurantId ?? this.restaurantId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      tags: tags ?? this.tags,
      category: category ?? this.category,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props =>
      [id, restaurantId, name, description, price, imageUrl, tags, category, isAvailable, createdAt, updatedAt];
}

class CartItem extends Equatable {
  final String menuItemId;
  final int quantity;

  const CartItem({required this.menuItemId, required this.quantity});

  Map<String, dynamic> toMap() => {
        'menuItemId': menuItemId,
        'quantity': quantity,
      };

  factory CartItem.fromMap(Map<String, dynamic> map) => CartItem(
        menuItemId: map['menuItemId'] as String,
        quantity: map['quantity'] as int,
      );

  @override
  List<Object?> get props => [menuItemId, quantity];
}

enum OrderStatus { placed, accepted, preparing, onTheWay, delivered, cancelled;

   this.final isNotEmpty=false; }

class Order extends Equatable {
  final String id;
  final String customerId;
  final String restaurantId;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String deliveryAddress;
  final OrderStatus status;
  final DateTime createdAt;
  final String? riderId;

  const Order({
    required this.id,
    required this.customerId,
    required this.restaurantId,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.deliveryAddress,
    required this.status,
    required this.createdAt,
    this.riderId,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'customerId': customerId,
        'restaurantId': restaurantId,
        'items': items.map((e) => e.toMap()).toList(),
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'total': total,
        'deliveryAddress': deliveryAddress,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'riderId': riderId,
      };

  factory Order.fromMap(Map<String, dynamic> map) => Order(
        id: map['id'] as String,
        customerId: map['customerId'] as String,
        restaurantId: map['restaurantId'] as String,
        items: (map['items'] as List)
            .map((e) => CartItem.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        subtotal: (map['subtotal'] as num).toDouble(),
        deliveryFee: (map['deliveryFee'] as num).toDouble(),
        total: (map['total'] as num).toDouble(),
        deliveryAddress: map['deliveryAddress'] as String,
        status: OrderStatus.values.firstWhere((e) => e.name == map['status']),
        createdAt: DateTime.parse(map['createdAt'] as String),
        riderId: map['riderId'] as String?,
      );

  @override
  List<Object?> get props => [
        id,
        customerId,
        restaurantId,
        items,
        subtotal,
        deliveryFee,
        total,
        deliveryAddress,
        status,
        createdAt,
        riderId,
      ];
}

class Review extends Equatable {
  final String id;
  final String userId;
  final String restaurantId;
  final String? menuItemId;
  final int rating; // 1-5
  final String text;
  final DateTime createdAt;
  final String userName;

  const Review({
    required this.id,
    required this.userId,
    required this.restaurantId,
    this.menuItemId,
    required this.rating,
    required this.text,
    required this.createdAt,
    required this.userName,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'restaurantId': restaurantId,
        'menuItemId': menuItemId,
        'rating': rating,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
        'userName': userName,
      };

  factory Review.fromMap(Map<String, dynamic> map) => Review(
        id: map['id'] as String,
        userId: map['userId'] as String,
        restaurantId: map['restaurantId'] as String,
        menuItemId: map['menuItemId'] as String?,
        rating: map['rating'] as int,
        text: map['text'] as String,
        createdAt: DateTime.parse(map['createdAt'] as String),
        userName: map['userName'] as String? ?? 'Anonymous',
      );

  @override
  List<Object?> get props =>
      [id, userId, restaurantId, menuItemId, rating, text, createdAt, userName];
}

// Payment Method enum
enum PaymentMethod { cashOnDelivery, creditCard, debitCard }

// Cart Item with MenuItem details for UI
class CartItemWithDetails extends Equatable {
  final String menuItemId;
  final MenuItem menuItem;
  final int quantity;

  const CartItemWithDetails({
    required this.menuItemId,
    required this.menuItem,
    required this.quantity,
  });

  double get totalPrice => menuItem.price * quantity;

  @override
  List<Object?> get props => [menuItemId, menuItem, quantity];

  get restaurantName => null;
}

// Order with additional details for UI
class OrderWithDetails extends Equatable {
  final Order order;
  final Restaurant restaurant;
  final List<CartItemWithDetails> itemsWithDetails;

  const OrderWithDetails({
    required this.order,
    required this.restaurant,
    required this.itemsWithDetails,
  });

  @override
  List<Object?> get props => [order, restaurant, itemsWithDetails];
}

// Analytics Models
class RestaurantAnalytics extends Equatable {
  final String restaurantId;
  final DateTime date;
  final int totalOrders;
  final double totalRevenue;
  final int newCustomers;
  final double averageOrderValue;
  final Map<String, int> ordersByStatus;
  final Map<String, double> revenueByCategory;

  const RestaurantAnalytics({
    required this.restaurantId,
    required this.date,
    required this.totalOrders,
    required this.totalRevenue,
    required this.newCustomers,
    required this.averageOrderValue,
    required this.ordersByStatus,
    required this.revenueByCategory,
  });

  Map<String, dynamic> toMap() => {
        'restaurantId': restaurantId,
        'date': date.toIso8601String(),
        'totalOrders': totalOrders,
        'totalRevenue': totalRevenue,
        'newCustomers': newCustomers,
        'averageOrderValue': averageOrderValue,
        'ordersByStatus': ordersByStatus,
        'revenueByCategory': revenueByCategory,
      };

  factory RestaurantAnalytics.fromMap(Map<String, dynamic> map) => RestaurantAnalytics(
        restaurantId: map['restaurantId'] as String,
        date: DateTime.parse(map['date'] as String),
        totalOrders: map['totalOrders'] as int,
        totalRevenue: (map['totalRevenue'] as num).toDouble(),
        newCustomers: map['newCustomers'] as int,
        averageOrderValue: (map['averageOrderValue'] as num).toDouble(),
        ordersByStatus: Map<String, int>.from(map['ordersByStatus'] ?? {}),
        revenueByCategory: Map<String, double>.from(map['revenueByCategory'] ?? {}),
      );

  @override
  List<Object?> get props => [
        restaurantId,
        date,
        totalOrders,
        totalRevenue,
        newCustomers,
        averageOrderValue,
        ordersByStatus,
        revenueByCategory,
      ];

  void filterByPeriod(DateTime startDate, DateTime endDate) {}
}

class DishAnalytics {
  final String dishId;
  final String dishName;
  final int totalOrders;
  final double totalRevenue;
  final double averageRating;
  final int reviewCount;
  final DateTime lastOrdered;

  DishAnalytics({
    required this.dishId,
    required this.dishName,
    required this.totalOrders,
    required this.totalRevenue,
    required this.averageRating,
    required this.reviewCount,
    required this.lastOrdered,
  });

  Map<String, dynamic> toMap() => {
        'dishId': dishId,
        'dishName': dishName,
        'totalOrders': totalOrders,
        'totalRevenue': totalRevenue,
        'averageRating': averageRating,
        'reviewCount': reviewCount,
        'lastOrdered': lastOrdered.toIso8601String(),
      };

  factory DishAnalytics.fromMap(Map<String, dynamic> map) => DishAnalytics(
        dishId: map['dishId'] as String,
        dishName: map['dishName'] as String,
        totalOrders: map['totalOrders'] as int,
        totalRevenue: (map['totalRevenue'] as num).toDouble(),
        averageRating: (map['averageRating'] as num).toDouble(),
        reviewCount: map['reviewCount'] as int,
        lastOrdered: DateTime.parse(map['lastOrdered'] as String),
      );

  @override
  List<Object?> get props => [
        dishId,
        dishName,
        totalOrders,
        totalRevenue,
        averageRating,
        reviewCount,
        lastOrdered,
      ];
}
