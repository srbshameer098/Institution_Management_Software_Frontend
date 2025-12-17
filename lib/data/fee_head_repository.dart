import '../models/fee_head.dart';
import 'local_db.dart';

class FeeHeadRepository {
  final _db = LocalDatabase.instance;

  Future<List<FeeHead>> getFeeHeads() async {
    final db = await _db.database;
    final res = await db.query('fee_heads', orderBy: 'name ASC');
    return res.map((e) => FeeHead.fromMap(e)).toList();
  }

  Future<FeeHead> addFeeHead(FeeHead head) async {
    final db = await _db.database;
    final id = await db.insert('fee_heads', head.toMap());
    return FeeHead(id: id, name: head.name);
  }

  Future<void> deleteFeeHead(int id) async {
    final db = await _db.database;
    await db.delete('fee_heads', where: 'id = ?', whereArgs: [id]);
  }
}
