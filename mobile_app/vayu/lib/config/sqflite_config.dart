import 'package:latlong2/latlong.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

const String databaseName = 'location.db';
const int databaseVersion = 1;

const String tableUser = 'user';

String tableLocation = 'location';
const String columnLocationId = 'id';
const String columnLatitude = 'latitude';
const String columnLongitude = 'longitude';

class UserData {
  double latitude;
  double longitude;
  UserData({required this.latitude, required this.longitude});

  Map<String, dynamic> toMap() {
    return {
      columnLatitude: latitude,
      columnLongitude: longitude,
    };
  }

  UserData.fromMap(Map<String, dynamic> map)
      : latitude = map[columnLatitude],
        longitude = map[columnLongitude];
}

class UserProvider {
  Database? db;

  static void createTable() async {
    var databasesPath = await getDatabasesPath();
    String path = join(databasesPath, databaseName);
    // databasesPath + databaseName;

    Database db = await openDatabase(path, version: databaseVersion,
        onCreate: (Database db, int version) async {
      await db.execute('''
          CREATE TABLE $tableLocation (
            $columnLocationId INTEGER PRIMARY KEY autoincrement,
            $columnLatitude REAL,
            $columnLongitude REAL
          )
          ''');
    });

    print(db);
  }

  static void writeTable(UserData user) async {
    var databasesPath = await getDatabasesPath();
    String path = join(databasesPath, databaseName);
    // databasesPath + databaseName;

    Database db = await openDatabase(path, version: databaseVersion,
        onCreate: (Database db, int version) async {
      await db.execute('''
          CREATE TABLE $tableLocation (
            $columnLocationId INTEGER PRIMARY KEY autoincrement,
            $columnLatitude REAL,
            $columnLongitude REAL
          )
          ''');
    });

    await db.insert(tableLocation, user.toMap());
  }

  static Future<List<LatLng>> readTable() async {
    List<UserData> users = [];
    List<LatLng> location = [];

    var databasesPath = await getDatabasesPath();
    String path = join(databasesPath, databaseName);

    Database db = await openDatabase(path, version: databaseVersion);

    List<Map<String, Object?>> records = await db.query(tableLocation);

    records.forEach((record) {
      UserData user = UserData.fromMap(record);
      users.add(user);
    });

    users.forEach((user) {
      location.add(LatLng(user.latitude, user.longitude));
    });

    return location;
  }

  static void deleteTable() async {
    var databasesPath = await getDatabasesPath();
    String path = join(databasesPath, databaseName);

    Database db = await openDatabase(path, version: databaseVersion);

    await db.delete(tableLocation);
  }
}
