import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../model/model_booking.dart';

// jembatan flutter ke sqlite
class DatabaseHelper {
  // biar gak buat koneksi ke sql berkali2, ckup sekali aj di aplikasi
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  // dipakai di _createdb dibawah
  static const String tableBooking = 'bookings';

  // kalau db belum ada buat db dengan nama tiket.db
  Future<Database> get database async {
    if (_database != null)
      return _database!; //mana else {}? karena kalau kondisi if terpenuhi, fungsi langsung return. Jadi else tidak diperlukan.
    _database = await _initDB('tiket.db');
    return _database!;
  }

  // menggabungkan file tiket.db dengan folder di emulator/lokal
  Future<Database> _initDB(String fileName) async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, fileName);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // buat tabel sql
  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';

    await db.execute('''
    CREATE TABLE $tableBooking (
      id $idType,
      passengerName $textType,
      vehicleType $textType,
      origin $textType,
      destination $textType,
      travelDate $textType,
      seats $textType,
      price $intType,
      createdAt $textType,
      ticketClass $textType
    )
    ''');
  }

  Future<ModelBooking> createBooking(ModelBooking booking) async {
    final db = await instance.database;
    final id = await db.insert(tableBooking, booking.toMap());
    booking.id = id;
    return booking;
  }

  Future<List<ModelBooking>> getAllBookings() async {
    final db = await instance.database;
    final result = await db.query(tableBooking, orderBy: 'id DESC');
    return result.map((map) => ModelBooking.fromMap(map)).toList();
  }

  Future<int> updateBooking(ModelBooking booking) async {
    final db = await instance.database;
    return db.update(
      tableBooking,
      booking.toMap(),
      where: 'id = ?',
      whereArgs: [booking.id],
    );
  }

  Future<int> deleteBooking(int id) async {
    final db = await instance.database;
    return await db.delete(tableBooking, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<String>> getOccupiedSeats(
      String vehicleType, String travelDate) async {
    final db = await instance.database;
    final result = await db.query(
      tableBooking,
      where: 'vehicleType = ? AND travelDate = ?',
      whereArgs: [vehicleType, travelDate],
    );

    final List<String> occupied = [];
    for (var row in result) {
      final seats = row['seats'] as String;
      occupied.addAll(seats.split(',').where((s) => s.isNotEmpty));
    }
    return occupied;
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
