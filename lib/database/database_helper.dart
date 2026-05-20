import 'dart:async';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    return _database ??= await _initDatabase();
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'neurograde_ai.db');

    return openDatabase(
      path,
      version: 4,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE students(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        roll TEXT NOT NULL,
        branch TEXT NOT NULL,
        semester TEXT NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE teachers(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        username TEXT NOT NULL,
        subject TEXT NOT NULL,
        branch TEXT,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE performance(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        studentId TEXT NOT NULL,
        subject TEXT NOT NULL,
        marks INTEGER NOT NULL,
        attendance INTEGER NOT NULL,
        assignment INTEGER NOT NULL,
        teacherNotes TEXT,
        uploadedDate TEXT
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.transaction((txn) async {
        await txn.execute('ALTER TABLE performance RENAME TO performance_old');

        await txn.execute('''
          CREATE TABLE performance(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            studentId TEXT NOT NULL,
            subject TEXT NOT NULL,
            marks INTEGER NOT NULL,
            attendance INTEGER NOT NULL,
            assignment INTEGER NOT NULL,
            teacherNotes TEXT,
            uploadedDate TEXT
          )
        ''');

        await txn.execute('''
          INSERT INTO performance (id, studentId, subject, marks, attendance, assignment, teacherNotes, uploadedDate)
          SELECT id, studentId, subject, marks, attendance, assignment, NULL, NULL
          FROM performance_old
        ''');

        await txn.execute('DROP TABLE performance_old');
      });
    }
    if (oldVersion < 3 && oldVersion >= 2) {
      await db.transaction((txn) async {
        try {
          await txn
              .execute('ALTER TABLE performance ADD COLUMN teacherNotes TEXT');
        } catch (e) {
          // Column might already exist
        }
        try {
          await txn
              .execute('ALTER TABLE performance ADD COLUMN uploadedDate TEXT');
        } catch (e) {
          // Column might already exist
        }
      });
    }
  }

  Future<int> insertStudent(Map<String, dynamic> student) async {
    final db = await database;
    return db.insert('students', student);
  }

  Future<int> deleteStudent(int id) async {
    final db = await database;
    return db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getStudents() async {
    final db = await database;
    return db.query('students', orderBy: 'id DESC');
  }

  Future<int> insertTeacher(Map<String, dynamic> teacher) async {
    final db = await database;
    return db.insert('teachers', teacher);
  }

  Future<int> deleteTeacher(int id) async {
    final db = await database;
    return db.delete('teachers', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getTeachers() async {
    final db = await database;
    return db.query('teachers', orderBy: 'id DESC');
  }

  Future<int> insertPerformance(Map<String, dynamic> performance) async {
    final db = await database;
    return db.insert('performance', performance);
  }

  Future<bool> loginTeacher(String username, String password) async {
    final db = await database;
    final result = await db.query(
      'teachers',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  Future<bool> loginStudent(String roll, String password) async {
    final db = await database;
    final result = await db.query(
      'students',
      where: 'roll = ? AND password = ?',
      whereArgs: [roll, password],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  // ==========================================
// GET STUDENT PERFORMANCE
// ==========================================

  Future<Map<String, dynamic>?> getStudentPerformance(
    String studentId,
  ) async {
    final db = await database;

    final result = await db.query(
      'performance',
      where: 'studentId = ?',
      whereArgs: [studentId],
      orderBy: 'id DESC',
      limit: 1,
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  // ==========================================
// GET ALL PERFORMANCE RECORDS
// ==========================================

  Future<List<Map<String, dynamic>>> getStudentPerformances(
    String studentId,
  ) async {
    final db = await database;

    return await db.query(
      'performance',
      where: 'studentId = ?',
      whereArgs: [studentId],
      orderBy: 'id DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getPerformanceBySubject(
      String studentId, String subject) async {
    final db = await database;
    return db.query(
      'performance',
      where: 'studentId = ? AND subject = ?',
      whereArgs: [studentId, subject],
      limit: 1,
    );
  }

  Future<Map<String, dynamic>?> getStudentByRoll(String roll) async {
    final db = await database;
    final result = await db.query(
      'students',
      where: 'roll = ?',
      whereArgs: [roll],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<Map<String, dynamic>?> getTeacherByUsername(String username) async {
    final db = await database;
    final result = await db.query(
      'teachers',
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<List<Map<String, dynamic>>> getStudentsByBranch(String branch) async {
    final db = await database;
    return db.query(
      'students',
      where: 'branch = ?',
      whereArgs: [branch],
      orderBy: 'name ASC',
    );
  }

//get all performance records (for Teacher dashboard)
  Future<List<Map<String, dynamic>>> getAllPerformance() async {
    final db = await database;

    return await db.query(
      'performance',
      orderBy: 'id DESC',
    );
  }

  Future<int> updatePerformance(
    int id,
    Map<String, dynamic> row,
  ) async {
    final db = await database;

    return await db.update(
      'performance',
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deletePerformance(
    int id,
  ) async {
    final db = await database;

    return await db.delete(
      'performance',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

// Get students with attendance below 75%
  Future<List<Map<String, dynamic>>> getLowAttendanceStudents() async {
    final db = await database;

    return await db.query(
      'performance',
      where: 'attendance < ?',
      whereArgs: [75],
    );
  }

  // Get students with marks below 40
  Future<List<Map<String, dynamic>>> getWeakStudents() async {
    final db = await database;

    return await db.query(
      'performance',
      where: 'marks < ? OR attendance < ?',
      whereArgs: [40, 75],
    );
  }
// Get total number of students

  Future<int> getStudentCount() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM students',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

// Get total number of teachers
  Future<int> getTeacherCount() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM teachers',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

// Get total number of performance records
  Future<int> getPerformanceCount() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM performance',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Get average marks across all students and subjects
  Future<double> getAverageMarks() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT AVG(marks) as avgMarks FROM performance',
    );

    return (result.first['avgMarks'] as num?)?.toDouble() ?? 0.0;
  }

// Get count of students with attendance below 75%
  Future<int> getLowAttendanceCount() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM performance WHERE attendance < 75',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

// weak students count (marks < 40 or attendance < 75)
  Future<int> getWeakStudentCount() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM performance WHERE marks < 40',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Get top marks across all students and subjects
  Future<double> getTopMarks() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT MAX(marks) as topMarks FROM performance',
    );

    return (result.first['topMarks'] as num?)?.toDouble() ?? 0;
  }
}
