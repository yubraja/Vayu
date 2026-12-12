import 'package:flutter/material.dart';
import 'package:vayu/core/theme/app_colors.dart';
import 'package:vayu/core/models/favorite_location.dart';
import 'package:vayu/features/air_quality/presentation/widgets/reading_tiles.dart';
import 'package:vayu/features/air_quality/data/sensor_repository.dart';
import 'package:vayu/shared/utils/geo_utils.dart';

class FavoriteContainer extends StatefulWidget {
  const FavoriteContainer({super.key, required this.favoriteLocations});

  final List<FavoriteLocations> favoriteLocations;

  @override
  State<FavoriteContainer> createState() => _FavoriteContainerState();
}

class _FavoriteContainerState extends State<FavoriteContainer> {
  List<Map<String, dynamic>> _sensorDataList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSensorDataForAllLocations();
  }

  Future<void> _fetchSensorDataForAllLocations() async {
    List<Map<String, dynamic>> data = [];

    for (var location in widget.favoriteLocations) {
      try {
        Map<String, dynamic> sensorData = await SensorDataFetcher()
            .fetchDataValuesWithinRadius(location.lat, location.lng, 100);
        if (sensorData.isNotEmpty) {
          data.add(sensorData);
        } else {
          // Add placeholder data when sensorData is empty
          data.add({'yubs': 'yubs'});
        }
      } catch (e) {
        print('Error fetching sensor data for ${location.locationName}: $e');
        // Add placeholder data on error
        data.add({'yubs': 'yubs'});
      }
    }

    setState(() {
      _sensorDataList = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 8,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Favorite',
                  style: Theme.of(context).primaryTextTheme.titleSmall),
              Container(
                decoration: BoxDecoration(
                  color: kPrimaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: kPrimaryColor),
                ),
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/favorites_more'),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(
                        '  See All ',
                        style: TextStyle(color: kPrimaryColor, fontSize: 15),
                      ),
                      Icon(Icons.arrow_right_alt_outlined,
                          color: kPrimaryColor, size: 22),
                    ],
                  ),
                ),
              )
            ],
          ),
          _isLoading
              ? SizedBox(
                  height: 350, child: Center(child: buildShimmerLoader(4)))
              : _sensorDataList.isEmpty ||
                      _sensorDataList.any((data) => data.containsKey('yubs'))
                  ? SizedBox(
                      height: 200,
                      child: Center(
                        child: Text('Empty Favorites'),
                      ),
                    )
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: _sensorDataList.length > 4
                          ? 4
                          : _sensorDataList.length,
                      itemBuilder: (context, index) {
                        final sensorData = _sensorDataList[index];
                        if (sensorData.containsKey('yubs')) {
                          return SizedBox.shrink(); // Placeholder widget
                        }
                        return cardContainer(
                          widget.favoriteLocations[index].locationName,
                          sensorData['pmvalue'] ?? 0.0,
                          sensorData['temperature'] ?? 0.0,
                          sensorData['humidity'] ?? 0.0,
                        );
                      },
                    ),
          SizedBox(
            height: 20,
          )
        ],
      ),
    );
  }
}
