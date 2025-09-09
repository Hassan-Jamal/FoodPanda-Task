import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:food_panda/model/core_models.dart';

class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Add review for restaurant
  Future<String?> addRestaurantReview({
    required String restaurantId,
    required int rating,
    required String text,
    required Review review,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return 'No user logged in';

      final reviewId = _firestore.collection('reviews').doc().id;

      final newReview = Review(
        id: reviewId,
        userId: user.uid,
        restaurantId: restaurantId,
        rating: rating,
        text: text,
        createdAt: DateTime.now(),
        userName: review.userName,
      );

      // Add to restaurant reviews
      await _firestore
          .collection('restaurants')
          .doc(restaurantId)
          .collection('reviews')
          .doc(reviewId)
          .set(newReview.toMap());

      // Update restaurant rating
      await _updateRestaurantRating(restaurantId);

      return null; // Success
    } catch (e) {
      return 'Failed to add review: $e';
    }
  }

  // Add review for dish
  Future<String?> addDishReview({
    required String restaurantId,
    required String dishId,
    required int rating,
    required String text,
    required Review review,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return 'No user logged in';

      final reviewId = _firestore.collection('reviews').doc().id;

      final newReview = Review(
        id: reviewId,
        userId: user.uid,
        restaurantId: restaurantId,
        menuItemId: dishId,
        rating: rating,
        text: text,
        createdAt: DateTime.now(),
        userName: review.userName,
      );

      // Add to dish reviews
      await _firestore
          .collection('restaurants')
          .doc(restaurantId)
          .collection('menu')
          .doc(dishId)
          .collection('reviews')
          .doc(reviewId)
          .set(newReview.toMap());

      return null; // Success
    } catch (e) {
      return 'Failed to add review: $e';
    }
  }

  // Get restaurant reviews
  Stream<List<Review>> getRestaurantReviews(String restaurantId) {
    return _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Review.fromMap(doc.data())).toList());
  }

  // Get dish reviews
  Stream<List<Review>> getDishReviews(String restaurantId, String dishId) {
    return _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('menu')
        .doc(dishId)
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Review.fromMap(doc.data())).toList());
  }

  // Get user's reviews
  Stream<List<Review>> getUserReviews() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collectionGroup('reviews')
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Review.fromMap(doc.data())).toList());
  }

  // Check if user has reviewed restaurant
  Future<bool> hasUserReviewedRestaurant(String restaurantId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final query = await _firestore
          .collection('restaurants')
          .doc(restaurantId)
          .collection('reviews')
          .where('userId', isEqualTo: user.uid)
          .limit(1)
          .get();

      return query.docs.isNotEmpty;
    } catch (e) {
      print('Error checking review: $e');
      return false;
    }
  }

  // Check if user has reviewed dish
  Future<bool> hasUserReviewedDish(String restaurantId, String dishId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final query = await _firestore
          .collection('restaurants')
          .doc(restaurantId)
          .collection('menu')
          .doc(dishId)
          .collection('reviews')
          .where('userId', isEqualTo: user.uid)
          .limit(1)
          .get();

      return query.docs.isNotEmpty;
    } catch (e) {
      print('Error checking review: $e');
      return false;
    }
  }

  // Update restaurant rating based on reviews
  Future<void> _updateRestaurantRating(String restaurantId) async {
    try {
      final reviewsSnapshot = await _firestore
          .collection('restaurants')
          .doc(restaurantId)
          .collection('reviews')
          .get();

      if (reviewsSnapshot.docs.isEmpty) return;

      double totalRating = 0;
      int reviewCount = 0;

      for (final doc in reviewsSnapshot.docs) {
        final review = Review.fromMap(doc.data());
        totalRating += review.rating;
        reviewCount++;
      }

      final averageRating = totalRating / reviewCount;

      await _firestore.collection('restaurants').doc(restaurantId).update({
        'rating': averageRating,
        'ratingCount': reviewCount,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating restaurant rating: $e');
    }
  }

  // Get average rating for restaurant
  Future<double> getRestaurantAverageRating(String restaurantId) async {
    try {
      final reviewsSnapshot = await _firestore
          .collection('restaurants')
          .doc(restaurantId)
          .collection('reviews')
          .get();

      if (reviewsSnapshot.docs.isEmpty) return 0.0;

      double totalRating = 0;
      for (final doc in reviewsSnapshot.docs) {
        final review = Review.fromMap(doc.data());
        totalRating += review.rating;
      }

      return totalRating / reviewsSnapshot.docs.length;
    } catch (e) {
      print('Error getting average rating: $e');
      return 0.0;
    }
  }

  // Get average rating for dish
  Future<double> getDishAverageRating(
      String restaurantId, String dishId) async {
    try {
      final reviewsSnapshot = await _firestore
          .collection('restaurants')
          .doc(restaurantId)
          .collection('menu')
          .doc(dishId)
          .collection('reviews')
          .get();

      if (reviewsSnapshot.docs.isEmpty) return 0.0;

      double totalRating = 0;
      for (final doc in reviewsSnapshot.docs) {
        final review = Review.fromMap(doc.data());
        totalRating += review.rating;
      }

      return totalRating / reviewsSnapshot.docs.length;
    } catch (e) {
      print('Error getting average rating: $e');
      return 0.0;
    }
  }

  // Delete review
  Future<String?> deleteReview(String reviewId, String restaurantId,
      {String? dishId}) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return 'No user logged in';

      if (dishId != null) {
        // Delete dish review
        await _firestore
            .collection('restaurants')
            .doc(restaurantId)
            .collection('menu')
            .doc(dishId)
            .collection('reviews')
            .doc(reviewId)
            .delete();
      } else {
        // Delete restaurant review
        await _firestore
            .collection('restaurants')
            .doc(restaurantId)
            .collection('reviews')
            .doc(reviewId)
            .delete();

        // Update restaurant rating
        await _updateRestaurantRating(restaurantId);
      }

      return null; // Success
    } catch (e) {
      return 'Failed to delete review: $e';
    }
  }
}
