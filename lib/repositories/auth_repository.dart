import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:food_panda/model/core_models.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserProfile?> getCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return UserProfile.fromMap(doc.data()!);
      }
    } catch (e) {
      print('Error getting user profile: $e');
    }
    return null;
  }

  Future<String?> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    UserRole role = UserRole.customer,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Build user data map
      final userData = {
        'id': credential.user!.uid,
        'name': name,
        'phone': phone,
        'email': email,
        'role': role.toString(),
        'approved': role == UserRole.customer ||
            role == UserRole.rider ||
            role == UserRole.admin,
        if (additionalData != null) ...additionalData,
      };

      // Save to Firestore
      await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .set(userData);

      return null; // ✅ Success
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'An unexpected error occurred';
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null; // ✅ Success
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'An unexpected error occurred';
    }
  }

  Future<String?> adminLogin({
    required String email,
    required String password,
  }) async {
    try {
      // First, authenticate with Firebase
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Check if user is admin in Firestore
      final user = _auth.currentUser;
      if (user == null) return 'Authentication failed';

      final adminDoc = await _firestore
          .collection('admins')
          .doc(user.uid)
          .get();

      if (!adminDoc.exists) {
        // User is not admin, sign them out immediately
        await _auth.signOut();
        return 'You are not authorized as Admin';
      }

      return null; // ✅ Success
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'An unexpected error occurred';
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<String?> updateProfile({
    required String name,
    required String phone,
    String? address,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return 'No user logged in';

      await _firestore.collection('users').doc(user.uid).update({
        'name': name,
        'phone': phone,
        if (address != null) 'address': address,
      });

      return null; // ✅ Success
    } catch (e) {
      return 'Failed to update profile';
    }
  }
}
