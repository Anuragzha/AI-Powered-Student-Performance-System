class PerformanceModel {
  final int id;
  final String studentId;
  final String subject;
  final int marks;
  final int attendance;
  final int assignment;
  final String? teacherNotes;
  final String? uploadedDate;

  PerformanceModel({
    required this.id,
    required this.studentId,
    required this.subject,
    required this.marks,
    required this.attendance,
    required this.assignment,
    this.teacherNotes,
    this.uploadedDate,
  });

  factory PerformanceModel.fromMap(Map<String, dynamic> map) {
    return PerformanceModel(
      id: map['id'] ?? 0,
      studentId: map['studentId'] ?? '',
      subject: map['subject'] ?? '',
      marks: map['marks'] ?? 0,
      attendance: map['attendance'] ?? 0,
      assignment: map['assignment'] ?? 0,
      teacherNotes: map['teacherNotes'],
      uploadedDate: map['uploadedDate'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'subject': subject,
      'marks': marks,
      'attendance': attendance,
      'assignment': assignment,
      'teacherNotes': teacherNotes,
      'uploadedDate': uploadedDate,
    };
  }
}
