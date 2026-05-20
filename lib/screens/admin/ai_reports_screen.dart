import 'package:flutter/material.dart';

import '../../database/database_helper.dart';

class AIReportsScreen extends StatefulWidget {
  const AIReportsScreen({
    super.key,
  });

  @override
  State<AIReportsScreen> createState() => _AIReportsScreenState();
}

class _AIReportsScreenState extends State<AIReportsScreen> {
  int weakStudents = 0;

  int lowAttendance = 0;

  double avgMarks = 0;

  double topMarks = 0;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    loadAIData();
  }

  Future loadAIData() async {
    weakStudents = await DatabaseHelper.instance.getWeakStudentCount();

    lowAttendance = await DatabaseHelper.instance.getLowAttendanceCount();

    avgMarks = await DatabaseHelper.instance.getAverageMarks();

    topMarks = await DatabaseHelper.instance.getTopMarks();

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
          'AI Reports',
        ),
        backgroundColor: Colors.black,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                aiCard(
                  'AI Insight',
                  avgMarks >= 70
                      ? 'Overall student performance is stable and improving.'
                      : 'Average academic performance requires improvement.',
                  Icons.psychology,
                ),
                aiCard(
                  'Weak Students',
                  '$weakStudents students require academic attention due to low marks.',
                  Icons.warning,
                ),
                aiCard(
                  'Attendance Alert',
                  '$lowAttendance students have attendance below 75%.',
                  Icons.bar_chart,
                ),
                aiCard(
                  'Top Performance',
                  'Highest detected marks: ${topMarks.toStringAsFixed(0)}',
                  Icons.auto_graph,
                ),
                aiCard(
                  'Prediction',
                  avgMarks >= 75
                      ? 'AI predicts semester improvement trend.'
                      : 'AI predicts moderate academic risk for upcoming semester.',
                  Icons.trending_up,
                ),
              ],
            ),
    );
  }

  // ====================================================
  // AI CARD
  // ====================================================

  Widget aiCard(
    String title,
    String message,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.cyanAccent,
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
