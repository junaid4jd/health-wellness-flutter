import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health_wellness/models/user_model.dart';
import 'package:health_wellness/core/constants/app_constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user data
  Future<UserModel?> getCurrentUserData() async {
    try {
      final user = currentUser;
      if (user == null) return null;

      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .get();

      if (!doc.exists) {
        print('User document does not exist for uid: ${user.uid}');
        return null;
      }

      return UserModel.fromMap(doc.data()!);
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }

  // Ensure user document exists in Firestore
  Future<void> ensureUserDocumentExists() async {
    try {
      final user = currentUser;
      if (user == null) {
        throw Exception('No user logged in');
      }

      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .get();

      if (!doc.exists) {
        print('Creating user document for uid: ${user.uid}');

        // Create a basic user document with available information
        final userModel = UserModel(
          uid: user.uid,
          email: user.email ?? '',
          name: user.displayName ?? 'User',
          role: 'patient',
          // Default role
          isApproved: true,
          // Auto-approve patients
          settings: UserSettings(),
          createdAt: DateTime.now(),
        );

        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(user.uid)
            .set(userModel.toMap());

        print('User document created successfully');
      } else {
        print('User document already exists');
      }
    } catch (e) {
      print('Error ensuring user document exists: $e');
      throw Exception('Failed to create user document: $e');
    }
  }

  // Sign up with email and password (Patient)
  Future<UserModel?> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String role, // 'patient', 'doctor', 'admin'
    DoctorInfo? doctorInfo, // Required if role is 'doctor'
  }) async {
    try {
      // Create user in Firebase Auth
      final UserCredential userCredential =
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) throw Exception('User creation failed');

      // Update display name
      await user.updateDisplayName(name);

      // Create user document in Firestore
      final userModel = UserModel(
        uid: user.uid,
        email: email,
        name: name,
        role: role,
        settings: UserSettings(),
        doctorInfo: doctorInfo,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .set(userModel.toMap());

      // If doctor, create a pending request for admin approval
      if (role == AppConstants.roleDoctor && doctorInfo != null) {
        await _createDoctorRequest(user.uid, email, name, doctorInfo);
      }

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Sign up failed: $e');
    }
  }

  // Create doctor request for admin approval
  Future<void> _createDoctorRequest(String userId,
      String email,
      String name,
      DoctorInfo doctorInfo,) async {
    final request = DoctorRequest(
      requestId: _firestore
          .collection(AppConstants.doctorRequestsCollection)
          .doc()
          .id,
      userId: userId,
      email: email,
      name: name,
      specialization: doctorInfo.specialization,
      licenseNumber: doctorInfo.licenseNumber,
      clinicName: doctorInfo.clinicName,
      clinicAddress: doctorInfo.clinicAddress,
      phone: doctorInfo.phone,
      requestedAt: DateTime.now(),
    );

    await _firestore
        .collection(AppConstants.doctorRequestsCollection)
        .doc(request.requestId)
        .set(request.toMap());
  }

  // Sign in with email and password
  Future<UserModel?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential userCredential =
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) throw Exception('Sign in failed');

      return await getCurrentUserData();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Sign in failed: $e');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: $e');
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // Update user profile
  Future<void> updateUserProfile({
    String? name,
    int? age,
    String? gender,
    String? bloodGroup,
    List<String>? medicalConditions,
    List<EmergencyContact>? emergencyContacts,
    String? photoUrl,
  }) async {
    try {
      final user = currentUser;
      if (user == null) throw Exception('No user logged in');

      final updateData = <String, dynamic>{};
      if (name != null) updateData['name'] = name;
      if (age != null) updateData['age'] = age;
      if (gender != null) updateData['gender'] = gender;
      if (bloodGroup != null) updateData['bloodGroup'] = bloodGroup;
      if (medicalConditions != null) {
        updateData['medicalConditions'] = medicalConditions;
      }
      if (emergencyContacts != null) {
        updateData['emergencyContacts'] =
            emergencyContacts.map((e) => e.toMap()).toList();
      }
      if (photoUrl != null) updateData['photoUrl'] = photoUrl;
      updateData['updatedAt'] = Timestamp.now();

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .update(updateData);

      if (name != null) {
        await user.updateDisplayName(name);
      }
      if (photoUrl != null) {
        await user.updatePhotoURL(photoUrl);
      }
    } catch (e) {
      throw Exception('Profile update failed: $e');
    }
  }

  // Update user settings
  Future<void> updateUserSettings(UserSettings settings) async {
    try {
      final user = currentUser;
      if (user == null) throw Exception('No user logged in');

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .update({
        'settings': settings.toMap(),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Settings update failed: $e');
    }
  }

  // Delete account
  Future<void> deleteAccount() async {
    try {
      final user = currentUser;
      if (user == null) throw Exception('No user logged in');

      // Delete user document and subcollections
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .delete();

      // Delete user from Firebase Auth
      await user.delete();
    } catch (e) {
      throw Exception('Account deletion failed: $e');
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'operation-not-allowed':
        return 'Operation not allowed.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'Authentication error: ${e.message}';
    }
  }

  // Check if email exists
  Future<bool> checkEmailExists(String email) async {
    try {
      final methods = await _auth.fetchSignInMethodsForEmail(email);
      return methods.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Re-authenticate user (for sensitive operations)
  Future<void> reauthenticate(String password) async {
    try {
      final user = currentUser;
      if (user == null || user.email == null) {
        throw Exception('No user logged in');
      }

      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);
    } catch (e) {
      throw Exception('Re-authentication failed: $e');
    }
  }

  // Update password
  Future<void> updatePassword(String newPassword) async {
    try {
      final user = currentUser;
      if (user == null) throw Exception('No user logged in');

      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }
}
