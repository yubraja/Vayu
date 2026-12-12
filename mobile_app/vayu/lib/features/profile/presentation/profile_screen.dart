import 'package:flutter/material.dart';
import 'package:vayu/core/models/user.dart';
import 'package:vayu/features/auth/data/user_repository.dart';
import 'package:vayu/core/storage/secure_storage.dart';
import 'package:vayu/features/profile/presentation/widgets/profile_menu.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with RouteAware {
  late Future<User?> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = getUser();
  }

  Future<User?> getUser() async {
    return await TokenStorage.getUser() ?? await DataLoad().fetchUser(context);
  }

  @override
  void didPopNext() {
    // Refresh user data when coming back from another screen
    if (mounted) {
      setState(() {
        _userFuture = getUser();
      });
    }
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
              future: _userFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return const Center(child: Text('Error fetching user data'));
                } else if (!snapshot.hasData || snapshot.data == null) {
                  return const Center(child: Text('No user data available'));
                }

                final user = snapshot.data!;
                final firstName = user.firstName ;
                final lastName = user.lastName ;
                final userEmail = user.email;

                return Column(
                  children: [
                    const SizedBox(height: 10),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: size.height * 0.2,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(size.width * 0.92),
                        child: Image.asset('assets/images/profile.jpg'),
                      ),
                    ),
                    Text(
                      '$firstName $lastName',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Text(userEmail),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: 180,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/edit_profile'),
                        child: const Text(
                          'Edit Profile',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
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
                      title: 'Colors Theory',
                      icon: Icons.settings,
                      onPress: () {
                        Navigator.pushNamed(context, '/colors_theory');
                      },
                    ),
                    ProfileMenuWidget(
                      title: 'Logout',
                      icon: Icons.logout,
                      onPress: () async {
                        await TokenStorage.clearTokens();
                        await TokenStorage.clearUser();
                        await TokenStorage.clearSavedDeviceId();

                        Navigator.pushNamedAndRemoveUntil(
                            context, '/welcome', (route) => false);
                      },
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Subscribe to route observer to detect when this screen is popped back to
    ModalRoute.of(context)?.addScopedWillPopCallback(() async {
      if (mounted) {
        setState(() {
          _userFuture = getUser();
        });
      }
      return true;
    });
  }

  @override
  void dispose() {
    // Unsubscribe from route observer
    ModalRoute.of(context)?.removeScopedWillPopCallback(() async {
      if (mounted) {
        setState(() {
          _userFuture = getUser();
        });
      }
      return true;
    });
    super.dispose();
  }
}
