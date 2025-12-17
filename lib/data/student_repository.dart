import '../data/local_db.dart';
import '../models/student.dart';

class StudentRepository {
  final LocalDatabase _db = LocalDatabase.instance;

  // Load all students from local SQLite
  Future<List<Student>> getStudents() => _db.getStudents();

  // Used by StudentFormPage's _save()
  Future<void> insertOrUpdate(Student s) async {
    if (s.id == null) {
      await _db.insertStudent(s);
    } else {
      await _db.updateStudent(s);
    }
  }

  // Used by StudentListPage _deleteStudent
  Future<void> deleteStudent(int id) async {
    await _db.deleteStudent(id);
  }
}
