import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../model/core_models.dart';
import '../../../providers/restaurant_owner_providers.dart';

class AnalyticsDashboardScreen extends ConsumerStatefulWidget {
  const AnalyticsDashboardScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AnalyticsDashboardScreen> createState() =>
      _AnalyticsDashboardScreenState();
}

class _AnalyticsDashboardScreenState
    extends ConsumerState<AnalyticsDashboardScreen> {
  String _selectedPeriod = 'Today';

  final List<String> _periods = [
    'Today',
    'This Week',
    'This Month',
    'Last Month',
  ];

  void _loadDummyAnalytics() {
    // Load analytics data
    ref.read(analyticsProvider.notifier).loadAnalyticsForPeriod(
          DateTime.now().subtract(const Duration(days: 30)),
          DateTime.now(),
        );

    // Load dish analytics data
    ref.read(dishAnalyticsProvider.notifier).loadDishAnalytics();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Dummy analytics data loaded successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final analyticsAsync = ref.watch(analyticsProvider);
    final dishAnalyticsAsync = ref.watch(dishAnalyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            onPressed: _loadDummyAnalytics,
            tooltip: 'Load Dummy Analytics',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(analyticsProvider);
              ref.invalidate(dishAnalyticsProvider);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period Selector
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _periods.map((period) {
                    final isSelected = _selectedPeriod == period;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(period),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedPeriod = period;
                          });
                          _loadAnalyticsForPeriod();
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Analytics Overview
            analyticsAsync.when(
              data: (analytics) => analytics != null
                  ? _buildAnalyticsOverview(context, analytics as Analytics)
                  : _buildNoDataState(),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => _buildErrorState(error.toString()),
            ),

            const SizedBox(height: 24),

            // Top Dishes
            Text(
              'Top Performing Dishes',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            dishAnalyticsAsync.when(
              data: (dishAnalytics) => dishAnalytics.isNotEmpty
                  ? _buildTopDishesList(context, dishAnalytics)
                  : _buildNoDishDataState(),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => _buildErrorState(error.toString()),
            ),
          ],
        ),
      ),
    );
  }

  void _loadAnalyticsForPeriod() {
    final now = DateTime.now();
    DateTime startDate;
    DateTime endDate = now;

    switch (_selectedPeriod) {
      case 'Today':
        startDate = DateTime(now.year, now.month, now.day);
        break;
      case 'This Week':
        startDate = now.subtract(Duration(days: now.weekday - 1));
        break;
      case 'This Month':
        startDate = DateTime(now.year, now.month, 1);
        break;
      case 'Last Month':
        final lastMonth = now.month == 1 ? 12 : now.month - 1;
        final lastMonthYear = now.month == 1 ? now.year - 1 : now.year;
        startDate = DateTime(lastMonthYear, lastMonth, 1);
        endDate =
            DateTime(now.year, now.month, 1).subtract(const Duration(days: 1));
        break;
      default:
        startDate = DateTime(now.year, now.month, now.day);
    }

    ref
        .read(analyticsProvider.notifier)
        .loadAnalyticsForPeriod(startDate, endDate);
  }

  // ---------------------------
  // Helper UI Methods
  // ---------------------------

  Widget _buildAnalyticsOverview(BuildContext context, Analytics analytics) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total Orders: ${analytics.totalOrders}'),
            Text('Revenue: \$${analytics.totalRevenue.toStringAsFixed(2)}'),
            Text(
                'Average Rating: ${analytics.averageRating.toStringAsFixed(1)}'),
          ],
        ),
      ),
    );
  }

  Widget _buildTopDishesList(
      BuildContext context, List<DishAnalytics> dishAnalytics) {
    return Column(
      children: dishAnalytics.map((dish) {
        return ListTile(
          title: Text(dish.dishName),
          subtitle: Text('Orders: ${dish.totalOrders}'),
          trailing: Text('\$${dish.totalRevenue.toStringAsFixed(2)}'),
        );
      }).toList(),
    );
  }

  Widget _buildNoDataState() {
    return const Center(
      child: Text('No analytics data available for this period.'),
    );
  }

  Widget _buildNoDishDataState() {
    return const Center(
      child: Text('No dish analytics data available.'),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Text(
        'Error loading analytics: $message',
        style: const TextStyle(color: Colors.red),
      ),
    );
  }
}

// ---------------------------
// Top-level Analytics Class
// ---------------------------
class Analytics {
  final int totalOrders;
  final double totalRevenue;
  final double averageRating;

  Analytics({
    required this.totalOrders,
    required this.totalRevenue,
    required this.averageRating,
  });

  Map<String, dynamic> toMap() {
    return {
      'totalOrders': totalOrders,
      'totalRevenue': totalRevenue,
      'averageRating': averageRating,
    };
  }

  factory Analytics.fromMap(Map<String, dynamic> map) {
    return Analytics(
      totalOrders: map['totalOrders']?.toInt() ?? 0,
      totalRevenue: map['totalRevenue']?.toDouble() ?? 0.0,
      averageRating: map['averageRating']?.toDouble() ?? 0.0,
    );
  }

  String toJson() => json.encode(toMap());

  factory Analytics.fromJson(String source) =>
      Analytics.fromMap(json.decode(source));

  @override
  String toString() =>
      'Analytics(totalOrders: $totalOrders, totalRevenue: $totalRevenue, averageRating: $averageRating)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Analytics &&
        other.totalOrders == totalOrders &&
        other.totalRevenue == totalRevenue &&
        other.averageRating == averageRating;
  }

  @override
  int get hashCode =>
      totalOrders.hashCode ^ totalRevenue.hashCode ^ averageRating.hashCode;
}
