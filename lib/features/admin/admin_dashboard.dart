import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:food_panda/providers/auth_provider.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authRepositoryProvider).logout();
              if (context.mounted) {
                context.go('/role-selection');
              }
            },
          ),
        ],
      ),
      body: authState.when(
        data: (user) {
          if (user == null) {
            return const Center(
              child: Text('No user logged in'),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, Admin!',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.purple,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Manage your FoodPanda platform',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Admin Actions Grid
                Text(
                  'Admin Actions',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                  children: [
                    _buildAdminCard(
                      context,
                      icon: Icons.restaurant,
                      title: 'Restaurants',
                      subtitle: 'Manage restaurants',
                      color: Colors.blue,
                      onTap: () {
                        // TODO: Navigate to restaurants management
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Restaurants management coming soon')),
                        );
                      },
                    ),
                    _buildAdminCard(
                      context,
                      icon: Icons.delivery_dining,
                      title: 'Riders',
                      subtitle: 'Manage delivery riders',
                      color: Colors.green,
                      onTap: () {
                        // TODO: Navigate to riders management
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Riders management coming soon')),
                        );
                      },
                    ),
                    _buildAdminCard(
                      context,
                      icon: Icons.shopping_cart,
                      title: 'Orders',
                      subtitle: 'View all orders',
                      color: Colors.orange,
                      onTap: () {
                        // TODO: Navigate to orders management
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Orders management coming soon')),
                        );
                      },
                    ),
                    _buildAdminCard(
                      context,
                      icon: Icons.analytics,
                      title: 'Analytics',
                      subtitle: 'Platform analytics',
                      color: Colors.purple,
                      onTap: () {
                        // TODO: Navigate to analytics
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Analytics coming soon')),
                        );
                      },
                    ),
                    _buildAdminCard(
                      context,
                      icon: Icons.people,
                      title: 'Users',
                      subtitle: 'Manage users',
                      color: Colors.teal,
                      onTap: () {
                        // TODO: Navigate to users management
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Users management coming soon')),
                        );
                      },
                    ),
                    _buildAdminCard(
                      context,
                      icon: Icons.settings,
                      title: 'Settings',
                      subtitle: 'Platform settings',
                      color: Colors.grey,
                      onTap: () {
                        // TODO: Navigate to settings
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Settings coming soon')),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Quick Stats
                Text(
                  'Quick Stats',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.restaurant,
                                size: 32,
                                color: Colors.blue,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '0',
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Restaurants',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.people,
                                size: 32,
                                color: Colors.green,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '0',
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Users',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
    );
  }

  Widget _buildAdminCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 32,
                color: color,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
