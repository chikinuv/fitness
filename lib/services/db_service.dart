import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/workout.dart';

/// Persistencia local con SQLite.
class DbService {
  DbService._();
  static final DbService instance = DbService._();
  Database? _db;

  Future<Database> get _database async {
    _db ??= await openDatabase(
      join(await getDatabasesPath(), 'fitness.db'),
      version: 1,
      onCreate: (db, _) => db.execute(
        'CREATE TABLE workouts('
            'id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'date INTEGER, duration INTEGER, steps INTEGER, '
            'distance REAL, route TEXT)',
      ),
    );
    return _db!;
  }

  Future<void> insert(Workout w) async =>
      (await _database).insert('workouts', w.toMap());

  Future<List<Workout>> getAll() async {
    final rows = await (await _database).query('workouts', orderBy: 'date DESC');
    return rows.map(Workout.fromMap).toList();
  }

  Future<void> delete(int id) async =>
      (await _database).delete('workouts', where: 'id = ?', whereArgs: [id]);
}
