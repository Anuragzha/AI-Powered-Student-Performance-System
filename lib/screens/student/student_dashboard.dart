import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../database/database_helper.dart';

import 'performance_screen.dart';
import '../chatbot/chat_screen.dart';

class StudentDashboard extends StatefulWidget {
  final String studentId;

  final String studentName;

  const StudentDashboard({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int _currentTabIndex = 0;

  List<Map<String, dynamic>> performanceData = [];

  double cgpa = 0.0;

  double attendance = 0.0;

  bool isLoading = true;
  // ======================================
// AI ANALYSIS
// ======================================

  String aiAnalysis = '';

  bool isAnalyzing = false;

  @override
  void initState() {
    super.initState();

    loadPerformance();
  }

  // ====================================================
  // LOAD PERFORMANCE
  // ====================================================

  Future loadPerformance() async {
    final data = await DatabaseHelper.instance.getStudentPerformances(
      widget.studentId,
    );

    double totalMarks = 0;

    double totalAttendance = 0;

    for (var item in data) {
      totalMarks += (item['marks'] as num).toDouble();

      totalAttendance += (item['attendance'] as num).toDouble();
    }

    if (data.isNotEmpty) {
      cgpa = ((totalMarks / data.length) / 10).clamp(0, 10);

      attendance = totalAttendance / data.length;
    }

    setState(() {
      performanceData = data;

      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        title: const Text(
          'Student Dashboard',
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
              builder: (_) => ChatScreen(
                studentId: widget.studentId,
                studentName: widget.studentName,
                cgpa: cgpa,
                attendance: attendance,
                performanceData: performanceData,
              ),
            ),
          );
        },
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.cyanAccent,
              ),
            )
          : _currentTabIndex == 0
              ? _buildOverviewTab()
              : _buildPerformanceTab(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTabIndex,
        backgroundColor: const Color(0xFF0F172A),
        selectedItemColor: Colors.cyanAccent,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentTabIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Overview',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Performance',
          ),
        ],
      ),
    );
  }

  // ====================================================
  // OVERVIEW TAB
  // ====================================================

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // =================================================
          // WELCOME CARD
          // =================================================

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF0EA5E9),
                  Color(0xFF06B6D4),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.cyanAccent.withOpacity(0.35),
                  blurRadius: 25,
                  offset: const Offset(
                    0,
                    12,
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
                    color: Colors.white.withOpacity(0.2),
                  ),
                  child: const Icon(
                    Icons.psychology,
                    size: 32,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'AI Powered Student',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.studentName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.studentId,
                        style: const TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // =================================================
          // INFO CARDS
          // =================================================

          Row(
            children: [
              Expanded(
                child: infoCard(
                  'Current CGPA',
                  cgpa.toStringAsFixed(2),
                  Icons.school,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: infoCard(
                  'Attendance',
                  '${attendance.toStringAsFixed(1)}%',
                  Icons.bar_chart,
                ),
              ),
            ],
          ),

          const SizedBox(height: 30),

          // =================================================
          // CHART TITLE
          // =================================================

          const Text(
            'Subject Performance',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 18),

          // =================================================
          // CHART CONTAINER
          // =================================================

          Container(
            height: 320,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.04),
                  Colors.white.withOpacity(0.02),
                ],
              ),
              border: Border.all(
                color: Colors.cyanAccent.withOpacity(0.2),
              ),
            ),
            child: BarChart(
              BarChartData(
                maxY: 100,
                alignment: BarChartAlignment.spaceAround,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.white.withOpacity(0.08),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 35,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: false,
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: false,
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() < performanceData.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              performanceData[value.toInt()]['subject'],
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          );
                        }

                        return const Text('');
                      },
                    ),
                  ),
                ),
                barGroups: performanceData.asMap().entries.map((entry) {
                  final index = entry.key;

                  final item = entry.value;

                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: (item['marks'] as num).toDouble(),
                        width: 18,
                        borderRadius: BorderRadius.circular(10),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF06B6D4),
                            Color(0xFF0EA5E9),
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ====================================================
  // PERFORMANCE TAB
  // ====================================================

  Widget _buildPerformanceTab() {
    return StudentPerformanceScreen(
      studentId: widget.studentId,
      studentName: widget.studentName,
    );
  }

  // ====================================================
  // INFO CARD
  // ====================================================

  Widget infoCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0F172A),
            Color(0xFF1E293B),
          ],
        ),
        border: Border.all(
          color: Colors.cyanAccent.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: Colors.cyanAccent,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.cyanAccent,
            ),
          ),
        ],
      ),
    );
  }
}
