import 'package:flutter/material.dart';
import '../../services/workout_service.dart';

class WorkoutHistoryScreen extends StatelessWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final workoutService = WorkoutService();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Workout History',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF16A36A),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: workoutService.getWorkoutHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final workouts = snapshot.data ?? [];

          if (workouts.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.fitness_center,
                    size: 65,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'No workouts yet!',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Complete your first workout to see it here.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: workouts.length,
            itemBuilder: (context, index) {
              final workout = workouts[index];

              final name =
                  workout['workoutName'] as String? ?? 'Workout';

              final date =
                  workout['date'] as String? ?? 'Unknown date';

              final duration =
                  workout['durationMinutes'] as int? ?? 0;

              final notes =
                  workout['notes'] as String? ?? '';

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                elevation: 2,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFD5EEE2),
                    child: Icon(
                      Icons.check_circle,
                      color: Color(0xFF16A36A),
                    ),
                  ),
                  title: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('📅 $date'),
                        Text('⏱ $duration minutes'),
                        if (notes.isNotEmpty)
                          Text('Notes: $notes'),
                      ],
                    ),
                  ),
                  trailing: const Icon(
                    Icons.fitness_center,
                    color: Color(0xFF16A36A),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}