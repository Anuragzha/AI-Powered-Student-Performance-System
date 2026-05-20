import 'package:flutter/material.dart';

import '../../database/database_helper.dart';

class AttendanceAnalyticsScreen extends StatefulWidget {
  const AttendanceAnalyticsScreen({
    super.key,
  });

  @override
  State<AttendanceAnalyticsScreen> createState() =>
      _AttendanceAnalyticsScreenState();
}

class _AttendanceAnalyticsScreenState extends State<AttendanceAnalyticsScreen> {
  List<Map<String, dynamic>> attendanceList = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    loadAttendance();
  }

  Future loadAttendance() async {
    final data = await DatabaseHelper.instance.getLowAttendanceStudents();

    setState(() {
      attendanceList = data;

      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        title: const Text(
          'Attendance Analytics',
        ),
        backgroundColor: Colors.black,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : attendanceList.isEmpty
              ? const Center(
                  child: Text(
                    'No Low Attendance Students',
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: attendanceList.length,
                  itemBuilder: (context, index) {
                    final item = attendanceList[index];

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
                              color: Colors.cyanAccent,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Subject: ${item['subject']}',
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Attendance: ${item['attendance']}%',
                            style: const TextStyle(
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'AI Insight: Attendance is below safe threshold.',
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
