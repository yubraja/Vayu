import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class LocationSearchDelegate extends SearchDelegate {
  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults(context);
  }

  Widget _buildSearchResults(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _searchLocation(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox();
        } else if (snapshot.hasError) {
          return Center(child: Text('Error while searching'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No locations found'));
        }

        final locations = snapshot.data!;

        return ListView.builder(
          itemCount: locations.length,
          itemBuilder: (context, index) {
            final location = locations[index];

            return ListTile(
              minTileHeight: 80,
              title: Text(location['display_name']),
              onTap: () {
                close(context, {
                  'location': LatLng(location['lat'], location['lon']),
                  'address': location['display_name'],
                });
              },
            );
          },
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _searchLocation(String query) async {
    final response = await http.get(
      Uri.parse(
        'https://us1.locationiq.com/v1/search?key=pk.401f3b8f8cbf8ef0d0e3ac0e9f841ec8&q=$query&format=json',
      ),
    );

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      List<Map<String, dynamic>> locations = data.map((item) {
        return {
          'display_name': item['display_name'],
          'lat': double.parse(item['lat']),
          'lon': double.parse(item['lon']),
        };
      }).toList();
      return locations;
    } else {
      throw Exception('Failed to load locations');
    }
  }
}
