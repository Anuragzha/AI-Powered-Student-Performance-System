import 'package:flutter/material.dart';

import '../../database/database_helper.dart';

class ManageTeachersScreen extends StatefulWidget {
  const ManageTeachersScreen({
    super.key,
  });

  @override
  State<ManageTeachersScreen> createState() => _ManageTeachersScreenState();
}

class _ManageTeachersScreenState extends State<ManageTeachersScreen> {
  List<Map<String, dynamic>> teachers = [];

  @override
  void initState() {
    super.initState();

    loadTeachers();
  }

  // =========================
  // LOAD TEACHERS
  // =========================

  Future loadTeachers() async {
    final data = await DatabaseHelper.instance.getTeachers();

    setState(() {
      teachers = data;
    });
  }

  // =========================
  // DELETE TEACHER
  // =========================

  Future deleteTeacher(
    int id,
  ) async {
    await DatabaseHelper.instance.deleteTeacher(id);

    loadTeachers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Teachers'),
        backgroundColor: Colors.black,
      ),
      body: teachers.isEmpty
          ? const Center(
              child: Text(
                'No Teachers Found',
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            )
          : ListView.builder(
              itemCount: teachers.length,
              itemBuilder: (context, index) {
                final teacher = teachers[index];

                return Card(
                  color: const Color(
                    0xFF1E293B,
                  ),
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    title: Text(
                      teacher['name'],
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                    ),
                    subtitle: Text(
                      'Subject: ${teacher['subject']}',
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
                        deleteTeacher(
                          teacher['id'],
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
