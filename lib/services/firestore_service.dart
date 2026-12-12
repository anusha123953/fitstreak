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

  // DAILY STATS REFERENCE
  DocumentReference<Map<String, dynamic>> get _todayStats =>
      _userDocument
          .collection('daily_stats')
          .doc(_getTodayDate());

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
      if (!snapshot.exists) return null;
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

  // 5. UPDATE WATER INTAKE
  Future<void> updateWaterIntake(int glasses) async {
    if (glasses < 0) {
      throw ArgumentError('Water intake cannot be negative');
    }

    await _todayStats.set({
      'waterIntake': glasses,
      'date': _getTodayDate(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // 6. GET TODAY'S WATER INTAKE
  Stream<int> getTodayWaterIntake() {
    return _todayStats.snapshots().map((snapshot) {
      return snapshot.data()?['waterIntake'] as int? ?? 0;
    });
  }

  // 7. UPDATE DAILY STEPS
  Future<void> updateDailySteps(int steps) async {
    if (steps < 0) {
      throw ArgumentError('Steps cannot be negative');
    }

    await _todayStats.set({
      'steps': steps,
      'date': _getTodayDate(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // 8. GET TODAY'S STEPS
  Stream<int> getTodaySteps() {
    return _todayStats.snapshots().map((snapshot) {
      return snapshot.data()?['steps'] as int? ?? 0;
    });
  }

  // 9. UPDATE DAILY CALORIES
  Future<void> updateCaloriesBurned(int calories) async {
    if (calories < 0) {
      throw ArgumentError('Calories cannot be negative');
    }

    await _todayStats.set({
      'caloriesBurned': calories,
      'date': _getTodayDate(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // 10. GET TODAY'S CALORIES
  Stream<int> getTodayCaloriesBurned() {
    return _todayStats.snapshots().map((snapshot) {
      return snapshot.data()?['caloriesBurned'] as int? ?? 0;
    });
  }

  // 11. SAVE FITNESS GOAL
  Future<void> updateFitnessGoal(String goal) async {
    if (goal.trim().isEmpty) {
      throw ArgumentError('Fitness goal cannot be empty');
    }

    await _userDocument.set({
      'fitnessGoal': goal.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // 12. GET FITNESS GOAL
  Future<String> getFitnessGoal() async {
    final snapshot = await _userDocument.get();

    return snapshot.data()?['fitnessGoal'] as String? ??
        'Build consistency';
  }

  // 13. DATE FORMAT
  String _getTodayDate() {
    final now = DateTime.now();

    return '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }
}