import 'package:flutter/material.dart';

import '../../database/database_helper.dart';

class ManageStudentsScreen extends StatefulWidget {
  const ManageStudentsScreen({
    super.key,
  });

  @override
  State<ManageStudentsScreen> createState() => _ManageStudentsScreenState();
}

class _ManageStudentsScreenState extends State<ManageStudentsScreen> {
  List<Map<String, dynamic>> students = [];

  @override
  void initState() {
    super.initState();

    loadStudents();
  }

  // =========================
  // LOAD STUDENTS
  // =========================

  Future loadStudents() async {
    final data = await DatabaseHelper.instance.getStudents();

    setState(() {
      students = data;
    });
  }

  // =========================
  // DELETE STUDENT
  // =========================

  Future deleteStudent(
    int id,
  ) async {
    await DatabaseHelper.instance.deleteStudent(id);

    loadStudents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Students'),
        backgroundColor: Colors.black,
      ),
      body: students.isEmpty
          ? const Center(
              child: Text(
                'No Students Found',
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            )
          : ListView.builder(
              itemCount: students.length,
              itemBuilder: (context, index) {
                final student = students[index];

                return Card(
                  color: const Color(
                    0xFF1E293B,
                  ),
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    title: Text(
                      student['name'],
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                    ),
                    subtitle: Text(
                      'Roll: ${student['roll']} | Branch: ${student['branch']}',
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        deleteStudent(
                          student['id'],
                        );
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
