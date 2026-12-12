import 'package:flutter/material.dart';
import 'package:vayu/core/theme/app_colors.dart';
import 'package:vayu/core/models/favorite_location.dart';
import 'package:vayu/features/air_quality/presentation/widgets/reading_tiles.dart';
import 'package:vayu/features/air_quality/data/sensor_repository.dart';
import 'package:vayu/core/storage/secure_storage.dart';
import 'package:vayu/shared/widgets/app_toast.dart';
import 'package:vayu/shared/utils/geo_utils.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  _FavoritesScreenState createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  Future<List<Map<String, dynamic>>>? _favoriteLocationsFuture;

  @override
  void initState() {
    super.initState();
    _favoriteLocationsFuture = _loadFavoriteLocationsWithSensorData();
  }

  Future<List<Map<String, dynamic>>>
      _loadFavoriteLocationsWithSensorData() async {
    List<FavoriteLocations> favoriteLocations =
        await TokenStorage.getFavoriteLocations();

    List<Map<String, dynamic>> favoriteLocationsWithSensorData = [];
    for (var loc in favoriteLocations) {
      Map<String, dynamic> sensorData = await SensorDataFetcher()
          .fetchDataValuesWithinRadius(loc.lat, loc.lng, 100);
      favoriteLocationsWithSensorData.add({
        'location': loc,
        'sensorData': sensorData,
      });
    }
    return favoriteLocationsWithSensorData;
  }

  Future<void> _deleteFavoriteLocation(FavoriteLocations fav) async {
    bool result = await TokenStorage.deleteFavoriteLocation(fav);
    if (result) {
      setState(() {
        _favoriteLocationsFuture = _loadFavoriteLocationsWithSensorData();
      });
      CustomToast.showSuccessMsg('Successfully deleted favorite location');
    } else {
      CustomToast.showErrorMsg('Failed to delete favorite location');
    }
  }

  void _showDeleteConfirmationDialog(
      BuildContext context, FavoriteLocations fav) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Confirmation'),
          content: Text(
              'Are you sure you want to delete ${fav.locationName} from Favorite Locations?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Dismiss the dialog
              },
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () {
                _deleteFavoriteLocation(fav).then((_) {
                  Navigator.of(context).pop(); // Dismiss the dialog
                });
              },
              child: const Text('Yes'),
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
        title: const Text('Favorites'),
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
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _favoriteLocationsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Align(
                      alignment: Alignment.topCenter,
                      child: buildShimmerLoader(8));
                } else if (snapshot.hasError) {
                  return const Center(child: Text('Error'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text(
                      'No favorite locations',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                } else {
                  var favoriteLocationsWithSensorData = snapshot.data!;
                  return ListView(
                    children: [
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: favoriteLocationsWithSensorData.length,
                        itemBuilder: (context, index) {
                          final locationWithSensorData =
                              favoriteLocationsWithSensorData[index];
                          final location = locationWithSensorData['location']
                              as FavoriteLocations;
                          final sensorData =
                              locationWithSensorData['sensorData']
                                  as Map<String, dynamic>;
                          return Stack(
                            children: [
                              SizedBox(
                                child: cardContainer(
                                  location.locationName,
                                  sensorData['pmvalue'],
                                  sensorData['temperature'],
                                  sensorData['humidity'],
                                ),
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
                        },
                      ),
                    ],
                  );
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
