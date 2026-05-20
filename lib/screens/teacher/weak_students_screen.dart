import 'package:flutter/material.dart';

import '../../database/database_helper.dart';

class WeakStudentsScreen extends StatefulWidget {
  const WeakStudentsScreen({
    super.key,
  });

  @override
  State<WeakStudentsScreen> createState() => _WeakStudentsScreenState();
}

class _WeakStudentsScreenState extends State<WeakStudentsScreen> {
  List<Map<String, dynamic>> weakStudents = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    loadWeakStudents();
  }

  Future loadWeakStudents() async {
    final data = await DatabaseHelper.instance.getWeakStudents();

    setState(() {
      weakStudents = data;

      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        title: const Text(
          'Weak Students',
        ),
        backgroundColor: Colors.black,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : weakStudents.isEmpty
              ? const Center(
                  child: Text(
                    'No Weak Students',
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: weakStudents.length,
                  itemBuilder: (context, index) {
                    final item = weakStudents[index];

                    return Container(
                      margin: const EdgeInsets.all(12),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: const Color(
                          0xFF1E293B,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['studentId'],
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.redAccent,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Marks: ${item['marks']}',
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Attendance: ${item['attendance']}%',
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Assignment: ${item['assignment']}',
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'AI Insight: Student requires academic attention.',
                            style: TextStyle(
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
