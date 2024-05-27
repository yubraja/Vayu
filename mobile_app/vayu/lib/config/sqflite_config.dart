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
  double pm;
  double humidity;
  double tempInCelsius;
  bool syncVal;
  DateTime time;

  UserData({
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.pm,
    required this.humidity,
    required this.tempInCelsius,
    required this.time, // Remove default value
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
      columnTime: time.toIso8601String(), // Convert DateTime to string
    };
  }

  UserData.fromMap(Map<String, dynamic> map)
      : latitude = map[columnLatitude],
        longitude = map[columnLongitude],
        altitude = map[columnAltitude],
        pm = map[columnPM],
        humidity = map[columnHumidity],
        tempInCelsius = map[columnTemp],
        syncVal = map[columnSync] ?? false,
        time = DateTime.parse(map[columnTime]); // Parse string back to DateTime
}

class UserProvider {
  static Future<void> _createTable(Database db) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS $tableLocation (
      $columnLocationId INTEGER PRIMARY KEY AUTOINCREMENT,
      $columnLatitude REAL,
      $columnLongitude REAL,
      $columnAltitude REAL,
      $columnPM REAL,
      $columnHumidity REAL,
      $columnTemp REAL,
      $columnSync INTEGER,
      $columnTime TEXT
    )
  ''');
  }

  static Future<void> writeTable(UserData user) async {
    var databasesPath = await getDatabasesPath();
    String path = join(databasesPath, databaseName);

    Database db = await openDatabase(path, version: databaseVersion);
    await _createTable(db); // Ensure table exists

    await db.insert(tableLocation, user.toMap());
  }

  static Future<List<UserData>> readTable() async {
    List<UserData> users = [];

    var databasesPath = await getDatabasesPath();
    String path = join(databasesPath, databaseName);

    Database db = await openDatabase(path, version: databaseVersion);
    await _createTable(db); // Ensure table exists

    List<Map<String, Object?>> records = await db.query(tableLocation);

    for (var record in records) {
      UserData user = UserData.fromMap(record);
      users.add(user);
    }

    return users;
  }

  static Future<void> deleteTable() async {
    var databasesPath = await getDatabasesPath();
    String path = join(databasesPath, databaseName);

    Database db = await openDatabase(path, version: databaseVersion);

    await db.delete(tableLocation);
  }
}
