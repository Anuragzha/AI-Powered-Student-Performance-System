import 'package:flutter/material.dart';

import '../../database/database_helper.dart';

class RegisterStudentScreen extends StatefulWidget {
  const RegisterStudentScreen({super.key});

  @override
  State<RegisterStudentScreen> createState() => _RegisterStudentScreenState();
}

class _RegisterStudentScreenState extends State<RegisterStudentScreen> {
  final TextEditingController nameController = TextEditingController();

  final TextEditingController rollController = TextEditingController();

  final TextEditingController branchController = TextEditingController();

  final TextEditingController semesterController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register Student'),
        backgroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            buildField(
              nameController,
              'Student Name',
            ),
            const SizedBox(height: 20),
            buildField(
              rollController,
              'Roll Number',
            ),
            const SizedBox(height: 20),
            buildField(
              branchController,
              'Branch',
            ),
            const SizedBox(height: 20),
            buildField(
              semesterController,
              'Semester',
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
                    rollController.text.isEmpty ||
                    branchController.text.isEmpty ||
                    semesterController.text.isEmpty ||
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

                await DatabaseHelper.instance.insertStudent({
                  'name': nameController.text,
                  'roll': rollController.text,
                  'branch': branchController.text,
                  'semester': semesterController.text,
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
                      'Student Registered Successfully',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );

                // =========================
                // CLEAR FIELDS
                // =========================

                nameController.clear();

                rollController.clear();

                branchController.clear();

                semesterController.clear();

                passwordController.clear();

                // =========================
                // GO BACK
                // =========================

                Navigator.pop(stateContext);
              },
              child: const Text(
                'REGISTER STUDENT',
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
