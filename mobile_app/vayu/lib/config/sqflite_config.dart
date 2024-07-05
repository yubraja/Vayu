import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:latlong2/latlong.dart';

const String databaseName = 'data.db';
const int databaseVersion = 1;

const String tableLocation = 'location';
const String columnLocationId = 'id';
const String columnLatitude = 'latitude';
const String columnLongitude = 'longitude';
const String columnAltitude = 'altitude';
const String columnPM = 'pm';
const String columnHumidity = 'Humidity';
const String columnTemp = 'Temperature';
const String columnSync = 'sync';
const String columnTime = 'time';

class UserData {
  double latitude;
  double longitude;
  double altitude;
  String pm;
  String humidity;
  String tempInCelsius;
  bool syncVal;
  DateTime time;

  UserData({
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.pm,
    required this.humidity,
    required this.tempInCelsius,
    required this.time,
    this.syncVal = false,
  });

  Map<String, dynamic> toMap() {
    return {
      columnLatitude: latitude,
      columnLongitude: longitude,
      columnAltitude: altitude,
      columnPM: pm,
      columnHumidity: humidity,
      columnTemp: tempInCelsius,
      columnTime: time.toIso8601String(),
    };
  }

  static UserData fromMap(Map<String, dynamic> map) {
    return UserData(
      latitude: map[columnLatitude],
      longitude: map[columnLongitude],
      altitude: map[columnAltitude],
      pm: map[columnPM],
      humidity: map[columnHumidity],
      tempInCelsius: map[columnTemp],
      time: DateTime.parse(map[columnTime]),
    );
  }
}

class DataProvider {
  static Database? _database;

  static Future<void> initializeDatabase() async {
    _database = await openDatabase(
      join(await getDatabasesPath(), databaseName),
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE $tableLocation('
          '$columnLocationId INTEGER PRIMARY KEY AUTOINCREMENT, '
          '$columnLatitude REAL, '
          '$columnLongitude REAL, '
          '$columnAltitude REAL, '
          '$columnPM TEXT, '
          '$columnHumidity TEXT, '
          '$columnTemp TEXT, '
          '$columnSync INTEGER DEFAULT 0, '
          '$columnTime TEXT)',
        );
      },
      version: databaseVersion,
    );
  }

  static Future<void> writeTable(UserData userData) async {
    await _database!.insert(
      tableLocation,
      userData.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<UserData>> readTable() async {
    final List<Map<String, dynamic>> maps =
        await _database!.query(tableLocation);

    return List.generate(maps.length, (i) {
      return UserData.fromMap(maps[i]);
    });
  }

  static Future<void> deleteData(UserData data) async {
    await _database!.delete(
      tableLocation,
      where:
          "$columnLatitude = ? AND $columnLongitude = ? AND $columnPM = ? AND $columnHumidity = ? AND $columnTemp = ?",
      whereArgs: [
        data.latitude,
        data.longitude,
        data.pm,
        data.humidity,
        data.tempInCelsius
      ],
    );
  }
}
