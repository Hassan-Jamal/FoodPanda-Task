import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:food_panda/model/core_models.dart';
import 'package:food_panda/services/location_service.dart';

class CustomerProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _imagePicker = ImagePicker();
  final LocationService _locationService = LocationService();

  // Get current customer profile
  Future<CustomerProfile?> getCurrentCustomerProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return CustomerProfile.fromMap(doc.data()!);
      }
    } catch (e) {
      print('Error getting customer profile: $e');
    }
    return null;
  }

  // Update customer profile
  Future<String?> updateCustomerProfile({
    required String name,
    required String phone,
    String? address,
    String? deliveryAddress,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return 'No user logged in';

      await _firestore.collection('users').doc(user.uid).update({
        'name': name,
        'phone': phone,
        if (address != null) 'address': address,
        if (deliveryAddress != null) 'deliveryAddress': deliveryAddress,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return null; // Success
    } catch (e) {
      return 'Failed to update profile: $e';
    }
  }

  // Upload profile picture
  Future<String?> uploadProfilePicture(File imageFile) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final ref = _storage
          .ref()
          .child('profile_pictures')
          .child('${user.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg');

      final uploadTask = await ref.putFile(imageFile);
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      // Update user profile with new photo URL
      await _firestore.collection('users').doc(user.uid).update({
        'photoUrl': downloadUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return downloadUrl;
    } catch (e) {
      print('Error uploading profile picture: $e');
      return null;
    }
  }

  // Pick image from gallery or camera
  Future<File?> pickImage({bool fromCamera = false}) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
    } catch (e) {
      print('Error picking image: $e');
    }
    return null;
  }

  // Add restaurant to favorites
  Future<String?> addToFavorites(String restaurantId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return 'No user logged in';

      await _firestore.collection('users').doc(user.uid).update({
        'favoriteRestaurants': FieldValue.arrayUnion([restaurantId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return null; // Success
    } catch (e) {
      return 'Failed to add to favorites: $e';
    }
  }

  // Remove restaurant from favorites
  Future<String?> removeFromFavorites(String restaurantId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return 'No user logged in';

      await _firestore.collection('users').doc(user.uid).update({
        'favoriteRestaurants': FieldValue.arrayRemove([restaurantId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return null; // Success
    } catch (e) {
      return 'Failed to remove from favorites: $e';
    }
  }

  // Check if restaurant is in favorites
  Future<bool> isFavorite(String restaurantId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        final favorites = List<String>.from(data['favoriteRestaurants'] ?? []);
        return favorites.contains(restaurantId);
      }
    } catch (e) {
      print('Error checking favorites: $e');
    }
    return false;
  }

  // Get current location and address
  Future<Map<String, dynamic>?> getCurrentLocation() async {
    try {
      final position = await _locationService.getCurrentPosition();
      if (position != null) {
        final address = await _locationService.getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );
        
        return {
          'latitude': position.latitude,
          'longitude': position.longitude,
          'address': address,
        };
      }
    } catch (e) {
      print('Error getting current location: $e');
    }
    return null;
  }

  // Update user location
  Future<String?> updateUserLocation({
    required double latitude,
    required double longitude,
    String? address,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return 'No user logged in';

      await _firestore.collection('users').doc(user.uid).update({
        'latitude': latitude,
        'longitude': longitude,
        if (address != null) 'currentAddress': address,
        'locationUpdatedAt': FieldValue.serverTimestamp(),
      });

      return null; // Success
    } catch (e) {
      return 'Failed to update location: $e';
    }
  }

  // Check location permission
  Future<bool> hasLocationPermission() async {
    return await _locationService.hasLocationPermission();
  }

  // Request location permission
  Future<bool> requestLocationPermission() async {
    try {
      final permission = await _locationService.requestLocationPermission();
      return permission == LocationPermission.whileInUse || 
             permission == LocationPermission.always;
    } catch (e) {
      print('Error requesting location permission: $e');
      return false;
    }
  }

  // Open location settings
  Future<void> openLocationSettings() async {
    await _locationService.openLocationSettings();
  }
}
