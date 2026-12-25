import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:vocab_trainer_app/models/term.dart';
import 'package:vocab_trainer_app/models/term_set.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  Database? _db;

  factory DBHelper() {
    return _instance;
  }

  DBHelper._internal();

  Future<void> initialize() async {
    String initPath = await getDatabasesPath();
    _db = await openDatabase(
      join(initPath, 'terms.db'),
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE Term('
          'id INTEGER PRIMARY KEY, '
          'termItem TEXT, '
          'termLanguage TEXT, '
          'definitionItem TEXT, '
          'definitionLanguage TEXT, '
          'created INTEGER, '
          'lastChecked INTEGER, '
          'scheduleIndex INTEGER, '
          'successfulAttempts INTEGER, '
          'failedAttempts INTEGER'
          ')',
        );
        await _createSetTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createSetTables(db);
        }
      },
    );
  }

  Future<void> _createSetTables(Database db) async {
    await db.execute(
      'CREATE TABLE IF NOT EXISTS TermSet('
      'id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'name TEXT UNIQUE NOT NULL'
      ')',
    );
    await db.execute(
      'CREATE TABLE IF NOT EXISTS TermSetLink('
      'termId INTEGER NOT NULL, '
      'setId INTEGER NOT NULL, '
      'PRIMARY KEY (termId, setId), '
      'FOREIGN KEY (termId) REFERENCES Term(id) ON DELETE CASCADE, '
      'FOREIGN KEY (setId) REFERENCES TermSet(id) ON DELETE CASCADE'
      ')',
    );
  }

  Future<void> insertNewTerms(List<Term> newTerms) async {
    for (Term term in newTerms) {
      await _db!.transaction((txn) async {
        int idInDB = await txn.insert("Term", term.toMap());
        term.id = idInDB;
        for (final setId in term.setIds) {
          await txn.insert(
            "TermSetLink",
            {"termId": idInDB, "setId": setId},
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      });
    }
  }

  Future<List<Term>> getAllTerms() async {
    final rows = await _db!.rawQuery('SELECT * FROM Term');
    final linksByTerm = await getAllTermSetLinks();
    return rows.map((item) {
      final term = Term.fromQueryResult(item);
      term.setIds = linksByTerm[term.id] ?? {};
      return term;
    }).toList();
  }

  Future<Map<int, Set<int>>> getAllTermSetLinks() async {
    final rows = await _db!.rawQuery('SELECT termId, setId FROM TermSetLink');
    final Map<int, Set<int>> result = {};
    for (final row in rows) {
      final termId = row['termId'] as int;
      final setId = row['setId'] as int;
      result.putIfAbsent(termId, () => <int>{}).add(setId);
    }
    return result;
  }

  Future<List<TermSet>> getAllSets() async {
    final rows =
        await _db!.rawQuery('SELECT id, name FROM TermSet ORDER BY name COLLATE NOCASE');
    return rows.map(TermSet.fromQueryResult).toList();
  }

  Future<TermSet> insertSet(String name) async {
    final trimmed = name.trim();
    final existing = await _db!.query(
      'TermSet',
      where: 'LOWER(name) = LOWER(?)',
      whereArgs: [trimmed],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      return TermSet.fromQueryResult(existing.first);
    }
    final id = await _db!.insert('TermSet', {'name': trimmed});
    return TermSet(id: id, name: trimmed);
  }

  Future<bool> renameSet(int setId, String newName) async {
    final affected = await _db!.update(
      'TermSet',
      {'name': newName.trim()},
      where: 'id = ?',
      whereArgs: [setId],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return affected > 0;
  }

  Future<bool> deleteSet(int setId) async {
    final affected = await _db!.delete(
      'TermSet',
      where: 'id = ?',
      whereArgs: [setId],
    );
    return affected > 0;
  }

  Future<void> setLinksForTerm(int termId, Iterable<int> setIds) async {
    await _db!.transaction((txn) async {
      await txn.delete(
        'TermSetLink',
        where: 'termId = ?',
        whereArgs: [termId],
      );
      for (final setId in setIds) {
        await txn.insert(
          'TermSetLink',
          {'termId': termId, 'setId': setId},
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });
  }

  Future<bool> updateTerm(Term updatedTerm) async {
    Map<String, Object> values = updatedTerm.toMap();
    int affected = await _db!.rawUpdate(
      'UPDATE Term SET termItem = ?, termLanguage = ?, definitionItem = ?, definitionLanguage = ?, created = ?, lastChecked = ?, scheduleIndex = ?, successfulAttempts = ?, failedAttempts = ? WHERE id = ${updatedTerm.id}',
      [
        values["termItem"],
        values["termLanguage"],
        values["definitionItem"],
        values["definitionLanguage"],
        values["created"],
        values["lastChecked"],
        values["scheduleIndex"],
        values["successfulAttempts"],
        values["failedAttempts"]
      ],
    );
    return affected > 0;
  }

  Future<bool> resetWait(Term term) async {
    int affected = await _db!
        .rawUpdate('UPDATE Term SET scheduleIndex = 0 WHERE id = ${term.id}');
    return affected > 0;
  }

  Future<bool> resetAllWaits() async {
    int affected = await _db!.rawUpdate('UPDATE Term SET scheduleIndex = 0');
    return affected > 0;
  }

  Future<bool> deleteTerm(Term toDelete) async {
    int affected =
        await _db!.rawDelete('DELETE FROM Term WHERE id = ${toDelete.id}');
    return affected > 0;
  }

  Future<bool> deleteAllTerms() async {
    int affected = await _db!.rawDelete('DELETE FROM Term');
    return affected > 0;
  }

  Future<int> getNextId() async {
    List<Map<String, Object?>> items =
        await _db!.rawQuery('SELECT id FROM Term ORDER BY id DESC LIMIT 1');
    return items.isNotEmpty ? (items[0]["id"] as int) + 1 : 0;
  }
}
