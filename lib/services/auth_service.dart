import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// Sign in with email and password
  Future<UserCredential> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Register a new user (Job Seeker or Employee/Employer) and create their Firestore user profile document
  Future<UserCredential> registerWithEmailPassword({
    required String email,
    required String password,
    required String fullName,
    required String role, // 'user', 'employee', or 'employer'
    Map<String, dynamic>? additionalData,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user != null) {
      final now = FieldValue.serverTimestamp();
      final r = role.toLowerCase().trim();
      final isEmp = r == 'employee' || r == 'employer';
      final canonicalRole = isEmp ? 'employer' : (r == 'admin' ? 'admin' : 'user');

      final userDoc = <String, dynamic>{
        'uid': user.uid,
        'email': email.trim(),
        'fullName': fullName.trim(),
        'role': canonicalRole,
        'status': 'Active',
        'createdAt': now,
        'updatedAt': now,
      };

      if (additionalData != null) {
        additionalData.forEach((key, value) {
          if (value != null) {
            if (value is List) {
              if (value.isNotEmpty) userDoc[key] = value;
            } else if (value.toString().trim().isNotEmpty) {
              userDoc[key] = value;
            }
          }
        });
      }

      // Update Firebase Auth displayName
      try {
        await user.updateDisplayName(fullName.trim());
      } catch (_) {}

      // Save to 'users' collection
      await _firestore.collection('users').doc(user.uid).set(userDoc);

      // Also mirror employee details to 'employees' collection for convenient querying
      if (isEmp) {
        try {
          final employeeDoc = Map<String, dynamic>.from(userDoc);
          employeeDoc['role'] = 'employee';
          await _firestore.collection('employees').doc(user.uid).set(employeeDoc, SetOptions(merge: true));
        } catch (e) {
          // If employees collection has rules pending or fails, users collection is already set
          // ignore: avoid_print
          print('Optional employees collection mirror note: $e');
        }
      }
    }

    return credential;
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Fetch user profile data from Firestore
  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return doc.data();
    }
    try {
      final empDoc = await _firestore.collection('employees').doc(uid).get();
      if (empDoc.exists && empDoc.data() != null) {
        return empDoc.data();
      }
    } catch (_) {}
    return null;
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
