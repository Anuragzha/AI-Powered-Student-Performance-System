import 'package:flutter/material.dart';

import '../../database/database_helper.dart';

class AdminAnalyticsScreen extends StatefulWidget {
  const AdminAnalyticsScreen({
    super.key,
  });

  @override
  State<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends State<AdminAnalyticsScreen> {
  int totalStudents = 0;

  int totalTeachers = 0;

  int totalPerformance = 0;

  int lowAttendance = 0;

  double avgMarks = 0;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    loadAnalytics();
  }

  Future loadAnalytics() async {
    totalStudents = await DatabaseHelper.instance.getStudentCount();

    totalTeachers = await DatabaseHelper.instance.getTeacherCount();

    totalPerformance = await DatabaseHelper.instance.getPerformanceCount();

    lowAttendance = await DatabaseHelper.instance.getLowAttendanceCount();

    avgMarks = await DatabaseHelper.instance.getAverageMarks();

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        title: const Text(
          'System Analytics',
        ),
        backgroundColor: Colors.black,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  analyticsCard(
                    'Students',
                    totalStudents.toString(),
                    Icons.people,
                  ),
                  analyticsCard(
                    'Teachers',
                    totalTeachers.toString(),
                    Icons.badge,
                  ),
                  analyticsCard(
                    'Records',
                    totalPerformance.toString(),
                    Icons.storage,
                  ),
                  analyticsCard(
                    'Average Marks',
                    avgMarks.toStringAsFixed(1),
                    Icons.analytics,
                  ),
                  analyticsCard(
                    'Low Attendance',
                    lowAttendance.toString(),
                    Icons.warning,
                  ),
                ],
              ),
            ),
    );
  }

  Widget analyticsCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0F172A),
            Color(0xFF1E293B),
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 40,
            color: Colors.cyanAccent,
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
