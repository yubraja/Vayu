import 'package:flutter/material.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/models/favorite_locations.dart';
import 'package:vayu/screen/IOT_DATA/components/functions.dart';
import 'package:vayu/services/sensors_data.dart';

class FavoriteContainer extends StatefulWidget {
  FavoriteContainer({super.key, required this.favoriteLocations});

  late List<FavoriteLocations> favoriteLocations;

  @override
  State<FavoriteContainer> createState() => _FavoriteContainerState();
}

class _FavoriteContainerState extends State<FavoriteContainer> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Favorite',
                  style: Theme.of(context).primaryTextTheme.titleSmall),
              Container(
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 223, 239, 223),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: greenColor),
                ),
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/favorites_more'),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(
                        '  See All ',
                        style: TextStyle(color: greenColor, fontSize: 15),
                      ),
                      Icon(Icons.arrow_right_alt_outlined,
                          color: greenColor, size: 22),
                    ],
                  ),
                ),
              )
            ],
          ),
          widget.favoriteLocations.isEmpty
              ? Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 120),
                  child: Text(
                    'No favorite locations',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
              : GridView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: widget.favoriteLocations.length > 4
                      ? 4
                      : widget.favoriteLocations.length,
                  itemBuilder: (context, index) {
                    final location = widget.favoriteLocations[index];
                    return FutureBuilder(
                      future: fetchSensorDataForLocation(location),
                      builder: (ctx, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Center(child: CircularProgressIndicator());
                        } else if (snapshot.hasError) {
                          return Center(child: Text('Error loading data'));
                        } else if (snapshot.hasData) {
                          final sensorData =
                              snapshot.data as Map<String, dynamic>;
                          if (sensorData.isEmpty) {
                            return Center(child: Text('No data available'));
                          }
                          return cardContainer(
                              location.locationName,
                              sensorData['pressure'],
                              sensorData['temperature'],
                              sensorData['humidity']);
                        } else {
                          return Center(child: Text('No data available'));
                        }
                      },
                    );
                  },
                ),
        ],
      ),
    );
  }
}

Future<Map<String, dynamic>> fetchSensorDataForLocation(
    FavoriteLocations location) async {
  try {
    // Fetch sensor data for the location using its latitude and longitude

    print('Favorite Locaitons');

    print(location.lat);
    print(location.lng);

    SensorDataFetcher _sensorDataFetcher = SensorDataFetcher();
    Map<String, dynamic> sensorData = await _sensorDataFetcher
        .fetchDataValuesWithinRadius(location.lat, location.lng, 0.1);
    print(sensorData);

    if (sensorData.isEmpty) {
      throw Exception('No data available');
    }

    return sensorData;
  } catch (e) {
    print('Error fetching sensor data for ${location.locationName}: $e');
    throw e; // Propagate the error for handling
  }
}
