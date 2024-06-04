import 'package:flutter/material.dart';
import 'package:vayu/widgets/profileMenuWidget.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    final username = 'yubraj Adhikari';
    final userEmail = 'adk@gmail.com';
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.only(left: 10, right: 10),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                const SizedBox(
                  height: 10,
                ),
                const SizedBox(
                  height: 20,
                ),
                SizedBox(
                  height: size.height * 0.2,
                  child: ClipRRect(
                      borderRadius: BorderRadius.circular(size.width * 0.92),
                      child: Image.asset('assets/images/profile.jpg')),
                ),
                Text(
                  username,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(userEmail),
                const SizedBox(
                  height: 20,
                ),
                SizedBox(
                    width: 130,
                    child: ElevatedButton(
                        onPressed: () => {},
                        child: Text(
                          'Edit Profile',
                          style: TextStyle(color: Colors.white),
                        ))),
                const SizedBox(
                  height: 50,
                ),
                ProfileMenuWidget(
                    title: 'Add Route',
                    icon: Icons.add_location_rounded,
                    onPress: () {
                      Navigator.pushNamed(context, '/route_screen');
                    }),
                ProfileMenuWidget(
                    title: 'Edit Profile', icon: Icons.edit, onPress: () {}),
                ProfileMenuWidget(
                    title: 'Change Password',
                    icon: Icons.password,
                    onPress: () {}),
                ProfileMenuWidget(
                    title: 'Settings', icon: Icons.settings, onPress: () {}),
                ProfileMenuWidget(
                  title: 'Logout',
                  icon: Icons.logout,
                  onPress: () {},
                  textColor: Colors.red,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
