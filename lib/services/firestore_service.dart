import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    return user.uid;
  }

  // USER PROFILE REFERENCE
  DocumentReference<Map<String, dynamic>> get _userDocument =>
      _firestore.collection('users').doc(_userId);

  // 1. CREATE USER PROFILE
  Future<void> createUserProfile(User user) async {
    await _userDocument.set({
      'uid': user.uid,
      'name': user.displayName ?? '',
      'email': user.email ?? '',
      'photoUrl': user.photoURL ?? '',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // 2. GET USER PROFILE
  Stream<Map<String, dynamic>?> getUserProfile() {
    return _userDocument.snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return null;
      }

      return snapshot.data();
    });
  }

  // 3. UPDATE USER NAME
  Future<void> updateUserName(String name) async {
    if (name.trim().isEmpty) {
      throw ArgumentError('Name cannot be empty');
    }

    await _userDocument.set({
      'name': name.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // 4. UPDATE PROFILE PHOTO
  Future<void> updateProfilePhoto(String photoUrl) async {
    await _userDocument.set({
      'photoUrl': photoUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // 5. SAVE DAILY WATER INTAKE
  Future<void> updateWaterIntake(int glasses) async {
    if (glasses < 0) {
      throw ArgumentError('Water intake cannot be negative');
    }

    final today = _getTodayDate();

    await _userDocument
        .collection('daily_stats')
        .doc(today)
        .set({
      'waterIntake': glasses,
      'date': today,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // 6. GET TODAY'S WATER INTAKE
  Stream<int> getTodayWaterIntake() {
    final today = _getTodayDate();

    return _userDocument
        .collection('daily_stats')
        .doc(today)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) {
        return 0;
      }

      return snapshot.data()?['waterIntake'] as int? ?? 0;
    });
  }

  // 7. SAVE FITNESS GOAL
  Future<void> updateFitnessGoal(String goal) async {
    await _userDocument.set({
      'fitnessGoal': goal,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // 8. GET FITNESS GOAL
  Future<String> getFitnessGoal() async {
    final snapshot = await _userDocument.get();

    return snapshot.data()?['fitnessGoal'] as String? ??
        'Build consistency';
  }

  // 9. DATE FORMAT
  String _getTodayDate() {
    final now = DateTime.now();

    return '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }
}