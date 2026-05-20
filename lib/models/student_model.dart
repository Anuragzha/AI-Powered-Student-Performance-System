class StudentModel {
  final int id;
  final String name;
  final String roll;
  final String branch;
  final String semester;

  StudentModel({
    required this.id,
    required this.name,
    required this.roll,
    required this.branch,
    required this.semester,
  });

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      id: map['id'] ?? 0,
      name: map['name'] ?? '',
      roll: map['roll'] ?? '',
      branch: map['branch'] ?? '',
      semester: map['semester'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'roll': roll,
      'branch': branch,
      'semester': semester,
    };
  }
}
