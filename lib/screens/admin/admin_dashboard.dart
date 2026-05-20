import 'package:flutter/material.dart';
import 'register_student_screen.dart';
import 'register_teacher_screen.dart';
import 'manage_students_screen.dart';
import 'manage_teachers_screen.dart';
import 'admin_analytics_screen.dart';
import '../chatbot/chat_screen.dart';

import 'ai_reports_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.black,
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
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          children: [
            dashboardCard(
              context,
              'Register Student',
              Icons.person_add,
            ),
            dashboardCard(
              context,
              'Register Teacher',
              Icons.badge,
            ),
            dashboardCard(
              context,
              'Reset Students',
              Icons.refresh,
            ),
            dashboardCard(
              context,
              'Reset Teachers',
              Icons.restart_alt,
            ),
            dashboardCard(
              context,
              'Analytics',
              Icons.analytics,
            ),
            dashboardCard(
              context,
              'AI Reports',
              Icons.report_sharp,
            ),
          ],
        ),
      ),
    );
  }

  Widget dashboardCard(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return InkWell(
      onTap: () {
        // REGISTER STUDENT
        if (title == 'Register Student') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const RegisterStudentScreen(),
            ),
          );
        }

        // REGISTER TEACHER
        else if (title == 'Register Teacher') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const RegisterTeacherScreen(),
            ),
          );
        }

        // MANAGE STUDENTS
        else if (title == 'Reset Students') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ManageStudentsScreen(),
            ),
          );
        }

        // MANAGE TEACHERS
        else if (title == 'Reset Teachers') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ManageTeachersScreen(),
            ),
          );
        }

        // ANALYTICS
        else if (title == 'Analytics') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AdminAnalyticsScreen(),
            ),
          );
        }

        // AI REPORTS
        else if (title == 'AI Reports') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AIReportsScreen(),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [
              Color(0xFF1E293B),
              Color(0xFF0F172A),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 50,
              color: Colors.cyanAccent,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
