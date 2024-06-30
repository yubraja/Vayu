import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vayu/models/user.dart';
import 'package:vayu/provider/user_provider.dart';
import 'package:vayu/services/edit_val.dart';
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

  Future<void> fetchUser(ValueNotifier<EditProfileState> notifier) async {
    User? user = await TokenStorage.getUser();
    print('User data fetched');
    print(user);

    if (user == null) {
      CustomToast.showErrorMsg('Error fetching user data');
    } else {
      firstNameController.text = user.firstName;
      lastNameController.text = user.lastName;
      emailController.text = user.email;
      profilePicture = user.profilePicture;
      print('User profile picture: $profilePicture');
      notifier.value = this; // Update the state and notify listeners
    }
  }

  Future<void> pickImageFromGallery(
      ValueNotifier<EditProfileState> notifier) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      profilePicture = image.path;
      CustomToast.showSuccessMsg('Profile picture updated');
      notifier.value = this; // Update the state and notify listeners
    }
  }

  Future<void> captureImageWithCamera(
      ValueNotifier<EditProfileState> notifier) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      profilePicture = image.path;
      CustomToast.showSuccessMsg('Profile picture updated');
      notifier.value = this; // Update the state and notify listeners
    }
  }

  Future<void> editProfile(
      String firstName, String lastName, String email,BuildContext context) async {
    if (firstName.isEmpty || lastName.isEmpty || email.isEmpty) {
      CustomToast.showErrorMsg('Please fill all fields');
      return;
    } else if (!email.contains('@')) {
      CustomToast.showErrorMsg('Invalid email');
      return;
    }

    bool result = await EditVal().updateUser(firstName, lastName, email,
    );
    if (!result) {
      CustomToast.showErrorMsg('Failed to update profile');
      return;
    }
    CustomToast.showSuccessMsg('Profile updated successfully');
  }

  void dispose() {
    firstNameController.dispose();
    emailController.dispose();
    lastNameController.dispose();
  }
}
