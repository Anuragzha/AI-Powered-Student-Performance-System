import 'dart:convert';

import 'package:http/http.dart' as http;

class StudentAnalysisData {
  final String studentId;
  final String studentName;
  final double cgpa;
  final double attendance;
  final List<Map<String, dynamic>> performanceData;

  StudentAnalysisData({
    required this.studentId,
    required this.studentName,
    required this.cgpa,
    required this.attendance,
    required this.performanceData,
  });
}

class ChatbotService {
  // ==========================================
  // GROQ API KEY
  // ==========================================

  static const String apiKey =
      'YOUR API KEY HERE'; // Replace with your actual API key from Groq

  // ==========================================
  // API URL
  // ==========================================

  static const String apiUrl =
      'YOUR API URL HERE'; // Replace with the actual API endpoint provided by Groq

  // ==========================================
  // FORMAT STUDENT DATA
  // ==========================================

  static String _formatStudentData(StudentAnalysisData data) {
    StringBuffer buffer = StringBuffer();

    buffer.writeln('STUDENT PROFILE:');
    buffer.writeln('Name: ${data.studentName}');
    buffer.writeln('Student ID: ${data.studentId}');
    buffer.writeln('Overall CGPA: ${data.cgpa.toStringAsFixed(2)}/10.0');
    buffer.writeln('Attendance: ${data.attendance.toStringAsFixed(1)}%');

    if (data.performanceData.isNotEmpty) {
      buffer.writeln('\nSUBJECT PERFORMANCE:');
      for (var subject in data.performanceData) {
        buffer.writeln(
          '- ${subject['subject']}: Marks: ${subject['marks']}, Assignment: ${subject['assignment'] ?? 'N/A'}, Attendance: ${subject['attendance']}%',
        );
      }

      // Calculate analytics
      double avgMarks = data.performanceData.isNotEmpty
          ? data.performanceData
                    .map((e) => (e['marks'] as num).toDouble())
                    .reduce((a, b) => a + b) /
                data.performanceData.length
          : 0;
      int lowMarkSubjects = data.performanceData
          .where((e) => (e['marks'] as num) < 40)
          .length;

      buffer.writeln('\nANALYTICS:');
      buffer.writeln('Average Marks: ${avgMarks.toStringAsFixed(2)}');
      buffer.writeln('Subjects Below 40: $lowMarkSubjects');
      buffer.writeln(
        'Attendance Status: ${data.attendance >= 75 ? 'Good' : 'Low (Below 75%)'}',
      );
    }

    return buffer.toString();
  }

  // ==========================================
  // SEND MESSAGE WITH STUDENT DATA
  // ==========================================

  static Future<String> sendMessage(
    String message,
    StudentAnalysisData? studentData,
  ) async {
    try {
      final studentContext = studentData != null
          ? _formatStudentData(studentData)
          : 'No student data available';

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          "model": "llama-3.3-70b-versatile",
          "messages": [
            {
              "role": "system",
              "content":
                  """
You are NeuroGrade AI, an advanced educational assistant designed to analyze student performance and provide personalized feedback.

$studentContext

Your task:
1. Analyze the student's academic performance, attendance, and subject-wise marks
2. Identify strengths and areas needing improvement
3. Provide actionable, motivational guidance
4. Suggest study strategies based on their performance patterns
5. Highlight positive progress and encourage improvement
6. Give specific recommendations for subjects where they're struggling

Keep your response concise (2-3 paragraphs), motivational, and practical.
              """,
            },
            {"role": "user", "content": message},
          ],
        }),
      );

      // ======================================
      // SUCCESS
      // ======================================

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        return data['choices'][0]['message']['content'];
      }

      return 'AI Error: ${response.body}';
    } catch (e) {
      return 'Failed to connect to AI: $e';
    }
  }

  // ==========================================
  // GENERATE COMPREHENSIVE REPORT
  // ==========================================

  static Future<String> generateAnalysisReport(
    StudentAnalysisData studentData,
  ) async {
    try {
      final studentContext = _formatStudentData(studentData);

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          "model": "llama-3.3-70b-versatile",
          "messages": [
            {
              "role": "system",
              "content":
                  """
You are NeuroGrade AI, an expert educational analyst. Generate a comprehensive performance report.

$studentContext

GENERATE A DETAILED REPORT INCLUDING:
1. **Overall Performance Summary**: Rate overall capability (Excellent/Good/Average/Needs Improvement)
2. **Strengths**: Identify top subjects and strong areas
3. **Areas of Concern**: Highlight struggling subjects and patterns
4. **Attendance Analysis**: Comment on attendance status
5. **Subject-wise Breakdown**: Analysis of each subject
6. **Personalized Recommendations**: Specific actionable steps
7. **Motivational Message**: Encourage student with realistic goals
8. **Study Plan Suggestions**: Concrete strategies for improvement

Make it detailed, professional, and constructive. Format clearly with headers.
              """,
            },
            {
              "role": "user",
              "content":
                  "Generate a comprehensive analysis report for this student",
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      }

      return 'Error generating report: ${response.body}';
    } catch (e) {
      return 'Failed to generate report: $e';
    }
  }

  // ==========================================
  // LEGACY METHOD - BACKWARD COMPATIBILITY
  // ==========================================

  static Future<String> sendMessageLegacy(String message) async {
    return sendMessage(message, null);
  }
}
