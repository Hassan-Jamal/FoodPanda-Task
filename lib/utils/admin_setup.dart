import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminSetup {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Add an admin user to the admins collection
  /// This should be called after creating a user account
  static Future<void> addAdminUser(String email) async {
    try {
      // First, create the user account
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: 'admin123456', // Default password for admin
      );

      if (credential.user != null) {
        // Add user to users collection
        await _firestore.collection('users').doc(credential.user!.uid).set({
          'id': credential.user!.uid,
          'name': 'Admin User',
          'email': email,
          'phone': '+1234567890',
          'role': 'admin',
          'approved': true,
          'adminLevel': 'super_admin',
          'permissions': ['all'],
        });

        // Add user to admins collection
        await _firestore.collection('admins').doc(credential.user!.uid).set({
          'email': email,
          'adminLevel': 'super_admin',
          'permissions': ['all'],
          'createdAt': FieldValue.serverTimestamp(),
        });

        print('Admin user created successfully: $email');
        print('Password: admin123456');
      }
    } catch (e) {
      print('Error creating admin user: $e');
    }
  }

  /// Check if a user is admin
  static Future<bool> isAdmin(String uid) async {
    try {
      final doc = await _firestore.collection('admins').doc(uid).get();
      return doc.exists;
    } catch (e) {
      print('Error checking admin status: $e');
      return false;
    }
  }
}
