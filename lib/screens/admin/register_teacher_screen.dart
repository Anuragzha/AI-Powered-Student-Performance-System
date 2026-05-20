import 'package:flutter/material.dart';

import '../../database/database_helper.dart';

class RegisterTeacherScreen extends StatefulWidget {
  const RegisterTeacherScreen({super.key});

  @override
  State<RegisterTeacherScreen> createState() => _RegisterTeacherScreenState();
}

class _RegisterTeacherScreenState extends State<RegisterTeacherScreen> {
  final TextEditingController nameController = TextEditingController();

  final TextEditingController usernameController = TextEditingController();

  final TextEditingController subjectController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register Teacher'),
        backgroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            buildField(
              nameController,
              'Teacher Name',
            ),
            const SizedBox(height: 20),
            buildField(
              usernameController,
              'Username',
            ),
            const SizedBox(height: 20),
            buildField(
              subjectController,
              'Subject',
            ),
            const SizedBox(height: 20),
            buildField(
              passwordController,
              'Password',
              isPassword: true,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyanAccent,
                foregroundColor: Colors.black,
                minimumSize: const Size(
                  double.infinity,
                  55,
                ),
              ),
              onPressed: () async {
                // =========================
                // VALIDATION
                // =========================

                if (nameController.text.isEmpty ||
                    usernameController.text.isEmpty ||
                    subjectController.text.isEmpty ||
                    passwordController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Please fill all fields',
                      ),
                    ),
                  );

                  return;
                }

                // =========================
                // INSERT INTO SQLITE
                // =========================

                await DatabaseHelper.instance.insertTeacher({
                  'name': nameController.text,
                  'username': usernameController.text,
                  'subject': subjectController.text,
                  'password': passwordController.text,
                });

                if (!mounted) return;
                final stateContext = this.context;

                // =========================
                // SUCCESS MESSAGE
                // =========================

                ScaffoldMessenger.of(stateContext).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Teacher Registered Successfully',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );

                // =========================
                // CLEAR FIELDS
                // =========================

                nameController.clear();

                usernameController.clear();

                subjectController.clear();

                passwordController.clear();

                // =========================
                // GO BACK
                // =========================

                Navigator.pop(stateContext);
              },
              child: const Text(
                'REGISTER TEACHER',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ====================================================
  // TEXT FIELD WIDGET
  // ====================================================

  Widget buildField(
    TextEditingController controller,
    String hint, {
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(
        color: Colors.white,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: Colors.grey,
        ),
        filled: true,
        fillColor: const Color.fromRGBO(255, 255, 255, 0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
