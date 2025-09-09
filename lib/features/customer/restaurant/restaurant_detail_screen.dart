import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:food_panda/providers/customer_providers.dart';
import 'package:food_panda/model/core_models.dart';
import 'package:food_panda/features/customer/reviews/review_screen.dart';
import 'package:food_panda/data/menu_data.dart'; // ✅ Import hardcoded menu

class RestaurantDetailScreen extends ConsumerStatefulWidget {
  final String restaurantId;

  const RestaurantDetailScreen({
    Key? key,
    required this.restaurantId,
  }) : super(key: key);

  @override
  ConsumerState<RestaurantDetailScreen> createState() =>
      _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState
    extends ConsumerState<RestaurantDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final restaurantAsync = ref.watch(restaurantProvider(widget.restaurantId));

    // ✅ Instead of Firestore, get menu from hardcoded data
    final menuItems = hardcodedMenu
        .where((m) => m.restaurantId == widget.restaurantId)
        .toList();

    return Scaffold(
      body: restaurantAsync.when(
        data: (restaurant) {
          if (restaurant == null) {
            return const Center(
              child: Text('Restaurant not found'),
            );
          }

          return CustomScrollView(
            slivers: [
              // 🔹 Same SliverAppBar and Restaurant Info as before
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: CachedNetworkImage(
                    imageUrl: restaurant.coverImageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        Container(color: Colors.grey[300]),
                    errorWidget: (context, url, error) =>
                        Container(color: Colors.grey[300]),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        restaurant.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        restaurant.description,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 24),

                      // 🔹 Menu Section
                      Text(
                        'Menu',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // 🔹 Hardcoded menu list
              if (menuItems.isEmpty)
                const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text('No menu items available'),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final menuItem = menuItems[index];
                      return _buildMenuItemCard(context, menuItem);
                    },
                    childCount: menuItems.length,
                  ),
                ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 100),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),

      // Floating Cart Button
      floatingActionButton: Consumer(
        builder: (context, ref, child) {
          final cartItems = ref.watch(cartProvider);
          final itemCount =
              cartItems.fold(0, (total, item) => total + item.quantity);

          if (itemCount == 0) return const SizedBox.shrink();

          return FloatingActionButton.extended(
            onPressed: () => context.go('/cart'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.shopping_cart),
            label: Text('Cart ($itemCount)'),
          );
        },
      ),
    );
  }

  // 🔹 Reuse your existing menu item card (works with cartProvider)
  Widget _buildMenuItemCard(BuildContext context, MenuItem menuItem) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: menuItem.imageUrl,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 80,
                  height: 80,
                  color: Colors.grey[300],
                  child: const Icon(Icons.fastfood),
                ),
                errorWidget: (context, url, error) => Container(
                  width: 80,
                  height: 80,
                  color: Colors.grey[300],
                  child: const Icon(Icons.fastfood),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(menuItem.name,
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(menuItem.description,
                      style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(height: 8),
                  Text(
                    'PKR ${menuItem.price.toStringAsFixed(0)}',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary),
                  ),
                ],
              ),
            ),

            // Cart Actions
            Consumer(
              builder: (context, ref, child) {
                final cartItems = ref.watch(cartProvider);
                final cartItem = cartItems.firstWhere(
                  (item) => item.menuItemId == menuItem.id,
                  orElse: () => CartItemWithDetails(
                    menuItemId: menuItem.id,
                    menuItem: menuItem,
                    quantity: 0,
                  ),
                );

                if (cartItem.quantity == 0) {
                  return IconButton(
                    icon: const Icon(Icons.add_circle, color: Colors.green),
                    onPressed: () {
                      ref.read(cartProvider.notifier).addItem(menuItem, 1);
                    },
                  );
                } else {
                  return Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle, color: Colors.red),
                        onPressed: () {
                          ref
                              .read(cartProvider.notifier)
                              .updateQuantity(menuItem.id, cartItem.quantity - 1);
                        },
                      ),
                      Text('${cartItem.quantity}'),
                      IconButton(
                        icon: const Icon(Icons.add_circle, color: Colors.green),
                        onPressed: () {
                          ref
                              .read(cartProvider.notifier)
                              .updateQuantity(menuItem.id, cartItem.quantity + 1);
                        },
                      ),
                    ],
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
