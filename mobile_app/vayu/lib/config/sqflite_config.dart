import 'package:latlong2/latlong.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';



const String databaseName = 'data.db';
const int databaseVersion = 1;

const String tableUser = 'user';

String tableLocation = 'location';
const String columnLocationId = 'id';
const String columnLatitude = 'latitude';
const String columnLongitude = 'longitude';
const String columnAltitude = 'altitude';
const String columnPM = 'pm2.5';
const String columnHumidity = 'Humidity';
const String columnTemp = 'Temperature';
const String columnSync = 'sync';

//

class UserData {
  double latitude;
  double longitude;
  double altitude;
  double pm;
  double humidity;
  double tempInCelsius;
  bool syncVal;

  UserData(
      {required this.latitude,
      required this.longitude,
      required this.altitude,
      required this.pm,
      required this.humidity,
      required this.tempInCelsius,
      this.syncVal = false});

  Map<String, dynamic> toMap() {
    return {
      columnLatitude: latitude,
      columnLongitude: longitude,
      columnAltitude: altitude,
      columnPM: pm,
      columnHumidity: humidity,
      columnTemp: tempInCelsius,
    };
  }

  UserData.fromMap(Map<String, dynamic> map)
      : latitude = map[columnLatitude],
        longitude = map[columnLongitude],
        altitude = map[columnAltitude],
        pm = map[columnPM],
        humidity = map[columnHumidity],
        tempInCelsius = map[columnTemp],
        syncVal = map[columnSync];
}

class UserProvider {
  Database? db;

 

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
            $columnLongitude REAL,
            $columnAltitude REAL,
            $columnPM REAL,
            $columnHumidity REAL,
            $columnTemp REAL,
            $columnSync REAL,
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
