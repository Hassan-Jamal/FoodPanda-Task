import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:food_panda/model/core_models.dart';
import 'package:food_panda/providers/auth_provider.dart';

class DishListScreen extends ConsumerStatefulWidget {
  const DishListScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<DishListScreen> createState() => _DishListScreenState();
}

class _DishListScreenState extends ConsumerState<DishListScreen> {
  String? _restaurantId;

  @override
  void initState() {
    super.initState();
    _loadRestaurantId();
  }

  Future<void> _loadRestaurantId() async {
    final userProfile = await ref.read(authRepositoryProvider).getCurrentUserProfile();
    if (userProfile?.role == UserRole.restaurant_owner) {
      final query = await FirebaseFirestore.instance
          .collection('restaurants')
          .where('ownerId', isEqualTo: userProfile!.id)
          .limit(1)
          .get();
      
      if (query.docs.isNotEmpty) {
        setState(() {
          _restaurantId = query.docs.first.id;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_restaurantId == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Dishes'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.go('/owner/dishes/add'),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('restaurants')
            .doc(_restaurantId)
            .collection('menu')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final dishes = snapshot.data?.docs
              .map((doc) => MenuItem.fromMap(doc.data() as Map<String, dynamic>))
              .toList() ?? [];

          if (dishes.isEmpty) {
            return const Center(
              child: Text('No dishes found. Add your first dish!'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: dishes.length,
            itemBuilder: (context, index) {
              final dish = dishes[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      dish.imageUrl,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 60,
                        height: 60,
                        color: Colors.grey[300],
                        child: const Icon(Icons.restaurant_menu),
                      ),
                    ),
                  ),
                  title: Text(dish.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dish.description),
                      Text(
                        '\$${dish.price.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'edit') {
                        context.go('/owner/dishes/edit/${dish.id}');
                      } else if (value == 'delete') {
                        _deleteDish(dish.id);
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _deleteDish(String dishId) async {
    try {
      await FirebaseFirestore.instance
          .collection('restaurants')
          .doc(_restaurantId)
          .collection('menu')
          .doc(dishId)
          .delete();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dish deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting dish: $e')),
      );
    }
  }
}
