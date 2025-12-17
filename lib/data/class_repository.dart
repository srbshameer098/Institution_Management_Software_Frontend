import '../models/class_item.dart';
import 'local_db.dart';

class ClassRepository {
  final _db = LocalDatabase.instance;

  Future<List<ClassItem>> getClasses() => _db.getAllClasses();

  Future<ClassItem> addClass(ClassItem c) async {
    final id = await _db.insertClass(c);
    return ClassItem(id: id, name: c.name, section: c.section);
  }

  Future<void> deleteClass(int id) async {
    await _db.deleteClass(id);
  }
}
