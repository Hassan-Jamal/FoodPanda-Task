import 'package:flutter/material.dart';
import 'package:food_panda/Delivery%20Rider/rider_dashboard.dart';
import 'package:go_router/go_router.dart';
import 'package:food_panda/dashboard/splash_screen.dart';
import 'package:food_panda/dashboard/welcome.dart';
import 'package:food_panda/features/auth/role_selection.dart';
import 'package:food_panda/features/auth/customer/customer_auth.dart';
import 'package:food_panda/features/auth/customer/customer_login.dart';
import 'package:food_panda/features/auth/customer/customer_signup.dart';
import 'package:food_panda/features/auth/owner/owner_auth.dart';
import 'package:food_panda/features/auth/owner/owner_login.dart';
import 'package:food_panda/features/auth/owner/owner_signup.dart';
import 'package:food_panda/features/auth/rider/rider_auth.dart';
import 'package:food_panda/features/auth/rider/rider_login.dart';
import 'package:food_panda/features/auth/rider/rider_signup.dart';
import 'package:food_panda/features/auth/admin/admin_login.dart';
import 'package:food_panda/features/admin/admin_dashboard.dart';
import 'package:food_panda/features/restaurant_owner/auth/owner_signup.dart';
import 'package:food_panda/features/restaurant_owner/profile/restaurant_profile.dart';
import 'package:food_panda/features/restaurant_owner/dashboard/restaurant_owner_dashboard.dart';
import 'package:food_panda/features/restaurant_owner/dishes/dish_management_screen.dart';
import 'package:food_panda/features/restaurant_owner/dishes/add_edit_dish_screen.dart';
import 'package:food_panda/features/restaurant_owner/orders/orders_management_screen.dart';
import 'package:food_panda/features/restaurant_owner/reviews/reviews_ratings_screen.dart';
import 'package:food_panda/features/restaurant_owner/analytics/analytics_dashboard_screen.dart';
import 'package:food_panda/features/customer/home.dart' as customer;
import 'package:food_panda/features/customer/cart.dart' as customer;
import 'package:food_panda/features/customer/checkout.dart' as customer;
import 'package:food_panda/features/customer/orders.dart' as customer;
import 'package:food_panda/features/customer/tracking.dart' as customer;
import 'package:food_panda/features/customer/profile/customer_profile_screen.dart';
import 'package:food_panda/features/customer/restaurant/restaurant_detail_screen.dart';
import 'package:food_panda/features/customer/order_tracking_screen.dart';
import 'package:food_panda/Delivery Rider/rider_profile.dart';
import 'package:food_panda/Delivery Rider/rider_requests.dart';
import 'package:food_panda/Delivery Rider/rider_request_details.dart';
import 'package:food_panda/Delivery Rider/rider_map_navigation.dart';
import 'package:food_panda/Delivery Rider/rider_status_update.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../Delivery Rider/rider_map_navigation.dart';


class AppRouter {
  static final GoRouter router = GoRouter(
    routes: <GoRoute>[
      GoRoute(
        path: '/',
        builder: (BuildContext context, GoRouterState state) => SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (BuildContext context, GoRouterState state) =>
            const WelcomeScreen(),
      ),
      GoRoute(
        path: '/role-selection',
        builder: (BuildContext context, GoRouterState state) =>
            const RoleSelectionScreen(),
      ),
      GoRoute(
        path: '/auth/customer',
        builder: (BuildContext context, GoRouterState state) =>
            const CustomerAuthScreen(),
      ),
      GoRoute(
        path: '/auth/customer/login',
        builder: (BuildContext context, GoRouterState state) =>
            const CustomerLoginScreen(),
      ),
      GoRoute(
        path: '/auth/customer/signup',
        builder: (BuildContext context, GoRouterState state) =>
            const CustomerSignupScreen(),
      ),
      GoRoute(
        path: '/auth/owner',
        builder: (BuildContext context, GoRouterState state) =>
            const OwnerAuthScreen(),
      ),
      GoRoute(
        path: '/auth/owner/login',
        builder: (BuildContext context, GoRouterState state) =>
            const OwnerLoginScreen(),
      ),
      GoRoute(
        path: '/auth/owner/signup',
        builder: (BuildContext context, GoRouterState state) =>
            const OwnerSignupScreen(),
      ),
      GoRoute(
        path: '/auth/rider',
        builder: (BuildContext context, GoRouterState state) =>
            const RiderAuthScreen(),
      ),
      GoRoute(
        path: '/auth/rider/login',
        builder: (BuildContext context, GoRouterState state) =>
            const RiderLoginScreen(),
      ),
      GoRoute(
        path: '/auth/rider/signup',
        builder: (BuildContext context, GoRouterState state) =>
            const RiderSignupScreen(),
      ),
      GoRoute(
        path: '/auth/admin',
        builder: (BuildContext context, GoRouterState state) =>
            const AdminLoginScreen(),
      ),
      GoRoute(
        path: '/admin/dashboard',
        builder: (BuildContext context, GoRouterState state) =>
            const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (BuildContext context, GoRouterState state) =>
            const OwnerLoginScreen(),
      ),
      GoRoute(
        path: '/owner/login',
        builder: (BuildContext context, GoRouterState state) =>
            const OwnerLoginScreen(),
      ),
      GoRoute(
        path: '/owner/register',
        builder: (BuildContext context, GoRouterState state) =>
            const OwnerRegisterScreen(),
      ),
      GoRoute(
        path: '/owner/profile',
        builder: (BuildContext context, GoRouterState state) =>
            const RestaurantProfileScreen(),
      ),
      GoRoute(
        path: '/owner/dashboard',
        builder: (BuildContext context, GoRouterState state) =>
            const RestaurantOwnerDashboard(),
      ),
      GoRoute(
        path: '/owner/dishes',
        builder: (BuildContext context, GoRouterState state) =>
            const DishManagementScreen(),
      ),
      GoRoute(
        path: '/owner/dishes/add',
        builder: (BuildContext context, GoRouterState state) =>
            const AddEditDishScreen(),
      ),
      GoRoute(
        path: '/owner/dishes/edit/:dishId',
        builder: (BuildContext context, GoRouterState state) {
          final dishId = state.pathParameters['dishId']!;
          return AddEditDishScreen(dishId: dishId);
        },
      ),
      GoRoute(
        path: '/owner/orders',
        builder: (BuildContext context, GoRouterState state) =>
            const OrdersManagementScreen(),
      ),
      GoRoute(
        path: '/owner/analytics',
        builder: (BuildContext context, GoRouterState state) =>
            const AnalyticsDashboardScreen(),
      ),
      GoRoute(
        path: '/owner/reviews',
        builder: (BuildContext context, GoRouterState state) =>
            const ReviewsRatingsScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (BuildContext context, GoRouterState state) =>
            const customer.CustomerHomeScreen(),
      ),
      GoRoute(
        path: '/cart',
        builder: (BuildContext context, GoRouterState state) =>
            const customer.CartScreen(),
      ),
      GoRoute(
        path: '/checkout',
        builder: (BuildContext context, GoRouterState state) =>
            const customer.CheckoutScreen(),
      ),
      GoRoute(
        path: '/orders',
        builder: (BuildContext context, GoRouterState state) =>
            const customer.OrdersScreen(),
      ),
    GoRoute(
  path: '/orders/:orderId',
  builder: (context, state) {
    final orderId = state.pathParameters['orderId']!;
    return customer.TrackingScreen(orderId: orderId); // Pass orderId here
  },
),


      GoRoute(
        path: '/profile',
        builder: (BuildContext context, GoRouterState state) =>
            const CustomerProfileScreen(),
      ),
      GoRoute(
        path: '/restaurant/:restaurantId',
        builder: (BuildContext context, GoRouterState state) {
          final restaurantId = state.pathParameters['restaurantId']!;
          return RestaurantDetailScreen(restaurantId: restaurantId);
        },
      ),
      GoRoute(
        path: '/orders/:orderId',
        builder: (BuildContext context, GoRouterState state) {
          final orderId = state.pathParameters['orderId']!;
          return OrderTrackingScreen(orderId: orderId);
        },
      ),

      GoRoute(
        path: '/rider/dashboard',
        builder: (context, state) => const RiderDashboard(),
      ),
      GoRoute(
        path: '/rider/profile',
        builder: (context, state) => const RiderProfile(),
      ),
      GoRoute(
        path: '/rider/requests',
        builder: (context, state) => const RiderRequests(),
      ),
      GoRoute(
        path: '/rider/request-details',
        builder: (context, state) =>
            RiderRequestDetails(orderId: state.extra as String),
      ),
      
      GoRoute(
  path: '/rider/map',
  builder: (context, state) {
    final extra = state.extra as Map? ?? {};

    final orderId = extra['orderId'] as String? ?? '';
    final riderId = extra['riderId'] as String? ?? '';

    final pickupMap = extra['pickup'] as Map<String, dynamic>?;
    final dropMap = extra['drop'] as Map<String, dynamic>?;

    final pickupAddress = pickupMap != null
        ? pickupMap['address'] as String? ?? 'No pickup address'
        : 'No pickup address';

    final dropAddress = dropMap != null
        ? dropMap['address'] as String? ?? 'No drop address'
        : 'No drop address';

    return RiderMapNavigation(
      orderId: orderId,
      riderId: riderId,
      pickupAddress: pickupAddress,
      dropAddress: dropAddress,
    );
  },
),


      GoRoute(
  path: '/rider/status',
  builder: (context, state) {
    final orderId = state.extra is String ? state.extra as String : null;

    if (orderId == null || orderId.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(
          child: Text('No order ID provided!', style: TextStyle(fontSize: 18)),
        ),
      );
    }

    return RiderStatusUpdate(orderId: orderId);
  },
),


      // Role-based shells will be added here later
    ],
  );
}
