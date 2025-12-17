import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/attendence.dart';
import '../models/class_item.dart';
import '../models/fee_payment.dart';
import '../models/fee_payment_item.dart';
import '../models/staff.dart';
import '../models/student.dart';
import '../sync/sync_status.dart';

class LocalDatabase {
  LocalDatabase._internal();
  static final LocalDatabase instance = LocalDatabase._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await databaseFactory.getDatabasesPath();
    final path = join(dbPath, 'institution_management.db');

    return await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 6,
        onCreate: _onCreate,
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 5) {
            // your old attendance upgrades...
          }
          if (oldVersion < 6) {
            // Add sync columns to fee_payments if missing
            try {
              await db.execute(
                "ALTER TABLE fee_payments ADD COLUMN sync_status TEXT NOT NULL DEFAULT 'PENDING'",
              );
            } catch (_) {}

            try {
              await db.execute(
                "ALTER TABLE fee_payments ADD COLUMN server_id INTEGER",
              );
            } catch (_) {}
          }
        },
      ),
    );
  }

  String _dateKey(DateTime d) {
    // Store as YYYY-MM-DD in local DB
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE students(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        admission_no TEXT NOT NULL,
        name TEXT NOT NULL,
        class_name TEXT,
        section TEXT,
        phone TEXT,
        parent_name TEXT,
        admission_date TEXT NOT NULL,
        sync_status TEXT NOT NULL DEFAULT 'PENDING',
        server_id INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE attendance(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        status TEXT NOT NULL,
        remarks TEXT,
        sync_status TEXT NOT NULL DEFAULT 'PENDING',
        server_id INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE classes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        section TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE fee_heads(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE fee_structure(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        class_id INTEGER NOT NULL,
        fee_head_id INTEGER NOT NULL,
        amount REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE fee_payments(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id INTEGER NOT NULL,
    total_amount REAL NOT NULL,
    date TEXT NOT NULL,
    method TEXT, CREATE TABLE fee_payments(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id INTEGER NOT NULL,
    total_amount REAL NOT NULL,
    date TEXT NOT NULL,
    method TEXT,
    notes TEXT,
    sync_status TEXT NOT NULL DEFAULT 'PENDING',
    server_id INTEGER
  )
    notes TEXT,
    sync_status TEXT NOT NULL DEFAULT 'PENDING',
    server_id INTEGER
  )
    ''');

    await db.execute('''
      CREATE TABLE fee_payment_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        payment_id INTEGER NOT NULL,
        fee_head_id INTEGER NOT NULL,
        amount REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE staff(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        role TEXT,
        phone TEXT,
        email TEXT,
        address TEXT,
        salary REAL,
        join_date TEXT,
        status TEXT NOT NULL DEFAULT 'ACTIVE',
        sync_status TEXT NOT NULL DEFAULT 'PENDING',
        server_id INTEGER
      )
    ''');
  }

  // ------- STUDENT CRUD -------

  Future<List<Student>> getStudents() async {
    final db = await database;
    final rows = await db.query('students', orderBy: 'name ASC');
    return rows.map((m) => Student.fromMap(m)).toList();
  }

  Future<int> insertStudent(Student s) async {
    final db = await database;
    return await db.insert(
      'students',
      s.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateStudent(Student s) async {
    final db = await database;
    if (s.id == null) {
      throw ArgumentError('updateStudent called with null id');
    }
    return await db.update(
      'students',
      s.toMap(),
      where: 'id = ?',
      whereArgs: [s.id],
    );
  }

  Future<int> deleteStudent(int id) async {
    final db = await database;
    return await db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- ATTENDANCE HELPERS ----------

  Future<int> insertAttendance(Attendance a) async {
    final db = await database;
    final map = a.toMap();
    // Store date as YYYY-MM-DD so dashboard summary works
    map['date'] = _dateKey(a.date);
    return await db.insert('attendance', map);
  }

  Future<List<Attendance>> getAttendanceForDate(DateTime date) async {
    final db = await database;
    final dayStr = _dateKey(date);

    final rows = await db.query(
      'attendance',
      where: 'date = ?',
      whereArgs: [dayStr],
      orderBy: 'student_id ASC',
    );

    return rows.map((m) => Attendance.fromMap(m)).toList();
  }

  // (Use SyncStatus enum for consistency)
  Future<List<Attendance>> getPendingAttendance() async {
    final db = await database;
    final res = await db.query(
      'attendance',
      where: 'sync_status = ?',
      whereArgs: [SyncStatus.pending],
    );
    return res.map((e) => Attendance.fromMap(e)).toList();
  }

  Future<void> markAttendanceSynced(int id) async {
    final db = await database;
    await db.update(
      'attendance',
      {'sync_status': SyncStatus.synced},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteAttendanceForDate(DateTime date) async {
    final db = await database;
    final dayStr = _dateKey(date);

    await db.delete('attendance', where: 'date = ?', whereArgs: [dayStr]);
  }

  // ---------- DASHBOARD HELPERS ----------

  Future<int> getStudentCount() async {
    final db = await database;
    try {
      final result = await db.rawQuery('SELECT COUNT(*) AS cnt FROM students');
      final count = (result.first['cnt'] as int?) ?? 0;
      return count;
    } catch (e) {
      print('getStudentCount error: $e');
      return 0;
    }
  }

  Future<Map<String, int>> getAttendanceSummaryForDate(DateTime date) async {
    final db = await database;
    final dateStr = _dateKey(date);

    try {
      final result = await db.rawQuery(
        '''
        SELECT status, COUNT(*) AS cnt
        FROM attendance
        WHERE date = ?
        GROUP BY status
      ''',
        [dateStr],
      );

      int present = 0;
      int absent = 0;

      for (final row in result) {
        final status = row['status'] as String?;
        final cnt = (row['cnt'] as int?) ?? 0;
        if (status == 'P') {
          present = cnt;
        } else if (status == 'A') {
          absent = cnt;
        }
      }

      return {'present': present, 'absent': absent};
    } catch (e) {
      print('getAttendanceSummaryForDate error: $e');
      return {'present': 0, 'absent': 0};
    }
  }

  // ---------- CLASS CRUD ----------

  Future<int> insertClass(ClassItem c) async {
    final db = await database;
    return await db.insert('classes', c.toMap());
  }

  Future<List<ClassItem>> getAllClasses() async {
    final db = await database;
    final maps = await db.query('classes', orderBy: 'name ASC');
    return maps.map((e) => ClassItem.fromMap(e)).toList();
  }

  Future<int> deleteClass(int id) async {
    final db = await database;
    return await db.delete('classes', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- STAFF CRUD ----------

  Future<List<Staff>> getStaff() async {
    final db = await database;
    final rows = await db.query('staff', orderBy: 'name ASC');
    return rows.map((m) => Staff.fromMap(m)).toList();
  }

  Future<int> insertStaff(Staff s) async {
    final db = await database;
    return await db.insert(
      'staff',
      s.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateStaff(Staff s) async {
    final db = await database;
    if (s.id == null) {
      throw ArgumentError('updateStaff called with null id');
    }
    return await db.update(
      'staff',
      s.toMap(),
      where: 'id = ?',
      whereArgs: [s.id],
    );
  }

  Future<int> deleteStaff(int id) async {
    final db = await database;
    return await db.delete('staff', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- SYNC HELPERS ----------

  Future<List<Student>> getPendingStudents() async {
    final db = await database;
    final res = await db.query(
      'students',
      where: 'sync_status = ?',
      whereArgs: [SyncStatus.pending],
    );
    return res.map((e) => Student.fromMap(e)).toList();
  }

  Future<void> markStudentSynced(int id, int serverId) async {
    final db = await database;
    await db.update(
      'students',
      {'sync_status': SyncStatus.synced, 'server_id': serverId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Staff>> getPendingStaff() async {
    final db = await database;
    final res = await db.query(
      'staff',
      where: 'sync_status = ?',
      whereArgs: [SyncStatus.pending],
    );
    return res.map((e) => Staff.fromMap(e)).toList();
  }

  Future<void> markStaffSynced(int id, int serverId) async {
    final db = await database;
    await db.update(
      'staff',
      {'sync_status': SyncStatus.synced, 'server_id': serverId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }



// ---------- FEE PAYMENTS HELPERS ----------

Future<int> insertFeePaymentRaw(
  FeePayment p,
  List<FeePaymentItem> items,
) async {
  final db = await database;

  return await db.transaction((txn) async {
    final paymentId = await txn.insert(
      'fee_payments',
      {
        'student_id': p.studentId,
        'total_amount': p.totalAmount,
        'date': p.date.toIso8601String(),
        'method': p.method,
        'notes': p.notes,
        'sync_status': SyncStatus.pending,
        'server_id': null,
      },
    );

    for (final it in items) {
      await txn.insert('fee_payment_items', {
        'payment_id': paymentId,
        'fee_head_id': it.feeHeadId,
        'amount': it.amount,
      });
    }

    return paymentId;
  });
}

Future<List<FeePayment>> getPendingFeePayments() async {
  final db = await database;
  final rows = await db.query(
    'fee_payments',
    where: 'sync_status = ?',
    whereArgs: [SyncStatus.pending],
  );
  return rows.map((m) => FeePayment.fromMap(m)).toList();
}

Future<List<FeePaymentItem>> getFeePaymentItems(int paymentId) async {
  final db = await database;
  final rows = await db.query(
    'fee_payment_items',
    where: 'payment_id = ?',
    whereArgs: [paymentId],
  );
  return rows.map((m) => FeePaymentItem.fromMap(m)).toList();
}

Future<void> markFeePaymentSynced(int localId, int serverId) async {
  final db = await database;
  await db.update(
    'fee_payments',
    {
      'sync_status': SyncStatus.synced,
      'server_id': serverId,
    },
    where: 'id = ?',
    whereArgs: [localId],
  );
}



}
