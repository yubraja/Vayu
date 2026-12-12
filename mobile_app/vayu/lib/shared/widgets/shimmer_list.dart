import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';


class ShimmerList extends StatelessWidget {
  const ShimmerList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 6, // Number of shimmer placeholders
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Shimmer.fromColors(
            baseColor: const Color.fromARGB(255, 242, 241, 241),
            highlightColor: Colors.grey[100]!,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white, // Ensure background color is white
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                leading: CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.grey[300],
                ),
                title: Container(
                  height: 20,
                  color: Colors.grey[300],
                ),
                subtitle: Container(
                  height: 14,
                  color: Colors.grey[300],
                  margin: const EdgeInsets.only(top: 5),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey[300],
                  size: 17,
                ),
              ),
            ),
          ),
        );
      },
    );
  
  }
}