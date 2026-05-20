import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class EmailService {
  // ==========================================
  // CONFIGURATION
  // ==========================================

  // Using MailerX API - A simple REST API for sending emails
  // Alternative: You can use Firebase, SendGrid, Mailgun, etc.
  static const String apiUrl =
      'YOUR API URL HERE'; // Using Brevo (formerly Sendinblue)

  // Store your API key securely - consider using environment variables
  static const String apiKey = 'YOUR API KEY HERE'; // Replace with actual key

  // ==========================================
  // SEND EMAIL
  // ==========================================

  static Future<bool> sendEmail({
    required String recipientEmail,
    required String studentName,
    required String subject,
    required String htmlContent,
  }) async {
    try {
      print('═══════════════════════════════════════════════');
      print('📧 EMAIL SENDING INITIATED');
      print('═══════════════════════════════════════════════');
      print('API URL: $apiUrl');
      print('API Key (first 20 chars): ${apiKey.substring(0, 20)}...');
      print('Recipient Email: $recipientEmail');
      print('Student Name: $studentName');
      print('Subject: $subject');
      print('HTML Content Length: ${htmlContent.length} chars');

      // Validate email format
      if (!_isValidEmail(recipientEmail)) {
        print('❌ Invalid email format: $recipientEmail');
        return false;
      }

      final emailPayload = {
        'sender': {
          'name': 'NeuroGrade AI',
          'email': 'Your Gmail Address Here', // Replace with your sender email
        },
        'to': [
          {'email': recipientEmail, 'name': studentName},
        ],
        'subject': subject,
        'htmlContent': htmlContent,
      };

      print('\n📤 Sending payload...');
      print('Payload: ${jsonEncode(emailPayload).substring(0, 100)}...');

      final response = await http
          .post(
            Uri.parse(apiUrl),
            headers: {
              'accept': 'application/json',
              'api-key': apiKey,
              'content-type': 'application/json',
            },
            body: jsonEncode(emailPayload),
          )
          .timeout(const Duration(seconds: 15));

      print('\n📨 API Response:');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('Response Headers: ${response.headers}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('\n✅ Email sent successfully!');
        print(
          'Message ID: ${responseData['messageId'] ?? responseData['id'] ?? 'N/A'}',
        );
        return true;
      } else if (response.statusCode == 400) {
        print('\n❌ Bad Request (400):');
        _printApiError(response.body);
        return false;
      } else if (response.statusCode == 401) {
        print('\n❌ Unauthorized (401) - Invalid API Key');
        print('Please verify your Brevo API key is correct');
        return false;
      } else if (response.statusCode == 403) {
        print('\n❌ Forbidden (403) - Check API permissions');
        return false;
      } else if (response.statusCode == 429) {
        print('\n❌ Rate Limited (429) - Too many requests');
        return false;
      } else {
        print('\n❌ Unexpected error (${response.statusCode})');
        _printApiError(response.body);
        return false;
      }
    } on http.ClientException catch (e) {
      print('❌ Network Error: $e');
      print('Check your internet connection');
      return false;
    } on TimeoutException catch (e) {
      print('❌ Request Timeout: $e');
      print('API took too long to respond');
      return false;
    } catch (e) {
      print('❌ Unexpected Error: $e');
      print('Error Type: ${e.runtimeType}');
      return false;
    }
  }

  // ==========================================
  // VALIDATE EMAIL FORMAT
  // ==========================================

  static bool _isValidEmail(String email) {
    final regex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return regex.hasMatch(email);
  }

  // ==========================================
  // PRINT API ERROR
  // ==========================================

  static void _printApiError(String responseBody) {
    try {
      final error = jsonDecode(responseBody);
      print(
        'Error Message: ${error['message'] ?? error['error'] ?? 'Unknown'}',
      );
      print('Full Error: $error');
    } catch (e) {
      print('Raw Response: $responseBody');
    }
  }

  // ==========================================
  // GENERATE HTML EMAIL TEMPLATE
  // ==========================================

  static String generateReportHTML({
    required String studentName,
    required String studentId,
    required double cgpa,
    required double attendance,
    required List<Map<String, dynamic>> performanceData,
    required String aiAnalysis,
  }) {
    String subjectRows = '';
    double avgMarks = 0;

    if (performanceData.isNotEmpty) {
      avgMarks =
          performanceData
              .map((e) => (e['marks'] as num).toDouble())
              .reduce((a, b) => a + b) /
          performanceData.length;

      for (var subject in performanceData) {
        subjectRows +=
            '''
        <tr>
          <td style="padding: 10px; border-bottom: 1px solid #e0e0e0;">
            ${subject['subject']}
          </td>
          <td style="padding: 10px; border-bottom: 1px solid #e0e0e0; text-align: center;">
            ${subject['marks']}
          </td>
          <td style="padding: 10px; border-bottom: 1px solid #e0e0e0; text-align: center;">
            ${subject['assignment'] ?? 'N/A'}
          </td>
          <td style="padding: 10px; border-bottom: 1px solid #e0e0e0; text-align: center;">
            ${subject['attendance']}%
          </td>
        </tr>
        ''';
      }
    }

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <style>
    body {
      font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
      background: #f5f5f5;
      padding: 20px;
    }
    .container {
      max-width: 800px;
      margin: 0 auto;
      background: white;
      border-radius: 10px;
      overflow: hidden;
      box-shadow: 0 2px 10px rgba(0,0,0,0.1);
    }
    .header {
      background: linear-gradient(135deg, #0EA5E9 0%, #06B6D4 100%);
      color: white;
      padding: 30px;
      text-align: center;
    }
    .header h1 {
      margin: 0;
      font-size: 28px;
    }
    .header p {
      margin: 5px 0 0 0;
      opacity: 0.9;
    }
    .content {
      padding: 30px;
    }
    .section {
      margin-bottom: 30px;
    }
    .section h2 {
      color: #0F172A;
      font-size: 18px;
      border-bottom: 2px solid #0EA5E9;
      padding-bottom: 10px;
      margin-top: 0;
    }
    .student-info {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 20px;
      margin-bottom: 20px;
    }
    .info-card {
      background: #f8f9fa;
      padding: 15px;
      border-radius: 8px;
      border-left: 4px solid #0EA5E9;
    }
    .info-label {
      font-size: 12px;
      color: #666;
      text-transform: uppercase;
      letter-spacing: 1px;
    }
    .info-value {
      font-size: 24px;
      font-weight: bold;
      color: #0EA5E9;
      margin-top: 5px;
    }
    table {
      width: 100%;
      border-collapse: collapse;
      margin-top: 10px;
    }
    table th {
      background: #f8f9fa;
      color: #0F172A;
      padding: 12px;
      text-align: left;
      font-weight: 600;
      border-bottom: 2px solid #0EA5E9;
    }
    .analysis {
      background: #f0f9ff;
      border-left: 4px solid #0EA5E9;
      padding: 15px;
      border-radius: 5px;
      line-height: 1.6;
      color: #333;
    }
    .footer {
      background: #0F172A;
      color: white;
      padding: 20px;
      text-align: center;
      font-size: 12px;
    }
    .badge {
      display: inline-block;
      padding: 5px 10px;
      border-radius: 20px;
      font-size: 12px;
      font-weight: 600;
    }
    .badge-good {
      background: #d4edda;
      color: #155724;
    }
    .badge-warning {
      background: #fff3cd;
      color: #856404;
    }
    .badge-danger {
      background: #f8d7da;
      color: #721c24;
    }
  </style>
</head>
<body>
  <div class="container">
    <!-- Header -->
    <div class="header">
      <h1>📊 NeuroGrade AI</h1>
      <p>Student Performance Analysis Report</p>
    </div>

    <!-- Content -->
    <div class="content">
      <!-- Student Information -->
      <div class="section">
        <h2>Student Information</h2>
        <div class="student-info">
          <div class="info-card">
            <div class="info-label">Name</div>
            <div class="info-value">$studentName</div>
          </div>
          <div class="info-card">
            <div class="info-label">Student ID</div>
            <div class="info-value">$studentId</div>
          </div>
          <div class="info-card">
            <div class="info-label">Current CGPA</div>
            <div class="info-value">${cgpa.toStringAsFixed(2)}</div>
          </div>
          <div class="info-card">
            <div class="info-label">Attendance</div>
            <div class="info-value">${attendance.toStringAsFixed(1)}%</div>
          </div>
        </div>
      </div>

      <!-- Performance Metrics -->
      <div class="section">
        <h2>Performance Metrics</h2>
        <table>
          <thead>
            <tr>
              <th>Subject</th>
              <th style="text-align: center;">Marks</th>
              <th style="text-align: center;">Assignment</th>
              <th style="text-align: center;">Attendance</th>
            </tr>
          </thead>
          <tbody>
            $subjectRows
          </tbody>
        </table>
        <div style="margin-top: 15px;">
          <strong>Average Marks:</strong> ${avgMarks.toStringAsFixed(2)}/100
          <span class="badge ${avgMarks >= 75
        ? 'badge-good'
        : avgMarks >= 60
        ? 'badge-warning'
        : 'badge-danger'}">
            ${avgMarks >= 75
        ? 'Excellent'
        : avgMarks >= 60
        ? 'Good'
        : 'Needs Improvement'}
          </span>
        </div>
      </div>

      <!-- AI Analysis -->
      <div class="section">
        <h2>AI Analysis & Recommendations</h2>
        <div class="analysis">
          $aiAnalysis
        </div>
      </div>

      <!-- Tips -->
      <div class="section">
        <h2>💡 Tips for Improvement</h2>
        <ul style="line-height: 1.8; color: #333;">
          <li>Review subjects where marks are below 40</li>
          <li>Maintain attendance above 75% for better performance</li>
          <li>Focus on consistent studying rather than last-minute cramming</li>
          <li>Utilize chatbot for personalized guidance</li>
          <li>Discuss weak areas with your teachers</li>
        </ul>
      </div>
    </div>

    <!-- Footer -->
    <div class="footer">
      <p>This is an automated report generated by NeuroGrade AI</p>
      <p>Generated on: ${DateTime.now().toString().split('.')[0]}</p>
      <p>© 2026 NeuroGrade. All rights reserved.</p>
    </div>
  </div>
</body>
</html>
    ''';
  }
}
