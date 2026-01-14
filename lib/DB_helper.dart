import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  DbHelper._();

  static String Table_Name = 'Flash_Card';
  static String Column_S_NO = 'S_NO';
  static String Column_Question = 'Question';
  static String Column_Answer = 'Answer';

  static final DbHelper getInstance = DbHelper._();

  Database? mydatabase;

  Future<Database> getDB() async {
    if (mydatabase != null) {
      return mydatabase!;
    } else {
      mydatabase = await openDB();
      return mydatabase!;
    }
  }

  Future<Database> openDB() async {
    Directory dir = await getApplicationDocumentsDirectory();
    String path = join(dir.path, 'FlashCardDB.db');

    return await openDatabase(
      path,
      onCreate: (db, version) {
        db.execute('''
          CREATE TABLE $Table_Name (
            $Column_S_NO INTEGER PRIMARY KEY AUTOINCREMENT,
            $Column_Question TEXT NOT NULL,
            $Column_Answer TEXT NOT NULL
          )
        ''');
      },
      version: 1,
    );
  }

  Future<bool> insertDB({required String ques, required String ans}) async {
    var db = await getDB();

    int effected = await db.insert(Table_Name, {
      Column_Question: ques,
      Column_Answer: ans,
    });
    return effected > 0;
  }

  Future<List<Map<String, dynamic>>> getAllRecords() async {
    var db = await getDB();
    return await db.query(Table_Name, orderBy: '$Column_S_NO ASC');
  }

  Future<bool> updateRecord({
    required int sNo,
    required String newQuestion,
    required String newAnswer,
  }) async {
    var db = await getDB();
    int effected = await db.update(
      Table_Name,
      {Column_Question: newQuestion, Column_Answer: newAnswer},
      where: '$Column_S_NO = ?',
      whereArgs: [sNo],
    );
    return effected > 0;
  }

  Future<bool> deleteRecord(int sNo) async {
    var db = await getDB();
    int effected = await db.delete(
      Table_Name,
      where: '$Column_S_NO = ?',
      whereArgs: [sNo],
    );
    return effected > 0;
  }
}
