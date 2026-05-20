import 'package:flutter/material.dart';

import '../../database/database_helper.dart';

import '../admin/admin_dashboard.dart';
import '../student/student_dashboard.dart';
import '../teacher/teacher_dashboard.dart';

class LoginScreen extends StatefulWidget {
  final String role;

  const LoginScreen({
    super.key,
    required this.role,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernameController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF020617),
              Color(0xFF111827),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Text(
                  widget.role,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: usernameController,
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                  decoration: inputDecoration(
                    'Username / Roll Number',
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                  decoration: inputDecoration(
                    'Password',
                  ),
                ),
                const SizedBox(height: 15),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text(
                            'Forgot Password',
                          ),
                          content: const Text(
                            'Please contact admin department.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text(
                                'OK',
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text(
                      'Forgot Password?',
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyanAccent,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(
                      double.infinity,
                      55,
                    ),
                  ),
                  onPressed: () {
                    navigateDashboard();
                  },
                  child: const Text(
                    'LOGIN',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ====================================================
  // INPUT DECORATION
  // ====================================================

  InputDecoration inputDecoration(
    String hint,
  ) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Colors.grey,
      ),
      filled: true,
      fillColor: const Color.fromRGBO(255, 255, 255, 0.08),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }

  // ====================================================
  // LOGIN AUTHENTICATION
  // ====================================================

  void navigateDashboard() async {
    final String username = usernameController.text.trim();

    final String password = passwordController.text.trim();

    // =========================
    // EMPTY VALIDATION
    // =========================

    if (username.isEmpty || password.isEmpty) {
      showError(
        'Please fill all fields',
      );

      return;
    }

    // =========================
    // ADMIN LOGIN
    // =========================

    if (widget.role == 'Admin Login') {
      if (username == 'yakmind' && password == 'Squad@1234') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const AdminDashboard(),
          ),
        );
      } else {
        showError(
          'Invalid Admin Credentials',
        );
      }
    }

    // =========================
    // TEACHER LOGIN
    // =========================

    else if (widget.role == 'Teacher Login') {
      bool isValid = await DatabaseHelper.instance.loginTeacher(
        username,
        password,
      );

      if (!mounted) return;

      if (isValid) {
        // Fetch teacher details
        final teacherData =
            await DatabaseHelper.instance.getTeacherByUsername(username);

        if (!mounted) return;

        if (teacherData != null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const TeacherDashboard(),
            ),
          );
        } else {
          showError('Teacher data not found');
        }
      } else {
        showError(
          'Invalid Teacher Credentials',
        );
      }
    }

    // =========================
    // STUDENT LOGIN
    // =========================

    else {
      bool isValid = await DatabaseHelper.instance.loginStudent(
        username,
        password,
      );

      if (!mounted) return;

      if (isValid) {
        // Fetch student details
        final studentData =
            await DatabaseHelper.instance.getStudentByRoll(username);

        if (!mounted) return;

        if (studentData != null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => StudentDashboard(
                studentId: studentData['roll'] ?? username,
                studentName: studentData['name'] ?? 'Student',
              ),
            ),
          );
        } else {
          showError('Student data not found');
        }
      } else {
        showError(
          'Invalid Student Credentials',
        );
      }
    }
  }

  // ====================================================
  // ERROR SNACKBAR
  // ====================================================

  void showError(
    String message,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}
