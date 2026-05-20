import 'package:flutter/material.dart';

import '../../ai/chatbot_service.dart';
import '../../services/email_service.dart';

class ChatScreen extends StatefulWidget {
  final String studentId;
  final String studentName;
  final double cgpa;
  final double attendance;
  final List<Map<String, dynamic>> performanceData;

  const ChatScreen({
    super.key,
    this.studentId = '',
    this.studentName = '',
    this.cgpa = 0.0,
    this.attendance = 0.0,
    this.performanceData = const [],
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  // ==========================================
  // CONTROLLER
  // ==========================================

  final TextEditingController messageController = TextEditingController();

  // ==========================================
  // CHAT LIST
  // ==========================================

  final List<Map<String, dynamic>> messages = [];

  bool isLoading = false;
  bool isGeneratingReport = false;
  String aiAnalysisReport = '';
  String studentEmail = '';

  // ==========================================
  // SEND MESSAGE
  // ==========================================

  Future sendMessage() async {
    final text = messageController.text.trim();

    if (text.isEmpty) return;

    // ======================================
    // ADD USER MESSAGE
    // ======================================

    setState(() {
      messages.add({
        'message': text,
        'isUser': true,
      });

      isLoading = true;
    });

    messageController.clear();

    // ======================================
    // CREATE STUDENT ANALYSIS DATA
    // ======================================

    final studentData = widget.studentId.isNotEmpty
        ? StudentAnalysisData(
            studentId: widget.studentId,
            studentName: widget.studentName,
            cgpa: widget.cgpa,
            attendance: widget.attendance,
            performanceData: widget.performanceData,
          )
        : null;

    // ======================================
    // GET AI RESPONSE WITH STUDENT DATA
    // ======================================

    final aiReply = await ChatbotService.sendMessage(text, studentData);

    // ======================================
    // ADD AI MESSAGE
    // ======================================

    setState(() {
      messages.add({
        'message': aiReply,
        'isUser': false,
      });

      isLoading = false;
    });
  }

  // ==========================================
  // GENERATE AND SEND REPORT
  // ==========================================

  Future<void> generateAndSendReport() async {
    // Check if student data is available
    if (widget.studentId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No student data available')),
      );
      return;
    }

    // Show email input dialog
    final email = await _showEmailDialog();
    if (email == null || email.isEmpty) return;

    setState(() {
      isGeneratingReport = true;
    });

    try {
      // Create student analysis data
      final studentData = StudentAnalysisData(
        studentId: widget.studentId,
        studentName: widget.studentName,
        cgpa: widget.cgpa,
        attendance: widget.attendance,
        performanceData: widget.performanceData,
      );

      // Generate AI analysis report
      final report = await ChatbotService.generateAnalysisReport(studentData);

      setState(() {
        aiAnalysisReport = report;
      });

      // Generate HTML email content
      final htmlContent = EmailService.generateReportHTML(
        studentName: widget.studentName,
        studentId: widget.studentId,
        cgpa: widget.cgpa,
        attendance: widget.attendance,
        performanceData: widget.performanceData,
        aiAnalysis: report,
      );

      // Send email
      final success = await EmailService.sendEmail(
        recipientEmail: email,
        studentName: widget.studentName,
        subject:
            'NeuroGrade AI - Performance Analysis Report for ${widget.studentName}',
        htmlContent: htmlContent,
      );

      setState(() {
        isGeneratingReport = false;
      });

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ Report sent successfully to $email'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 4),
              action: SnackBarAction(
                label: 'OK',
                textColor: Colors.white,
                onPressed: () {},
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                '❌ Failed to send report. Check console for details.',
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: 'DISMISS',
                textColor: Colors.white,
                onPressed: () {},
              ),
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        isGeneratingReport = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ==========================================
  // EMAIL INPUT DIALOG
  // ==========================================

  Future<String?> _showEmailDialog() {
    return showDialog<String>(
      context: context,
      builder: (context) {
        final emailController = TextEditingController();
        return AlertDialog(
          title: const Text('Send Report to Email'),
          content: TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: 'Enter email address',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, emailController.text);
              },
              child: const Text('Send'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'NeuroGrade AI',
        ),
        centerTitle: true,
        actions: [
          // Report button
          if (widget.studentId.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Center(
                child: isGeneratingReport
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.cyanAccent),
                        ),
                      )
                    : Tooltip(
                        message: 'Generate & Send Report via Email',
                        child: GestureDetector(
                          onTap: generateAndSendReport,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.cyanAccent.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.cyanAccent,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.mail,
                                  size: 16,
                                  color: Colors.cyanAccent,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Send Report',
                                  style: TextStyle(
                                    color: Colors.cyanAccent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // ==================================
          // CHAT AREA
          // ==================================

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];

                final isUser = message['isUser'];

                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(
                      bottom: 12,
                    ),
                    padding: const EdgeInsets.all(16),
                    constraints: const BoxConstraints(
                      maxWidth: 300,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: isUser
                          ? Colors.cyanAccent
                          : const Color(
                              0xFF1E293B,
                            ),
                    ),
                    child: Text(
                      message['message'],
                      style: TextStyle(
                        color: isUser ? Colors.black : Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // ==================================
          // LOADING
          // ==================================

          if (isLoading)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: CircularProgressIndicator(),
            ),

          // ==================================
          // INPUT AREA
          // ==================================

          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Ask NeuroGrade AI...',
                      hintStyle: const TextStyle(
                        color: Colors.grey,
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                InkWell(
                  onTap: sendMessage,
                  borderRadius: BorderRadius.circular(50),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.cyanAccent,
                    ),
                    child: const Icon(
                      Icons.send,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
