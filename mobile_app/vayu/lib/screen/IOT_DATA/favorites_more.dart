import 'package:flutter/material.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/models/favorite_locations.dart';
import 'package:vayu/screen/IOT_DATA/components/functions.dart';
import 'package:vayu/services/sensors_data.dart';

class FavoritesMore extends StatelessWidget {
  const FavoritesMore({super.key, required this.favoriteLocations});

  final List<FavoriteLocations> favoriteLocations;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text('Favorites'),
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: kPrimaryColor,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
          )),
      body: Center(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Colors.grey,
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: favoriteLocations.isEmpty
                ? Center(
                    child: Text(
                      'No favorite locations',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                          itemCount: favoriteLocations.length,
                          itemBuilder: (context, index) {
                            final location = favoriteLocations[index];
                            return FutureBuilder(
                              future: fetchSensorDataForLocation(location),
                              builder: (ctx, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Center(
                                    child: CircularProgressIndicator(),
                                  );
                                } else if (snapshot.hasError) {
                                  return Center(
                                    child: Text('Error'),
                                  );
                                } else if (snapshot.hasData) {
                                  final sensorData = snapshot.data!;
                                  return cardContainer(
                                    location.locationName,
                                    sensorData['pressure'],
                                  );
                                } else {
                                  return Center(child: Text('No data'));
                                }
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> fetchSensorDataForLocation(
      FavoriteLocations location) async {
    return await SensorDataFetcher()
        .fetchDataValuesWithinRadius(location.lat, location.lng);
  }
}



