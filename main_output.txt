import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'screens/auth_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const FitStreakApp());
}

class FitStreakApp extends StatelessWidget {
  const FitStreakApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FitStreak',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7F4),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF16A36A)),
        fontFamily: 'Roboto',
      ),
      home: StreamBuilder<User?>(
        stream: AuthService().authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData && snapshot.data != null) {
            return const FitStreakHome();
          }

          return const AuthScreen();
        },
      ),
    );
  }
}

class FitStreakHome extends StatefulWidget {
  const FitStreakHome({super.key});

  @override
  State<FitStreakHome> createState() => _FitStreakHomeState();
}

class _FitStreakHomeState extends State<FitStreakHome> {
  int streak = 7;
  int water = 3;
  bool workoutCompleted = false;

  final int waterGoal = 8;

  final List<int> weeklyActivity = [2, 4, 3, 5, 2, 6, 3];

  void addWater() {
    setState(() {
      if (water < waterGoal) {
        water++;
      }
    });
  }

  void startWorkout() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.fitness_center,
                size: 50,
                color: Color(0xFF16A36A),
              ),
              const SizedBox(height: 15),
              const Text(
                'Ready to get stronger?',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Complete today\'s workout and keep your streak alive!',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);

                    setState(() {
                      if (!workoutCompleted) {
                        workoutCompleted = true;
                        streak++;
                      }
                    });

                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Workout completed! Keep the streak alive!',
                        ),
                      ),
                    );
                  },
                  child: const Text('Complete Workout'),
                ),
              ),
              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }

  Widget sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: Colors.grey, fontSize: 13),
        ),
      ],
    );
  }

  Widget buildStreakCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF087F50), Color(0xFF20B879)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'YOUR CURRENT STREAK',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  letterSpacing: 1.3,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Icon(
                Icons.local_fire_department,
                color: Colors.orangeAccent,
                size: 35,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$streak',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 55,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 12, left: 8),
                child: Text(
                  'DAYS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            workoutCompleted
                ? 'Amazing! You completed today\'s workout.'
                : 'Keep showing up. Every day counts!',
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: 0.7,
              minHeight: 8,
              backgroundColor: Colors.white30,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your next milestone: 10 days',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget buildStatCard(
    IconData icon,
    String title,
    String value,
    String subtitle,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 27),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildWeeklyChart() {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Weekly Activity',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                '${weeklyActivity.reduce((a, b) => a + b)} sessions',
                style: const TextStyle(
                  color: Color(0xFF16A36A),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(7, (index) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 23,
                      height: weeklyActivity[index] * 15.0,
                      decoration: BoxDecoration(
                        color: index == 5
                            ? const Color(0xFF16A36A)
                            : const Color(0xFFD5EEE2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      days[index],
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildWaterCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFE2F3FF),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.water_drop, color: Colors.blue, size: 32),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Water Intake',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 5),
                Text(
                  '$water / $waterGoal glasses',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: water / waterGoal,
                  backgroundColor: Colors.blue.shade50,
                  color: Colors.blue,
                  minHeight: 7,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconButton.filled(
            onPressed: addWater,
            icon: const Icon(Icons.add),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF16A36A),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildWorkoutCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Today\'s Workout',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              Icon(Icons.fitness_center, color: Colors.green.shade600),
            ],
          ),
          const SizedBox(height: 15),
          const Text(
            'Full Body Strength',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Icon(Icons.timer_outlined, size: 17, color: Colors.grey),
              SizedBox(width: 5),
              Text('45 minutes', style: TextStyle(color: Colors.grey)),
              SizedBox(width: 20),
              Icon(Icons.local_fire_department, size: 17, color: Colors.orange),
              SizedBox(width: 5),
              Text('Intermediate', style: TextStyle(color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: workoutCompleted ? null : startWorkout,
              icon: Icon(
                workoutCompleted ? Icons.check_circle : Icons.play_arrow,
              ),
              label: Text(
                workoutCompleted ? 'Workout Completed' : 'Start Workout',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A36A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FITSTREAK',
                        style: TextStyle(
                          color: Color(0xFF16A36A),
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Hello, Anusha! 👋',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const Text(
                        'Ready to crush your goals today?',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Logout',
                        onPressed: () async {
                          try {
                            await AuthService().signOut();
                          } catch (error) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Logout failed: $error')),
                            );
                          }
                        },
                        icon: const Icon(Icons.logout, color: Colors.redAccent),
                      ),
                      CircleAvatar(
                        radius: 25,
                        backgroundColor: const Color(0xFFD5EEE2),
                        child: Icon(
                          Icons.person,
                          color: Colors.green.shade800,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 25),
              buildStreakCard(),
              const SizedBox(height: 25),
              sectionTitle('Your Overview', 'A little progress every day.'),
              const SizedBox(height: 15),
              Row(
                children: [
                  buildStatCard(
                    Icons.local_fire_department,
                    'Calories',
                    '320',
                    'kcal burned',
                    Colors.orange,
                  ),
                  const SizedBox(width: 12),
                  buildStatCard(
                    Icons.timer,
                    'Workout',
                    '45',
                    'minutes today',
                    Colors.blue,
                  ),
                ],
              ),
              const SizedBox(height: 25),
              sectionTitle(
                'Your Progress',
                'Stay consistent throughout the week.',
              ),
              const SizedBox(height: 15),
              buildWeeklyChart(),
              const SizedBox(height: 25),
              sectionTitle('Today\'s Plan', 'Make today count!'),
              const SizedBox(height: 15),
              buildWorkoutCard(),
              const SizedBox(height: 25),
              sectionTitle(
                'Daily Wellness',
                'Small habits create big results.',
              ),
              const SizedBox(height: 15),
              buildWaterCard(),
              const SizedBox(height: 30),
              const Center(
                child: Text(
                  'CONSISTENCY OVER PERFECTION 💚',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}
