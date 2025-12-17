import '../models/fee_structure.dart';
import 'local_db.dart';

class FeeStructureRepository {
  final _db = LocalDatabase.instance;

  Future<List<FeeStructure>> getForClass(int classId) async {
    final db = await _db.database;
    final res = await db.query(
      'fee_structure',
      where: 'class_id = ?',
      whereArgs: [classId],
    );
    return res.map((e) => FeeStructure.fromMap(e)).toList();
  }

  Future<FeeStructure> addOrUpdate(FeeStructure fs) async {
    final db = await _db.database;

    if (fs.id != null) {
      await db.update(
        'fee_structure',
        fs.toMap(),
        where: 'id = ?',
        whereArgs: [fs.id],
      );
      return fs;
    } else {
      final id = await db.insert('fee_structure', fs.toMap());
      return FeeStructure(
        id: id,
        classId: fs.classId,
        feeHeadId: fs.feeHeadId,
        amount: fs.amount,
      );
    }
  }

  Future<void> deleteStructure(int id) async {
    final db = await _db.database;
    await db.delete('fee_structure', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteForClass(int classId) async {
    final db = await _db.database;
    await db.delete(
      'fee_structure',
      where: 'class_id = ?',
      whereArgs: [classId],
    );
  }
}
