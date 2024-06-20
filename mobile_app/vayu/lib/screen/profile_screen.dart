import 'package:flutter/material.dart';
import 'package:vayu/models/user.dart';
import 'package:vayu/services/data_load.dart';
import 'package:vayu/services/tokenStorage.dart';
import 'package:vayu/widgets/profileMenuWidget.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<User?> getUser() async {
    return await TokenStorage.getUser()??await DataLoad().fetchUser();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.only(left: 10, right: 10),
          child: SizedBox(
            width: double.infinity,
            child: FutureBuilder<User?>(
              future: getUser(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return const Center(child: Text('Error fetching user data'));
                } else if (!snapshot.hasData || snapshot.data == null) {
                  return const Center(child: Text('No user data available'));
                }

                final user = snapshot.data!;
                final firstName = user.firstName ?? 'Unknown User';
                final lastName = user.lastName ?? '';
                final userEmail = user.email ?? 'Unknown Email';

                return Column(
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
                        child: Image.asset('assets/images/profile.jpg'),
                      ),
                    ),
                    Text(
                      firstName + ' ' + lastName,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Text(userEmail),
                    const SizedBox(
                      height: 20,
                    ),
                    SizedBox(
                      width: 180,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () =>
                            {Navigator.pushNamed(context, '/edit_profile')},
                        child: const Text(
                          'Edit Profile',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 30,
                    ),
                    ProfileMenuWidget(
                      title: 'Edit Profile',
                      icon: Icons.edit,
                      onPress: () {
                        Navigator.pushNamed(context, '/edit_profile');
                      },
                    ),
                    ProfileMenuWidget(
                      title: 'Add Route',
                      icon: Icons.add_location_rounded,
                      onPress: () {
                        Navigator.pushNamed(context, '/route_screen');
                      },
                    ),
                    ProfileMenuWidget(
                      title: 'Change Password',
                      icon: Icons.password,
                      onPress: () {
                        Navigator.pushNamed(context, '/change_password');
                      },
                    ),
                    ProfileMenuWidget(
                      title: 'Settings',
                      icon: Icons.settings,
                      onPress: () {},
                    ),
                    ProfileMenuWidget(
                      title: 'Logout',
                      icon: Icons.logout,
                      onPress: () {},
                      textColor: Colors.red,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
