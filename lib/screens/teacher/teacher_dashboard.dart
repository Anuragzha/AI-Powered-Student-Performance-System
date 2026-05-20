import 'package:flutter/material.dart';

import 'upload_marks_screen.dart';
import 'manage_performance_screen.dart';
import 'attendance_analytics_screen.dart';

import 'weak_students_screen.dart';
import '../chatbot/chat_screen.dart';

class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        title: const Text(
          'Teacher Dashboard',
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF0F172A),
                Color(0xFF1E293B),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.cyanAccent,
        child: const Icon(
          Icons.smart_toy,
          color: Colors.black,
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ChatScreen(),
            ),
          );
        },
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            teacherCard(
              context,
              'Upload Performance',
              Icons.upload_file,
            ),
            const SizedBox(height: 18),
            teacherCard(
              context,
              'Manage Performance',
              Icons.edit_note,
            ),
            const SizedBox(height: 18),
            teacherCard(
              context,
              'Attendance Analytics',
              Icons.analytics,
            ),
            const SizedBox(height: 18),
            teacherCard(
              context,
              'Weak Students',
              Icons.warning_amber,
            ),
          ],
        ),
      ),
    );
  }

  // ====================================================
  // TEACHER CARD
  // ====================================================

  Widget teacherCard(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () {
        // =========================================
        // UPLOAD PERFORMANCE
        // =========================================

        if (title == 'Upload Performance') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const UploadMarksScreen(),
            ),
          );
        }

        // =========================================
        // MANAGE PERFORMANCE
        // =========================================

        else if (title == 'Manage Performance') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ManagePerformanceScreen(),
            ),
          );
        }

        // =========================================
        // ATTENDANCE ANALYTICS
        // =========================================

        else if (title == 'Attendance Analytics') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AttendanceAnalyticsScreen(),
            ),
          );
        }

        // =========================================
        // WEAK STUDENTS
        // =========================================

        else if (title == 'Weak Students') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const WeakStudentsScreen(),
            ),
          );
        }
      },
      child: AnimatedContainer(
        duration: const Duration(
          milliseconds: 300,
        ),
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.05),
              Colors.white.withOpacity(0.02),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: Colors.cyanAccent.withOpacity(0.15),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.cyanAccent.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(
                0,
                8,
              ),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.cyanAccent.withOpacity(0.15),
              ),
              child: Icon(
                icon,
                color: Colors.cyanAccent,
                size: 32,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white54,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
