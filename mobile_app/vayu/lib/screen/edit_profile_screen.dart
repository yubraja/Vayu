import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/models/user.dart';
import 'package:vayu/services/tokenStorage.dart';
import 'package:vayu/utils/customToast.dart';

class EditProfileState {
  final TextEditingController firstNameController;
  final TextEditingController emailController;
  final TextEditingController lastNameController;
  final ImagePicker _picker = ImagePicker();

  String? profilePicture;

  EditProfileState({
    required this.firstNameController,
    required this.emailController,
    required this.lastNameController,
    this.profilePicture,
  });

  Future<void> fetchUser() async {
    User? user = await TokenStorage.getUser();
    print('User data');
    print(user);

    print(user?.profilePicture);

    if (user == null) {
      CustomToast.showErrorMsg('Error fetching user data');
    } else {
      firstNameController.text = user.firstName;
      lastNameController.text = user.lastName;
      emailController.text = user.email;
      profilePicture = user.profilePicture;
    }
  }

  Future<void> pickImageFromGallery() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      profilePicture = image.path;
      CustomToast.showSuccessMsg('Profile picture updated');
    }
  }

  Future<void> captureImageWithCamera() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      profilePicture = image.path;
      CustomToast.showSuccessMsg('Profile picture updated');
    }
  }

  Future<void> editProfile(
      String firstName, String lastName, String email) async {
    // Simulate API call
    await Future.delayed(Duration(seconds: 1));
    CustomToast.showSuccessMsg('Profile updated successfully');
  }

  void dispose() {
    firstNameController.dispose();
    emailController.dispose();
    lastNameController.dispose();
  }
}

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final editProfileState = ValueNotifier<EditProfileState>(EditProfileState(
      firstNameController: TextEditingController(),
      emailController: TextEditingController(),
      lastNameController: TextEditingController(),
    ));
    editProfileState.value.fetchUser();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: kPrimaryColor,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text('Edit Profile'),
      ),
      body: ValueListenableBuilder<EditProfileState>(
        valueListenable: editProfileState,
        builder: (context, state, child) {
          return Container(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      CircleAvatar(
                        radius: 80,
                        backgroundColor: Colors.transparent,
                        backgroundImage: state.profilePicture != null
                            ? FileImage(File(state.profilePicture!))
                            : AssetImage('assets/images/profile.jpg')
                                as ImageProvider,
                      ),
                      Positioned(
                        bottom: 8,
                        right: 90,
                        child: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'gallery') {
                              state.pickImageFromGallery();
                            } else if (value == 'camera') {
                              state.captureImageWithCamera();
                            }
                          },
                          itemBuilder: (BuildContext context) =>
                              <PopupMenuEntry<String>>[
                            const PopupMenuItem<String>(
                              value: 'gallery',
                              child: Text('Choose from Gallery'),
                            ),
                            const PopupMenuItem<String>(
                              value: 'camera',
                              child: Text('Capture with Camera'),
                            ),
                          ],
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.black,
                            size: 30,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: state.firstNameController,
                    autofocus: true,
                    textInputAction: TextInputAction.next,
                    keyboardType: TextInputType.text,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      labelText: 'First Name',
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: state.lastNameController,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    autofocus: true,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      labelText: 'Last Name',
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: state.emailController,
                    textInputAction: TextInputAction.done,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      labelText: 'Email',
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      await state.editProfile(
                        state.firstNameController.text,
                        state.lastNameController.text,
                        state.emailController.text,
                      );
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Save Changes',
                      style: TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
