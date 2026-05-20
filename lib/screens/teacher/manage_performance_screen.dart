import 'package:flutter/material.dart';

import '../../database/database_helper.dart';

class ManagePerformanceScreen extends StatefulWidget {
  const ManagePerformanceScreen({
    super.key,
  });

  @override
  State<ManagePerformanceScreen> createState() =>
      _ManagePerformanceScreenState();
}

class _ManagePerformanceScreenState extends State<ManagePerformanceScreen> {
  List<Map<String, dynamic>> performanceList = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    loadPerformance();
  }

  // ====================================================
  // LOAD PERFORMANCE
  // ====================================================

  Future loadPerformance() async {
    final data = await DatabaseHelper.instance.getAllPerformance();

    setState(() {
      performanceList = data;

      isLoading = false;
    });
  }

  // ====================================================
  // DELETE
  // ====================================================

  Future deletePerformance(
    int id,
  ) async {
    await DatabaseHelper.instance.deletePerformance(id);

    loadPerformance();
  }

  // ====================================================
  // EDIT DIALOG
  // ====================================================

  void editDialog(
    Map<String, dynamic> item,
  ) {
    final marksController = TextEditingController(
      text: item['marks'].toString(),
    );

    final attendanceController = TextEditingController(
      text: item['attendance'].toString(),
    );

    final assignmentController = TextEditingController(
      text: item['assignment'].toString(),
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          title: const Text(
            'Edit Performance',
            style: TextStyle(
              color: Colors.white,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              buildField(
                marksController,
                'Marks',
              ),
              const SizedBox(height: 12),
              buildField(
                attendanceController,
                'Attendance',
              ),
              const SizedBox(height: 12),
              buildField(
                assignmentController,
                'Assignment',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                await DatabaseHelper.instance.updatePerformance(
                  item['id'],
                  {
                    'marks': int.parse(
                      marksController.text,
                    ),
                    'attendance': int.parse(
                      attendanceController.text,
                    ),
                    'assignment': int.parse(
                      assignmentController.text,
                    ),
                  },
                );

                if (!mounted) return;

                Navigator.pop(context);

                loadPerformance();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Manage Performance',
        ),
        backgroundColor: Colors.black,
      ),
      backgroundColor: const Color(0xFF020617),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : performanceList.isEmpty
              ? const Center(
                  child: Text(
                    'No Performance Data',
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: performanceList.length,
                  itemBuilder: (context, index) {
                    final item = performanceList[index];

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
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    editDialog(item);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.cyan,
                                  ),
                                  child: const Text(
                                    'Edit',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    deletePerformance(
                                      item['id'],
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  child: const Text(
                                    'Delete',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }

  // ====================================================
  // FIELD
  // ====================================================

  Widget buildField(
    TextEditingController controller,
    String hint,
  ) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: const TextStyle(
        color: Colors.white,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: Colors.grey,
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
