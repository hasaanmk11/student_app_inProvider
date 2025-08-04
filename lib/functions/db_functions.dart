// student_provider.dart
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:app/model/student_model.dart';

class StudentProvider with ChangeNotifier {
  List<StudentModel> _students = [];
  List<StudentModel> _filteredStudents = [];
  late Database _db;

  List<StudentModel> get students => _students;
  List<StudentModel> get filtered => _filteredStudents;

  Future<void> initializeDB() async {
    _db = await openDatabase(
      "Students.db",
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE student (id INTEGER PRIMARY KEY, name TEXT, age TEXT, image TEXT)',
        );
      },
    );
    await fetchStudents();
  }

  Future<void>  fetchStudents() async {
    final result = await _db.rawQuery("SELECT * FROM student");
    _students = result.map((e) => StudentModel.fromMap(e)).toList();
    _filteredStudents = List.from(_students);
    notifyListeners();
  }

  Future<void> addStudent(String name, String age, String image) async {
    await _db.rawInsert(
      'INSERT INTO student(name, age, image) VALUES(?, ?, ?)',
      [name, age, image],
    );
    await fetchStudents();
  }

  Future<void> deleteStudent(int id) async {
    await _db.rawDelete('DELETE FROM student WHERE id = ?', [id]);
    await fetchStudents();
  }

  Future<void> editStudent(
    int id,
    String name,
    String age,
    String image,
  ) async {
    await _db.rawUpdate(
      'UPDATE student SET name = ?, age = ?, image = ? WHERE id = ?',
      [name, age, image, id],
    );
    await fetchStudents();
  }

  void searchStudent(String query) {
    if (query.isEmpty) {
      _filteredStudents = List.from(_students);
    } else {
      _filteredStudents =
          _students
              .where(
                (student) =>
                    student.name.toLowerCase().contains(query.toLowerCase()),
              )
              .toList();
    }
    notifyListeners();
  }
}
