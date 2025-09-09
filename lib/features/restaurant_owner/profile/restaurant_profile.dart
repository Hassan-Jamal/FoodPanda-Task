import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import 'package:food_panda/model/core_models.dart';
import 'package:food_panda/providers/auth_provider.dart';
import 'package:food_panda/services/image_upload_service.dart';
import 'package:food_panda/services/dummy_data_service.dart';

class RestaurantProfileScreen extends ConsumerStatefulWidget {
  const RestaurantProfileScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<RestaurantProfileScreen> createState() =>
      _RestaurantProfileScreenState();
}

class _RestaurantProfileScreenState
    extends ConsumerState<RestaurantProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _categoryController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

  bool _isLoading = false;
  bool _isOpen = true;
  File? _logoImage;
  File? _coverImage;
  String? _logoUrl;
  String? _coverUrl;
  Restaurant? _existingRestaurant;

  final List<String> _categories = [
    'Fast Food',
    'Chinese',
    'Pizza',
    'Desserts',
    'Indian',
    'Italian',
    'Mexican',
    'Thai',
    'Japanese',
    'Mediterranean',
  ];

  @override
  void initState() {
    super.initState();
    _loadExistingRestaurant();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _categoryController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingRestaurant() async {
    final userProfile =
        await ref.read(authRepositoryProvider).getCurrentUserProfile();
    if (userProfile?.role == UserRole.restaurant_owner) {
      final query = await FirebaseFirestore.instance
          .collection('restaurants')
          .where('ownerId', isEqualTo: userProfile!.id)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        setState(() {
          _existingRestaurant = Restaurant.fromMap(query.docs.first.data());
          _nameController.text = _existingRestaurant!.name;
          _descriptionController.text = _existingRestaurant!.description;
          _addressController.text = _existingRestaurant!.address;
          _categoryController.text = _existingRestaurant!.category;
          _latitudeController.text = _existingRestaurant!.latitude.toString();
          _longitudeController.text = _existingRestaurant!.longitude.toString();
          _isOpen = _existingRestaurant!.isOpen;
          _logoUrl = _existingRestaurant!.logoUrl;
          _coverUrl = _existingRestaurant!.coverImageUrl;
        });
      }
    }
  }

  void _loadDummyData() {
    final dummyRestaurant = DummyDataService.getDummyRestaurant();
    setState(() {
      _nameController.text = dummyRestaurant.name;
      _descriptionController.text = dummyRestaurant.description;
      _addressController.text = dummyRestaurant.address;
      _categoryController.text = dummyRestaurant.category;
      _latitudeController.text = dummyRestaurant.latitude.toString();
      _longitudeController.text = dummyRestaurant.longitude.toString();
      _isOpen = dummyRestaurant.isOpen;
      _logoUrl = dummyRestaurant.logoUrl;
      _coverUrl = dummyRestaurant.coverImageUrl;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Dummy data loaded successfully!')),
    );
  }

  Future<void> _showImageSourceDialog(bool isLogo) async {
    final image = await ImageUploadService.showImageSourceDialog(context);
    if (image != null) {
      setState(() {
        if (isLogo) {
          _logoImage = image;
        } else {
          _coverImage = image;
        }
      });
    }
  }

  Future<void> _saveRestaurant() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final userProfile =
          await ref.read(authRepositoryProvider).getCurrentUserProfile();
      if (userProfile?.role != UserRole.restaurant_owner) {
        throw Exception('Unauthorized');
      }

      String? logoUrl = _logoUrl;
      String? coverUrl = _coverUrl;

      // Upload images if new ones were selected
      if (_logoImage != null) {
        logoUrl = await ImageUploadService.uploadRestaurantLogo(_logoImage!);
      }
      if (_coverImage != null) {
        coverUrl = await ImageUploadService.uploadRestaurantCover(_coverImage!);
      }

      final restaurant = Restaurant(
        id: _existingRestaurant?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        category: _categoryController.text.trim(),
        description: _descriptionController.text.trim(),
        coverImageUrl: coverUrl ?? 'assets/food.jpg',
        rating: _existingRestaurant?.rating ?? 0.0,
        ratingCount: _existingRestaurant?.ratingCount ?? 0,
        isOpen: _isOpen,
        ownerId: userProfile!.id,
        address: _addressController.text.trim(),
        latitude: double.parse(_latitudeController.text),
        longitude: double.parse(_longitudeController.text),
        logoUrl: logoUrl,
      );

      await FirebaseFirestore.instance
          .collection('restaurants')
          .doc(restaurant.id)
          .set(restaurant.toMap());

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Restaurant profile saved successfully!')),
      );

      context.go('/owner/dashboard');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant Profile'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            onPressed: _loadDummyData,
            tooltip: 'Load Dummy Data',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo Upload
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Restaurant Logo',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (_logoImage != null || _logoUrl != null)
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: DecorationImage(
                                  image: _logoImage != null
                                      ? FileImage(_logoImage!)
                                      : NetworkImage(_logoUrl!)
                                          as ImageProvider,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () => _showImageSourceDialog(true),
                                  icon: const Icon(Icons.add_a_photo),
                                  label: const Text('Upload Logo'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        Theme.of(context).colorScheme.primary,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                if (_logoImage != null || _logoUrl != null)
                                  TextButton.icon(
                                    onPressed: () {
                                      setState(() {
                                        _logoImage = null;
                                        _logoUrl = null;
                                      });
                                    },
                                    icon: const Icon(Icons.delete),
                                    label: const Text('Remove'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.red,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Cover Image Upload
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cover Image',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (_coverImage != null || _coverUrl != null)
                            Container(
                              width: 120,
                              height: 80,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: DecorationImage(
                                  image: _coverImage != null
                                      ? FileImage(_coverImage!)
                                      : NetworkImage(_coverUrl!)
                                          as ImageProvider,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () =>
                                      _showImageSourceDialog(false),
                                  icon: const Icon(Icons.add_a_photo),
                                  label: const Text('Upload Cover'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        Theme.of(context).colorScheme.primary,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                if (_coverImage != null || _coverUrl != null)
                                  TextButton.icon(
                                    onPressed: () {
                                      setState(() {
                                        _coverImage = null;
                                        _coverUrl = null;
                                      });
                                    },
                                    icon: const Icon(Icons.delete),
                                    label: const Text('Remove'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.red,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Restaurant Details
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Restaurant Details',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Restaurant Name',
                          prefixIcon: Icon(Icons.restaurant),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter restaurant name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _categoryController.text.isNotEmpty
                            ? _categoryController.text
                            : null,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          prefixIcon: Icon(Icons.category),
                        ),
                        items: _categories.map((category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            _categoryController.text = value;
                          }
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select a category';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          prefixIcon: Icon(Icons.description),
                        ),
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter description';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _addressController,
                        decoration: const InputDecoration(
                          labelText: 'Address',
                          prefixIcon: Icon(Icons.location_on),
                        ),
                        maxLines: 2,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _latitudeController,
                              decoration: const InputDecoration(
                                labelText: 'Latitude',
                                prefixIcon: Icon(Icons.map),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter latitude';
                                }
                                if (double.tryParse(value) == null) {
                                  return 'Please enter valid latitude';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _longitudeController,
                              decoration: const InputDecoration(
                                labelText: 'Longitude',
                                prefixIcon: Icon(Icons.map),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter longitude';
                                }
                                if (double.tryParse(value) == null) {
                                  return 'Please enter valid longitude';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SwitchListTile(
                        title: const Text('Restaurant Open'),
                        subtitle: const Text('Toggle restaurant availability'),
                        value: _isOpen,
                        onChanged: (value) {
                          setState(() => _isOpen = value);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveRestaurant,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Save Restaurant Profile'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
