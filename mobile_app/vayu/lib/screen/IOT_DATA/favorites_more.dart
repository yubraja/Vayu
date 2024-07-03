import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/models/favorite_locations.dart';
import 'package:vayu/screen/IOT_DATA/components/functions.dart';
import 'package:vayu/services/sensors_data.dart';
import 'package:vayu/services/tokenStorage.dart';
import 'package:vayu/utils/customToast.dart';

class FavoritesMore extends StatefulWidget {
  const FavoritesMore({Key? key}) : super(key: key);

  @override
  _FavoritesMoreState createState() => _FavoritesMoreState();
}

class _FavoritesMoreState extends State<FavoritesMore> {
  List<FavoriteLocations> favoriteLocations = [];

  @override
  void initState() {
    super.initState();
    _loadFavoriteLocations();
  }

  Future<void> _loadFavoriteLocations() async {
    List<FavoriteLocations>  value = await TokenStorage.getFavoriteLocations();
    if (value != []) {
      setState(() {
        favoriteLocations = value;
      });
    }
  }

  Future<void> _deleteFavoriteLocation(FavoriteLocations fav) async {
    bool result = await TokenStorage.deleteFavoriteLocation(fav);
    if (result) {
      setState(() {
        favoriteLocations
            .removeWhere((element) => element.locationName == fav.locationName && element.lat == fav.lat && element.lng == fav.lng);
      });
      CustomToast.showSuccessMsg('Successfully deleted favorite location');
    } else {
      CustomToast.showErrorMsg('Failed to delete favorite location');
    }
  }

  Future<Map<String, dynamic>> fetchSensorDataForLocation(
      FavoriteLocations location) async {
    return await SensorDataFetcher()
        .fetchDataValuesWithinRadius(location.lat, location.lng,0.1);
  }

  void _showDeleteConfirmationDialog(
      BuildContext context, FavoriteLocations fav) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Delete Confirmation'),
          content: Text(
              'Are you sure you want to delete ${fav.locationName} from Favorite Locations?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Dismiss the dialog
              },
              child: Text('No'),
            ),
            TextButton(
              onPressed: () {
                _deleteFavoriteLocation(fav).then((_) {
                  Navigator.of(context).pop(); // Dismiss the dialog
                });
              },
              child: Text('Yes'),
            ),
          ],
        );
      },
    );
  }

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
        ),
      ),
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
                            childAspectRatio: 3 /
                                2, // Adjust the aspect ratio to make items smaller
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
                                  return Stack(
                                    children: [
                                      cardContainer(
                                        location.locationName,
                                        sensorData['pressure'],
                                      ),
                                      Positioned(
                                        right: -10,
                                        top: -15,
                                        child: IconButton(
                                          icon: const Icon(
                                            Icons.cancel_outlined,
                                            color: Colors.white,
                                          ),
                                          onPressed: () {
                                            _showDeleteConfirmationDialog(
                                                context, location);
                                          },
                                        ),
                                      ),
                                    ],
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
}
