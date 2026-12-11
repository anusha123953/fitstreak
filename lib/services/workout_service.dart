import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WorkoutService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get currently logged-in user's ID
  String get _userId {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    return user.uid;
  }

  // Get user's workout collection
  CollectionReference<Map<String, dynamic>> get _workouts {
    return _firestore
        .collection('users')
        .doc(_userId)
        .collection('workout_records');
  }

  // Format date as yyyy-MM-dd
  String _formatDate(DateTime date) {
    final year = date.year;
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // Complete and save a workout
  Future<void> completeWorkout(
    String workoutName, {
    int durationMinutes = 0,
    String notes = '',
  }) async {
    if (workoutName.trim().isEmpty) {
      throw Exception('Workout name cannot be empty');
    }

    if (durationMinutes < 0) {
      throw Exception('Duration cannot be negative');
    }

    final now = DateTime.now();
    final date = _formatDate(now);

    // Generate a unique ID so repeated workouts are not overwritten
    final workoutId = _workouts.doc().id;

    await _workouts.doc(workoutId).set({
      'workoutName': workoutName.trim(),
      'completed': true,
      'date': date,
      'durationMinutes': durationMinutes,
      'notes': notes.trim(),
      'completedAt': FieldValue.serverTimestamp(),
    });
  }

  // Delete a workout
  Future<void> deleteWorkout(String workoutId) async {
    await _workouts.doc(workoutId).delete();
  }

  // Get today's completed workouts
  Stream<List<String>> getTodayCompletedWorkouts() {
    final today = _formatDate(DateTime.now());

    return _workouts
        .where('date', isEqualTo: today)
        .where('completed', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return doc.data()['workoutName'] as String? ?? 'Workout';
      }).toList();
    });
  }

  // Get complete workout history
  Stream<List<Map<String, dynamic>>> getWorkoutHistory() {
    return _workouts
        .where('completed', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final workouts = snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          ...doc.data(),
        };
      }).toList();

      workouts.sort((a, b) {
        final dateA = a['date'] as String? ?? '';
        final dateB = b['date'] as String? ?? '';

        return dateB.compareTo(dateA);
      });

      return workouts;
    });
  }

  // Get today's workout count
  Stream<int> getTodayWorkoutCount() {
    return getTodayCompletedWorkouts().map(
      (workouts) => workouts.length,
    );
  }

  // Calculate current workout streak
  Stream<int> getCurrentStreak() {
    return _workouts
        .where('completed', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final completedDates = snapshot.docs
          .map((doc) => doc.data()['date'] as String?)
          .whereType<String>()
          .toSet();

      if (completedDates.isEmpty) {
        return 0;
      }

      final today = DateTime.now();
      final todayString = _formatDate(today);
      final yesterdayString = _formatDate(
        today.subtract(const Duration(days: 1)),
      );

      DateTime currentDate;

      if (completedDates.contains(todayString)) {
        currentDate = DateTime(today.year, today.month, today.day);
      } else if (completedDates.contains(yesterdayString)) {
        currentDate = DateTime(
          today.year,
          today.month,
          today.day,
        ).subtract(const Duration(days: 1));
      } else {
        return 0;
      }

      int streak = 0;

      while (completedDates.contains(_formatDate(currentDate))) {
        streak++;

        currentDate = currentDate.subtract(
          const Duration(days: 1),
        );
      }

      return streak;
    });
  }

  // Get total workouts completed in the last 7 days
  Stream<int> getWeeklyWorkoutCount() {
    final today = DateTime.now();

    final startDate = _formatDate(
      DateTime(today.year, today.month, today.day)
          .subtract(const Duration(days: 6)),
    );

    final endDate = _formatDate(today);

    return _workouts
        .where('completed', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.where((doc) {
        final date = doc.data()['date'] as String? ?? '';

        return date.compareTo(startDate) >= 0 &&
            date.compareTo(endDate) <= 0;
      }).length;
    });
  }

  // Calculate weekly consistency percentage
  Stream<double> getWeeklyConsistency() {
    final today = DateTime.now();

    final startDate = _formatDate(
      DateTime(today.year, today.month, today.day)
          .subtract(const Duration(days: 6)),
    );

    final endDate = _formatDate(today);

    return _workouts
        .where('completed', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final activeDays = snapshot.docs
          .map((doc) => doc.data()['date'] as String?)
          .whereType<String>()
          .where((date) =>
              date.compareTo(startDate) >= 0 &&
              date.compareTo(endDate) <= 0)
          .toSet();

      return (activeDays.length / 7) * 100;
    });
  }
}