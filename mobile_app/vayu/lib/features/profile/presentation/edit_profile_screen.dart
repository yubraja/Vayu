import 'dart:io';
import 'package:flutter/material.dart';
import 'package:vayu/core/theme/app_colors.dart';
import 'package:vayu/features/profile/presentation/edit_profile_state.dart';
import 'package:vayu/features/auth/data/user_repository.dart';
import 'package:vayu/shared/widgets/app_toast.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final editProfileState = ValueNotifier<EditProfileState>(EditProfileState(
      firstNameController: TextEditingController(),
      emailController: TextEditingController(),
      lastNameController: TextEditingController(),
    ));
    final isLoading = ValueNotifier<bool>(false);

    editProfileState.value.fetchUser(editProfileState);

    DataLoad dataLoad = DataLoad();
    print(dataLoad.fetchUser(context));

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
                      GestureDetector(
                        onTap: () =>
                            _showEditOptions(context, state, editProfileState),
                        child: CircleAvatar(
                          radius: 80,
                          backgroundColor: Colors.transparent,
                          backgroundImage: state.profilePicture != null
                              ? FileImage(File(state.profilePicture!))
                              : const AssetImage('assets/images/profile.jpg')
                                  as ImageProvider,
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        right: 90,
                        child: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'gallery') {
                              state.pickImageFromGallery(editProfileState);
                            } else if (value == 'camera') {
                              state.captureImageWithCamera(editProfileState);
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
                  ValueListenableBuilder<bool>(
                    valueListenable: isLoading,
                    builder: (context, loading, child) {
                      return ElevatedButton(
                        onPressed: loading
                            ? null
                            : () async {
                                if (state.firstNameController.text.isEmpty ||
                                    state.lastNameController.text.isEmpty ||
                                    state.emailController.text.isEmpty) {
                                  CustomToast.showErrorMsg(
                                      'Please fill all fields');
                                  return;
                                } else if (!state.emailController.text
                                    .contains('@')) {
                                  CustomToast.showErrorMsg(
                                      'Invalid email address');
                                  return;
                                }

                                isLoading.value = true;
                                await state.editProfile(
                                  state.firstNameController.text,
                                  state.lastNameController.text,
                                  state.emailController.text,
                                  context
                                );
                                isLoading.value = false;
                                Navigator.pop(context);
                              },
                        child: loading
                            ? const CircularProgressIndicator(
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              )
                            : const Text(
                                'Save Changes',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 15),
                              ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showEditOptions(BuildContext context, EditProfileState state,
      ValueNotifier<EditProfileState> notifier) {
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(100, 200, 100, 200), // Position the menu
      items: [
        const PopupMenuItem<String>(
          value: 'gallery',
          child: Text('Choose from Gallery'),
        ),
        const PopupMenuItem<String>(
          value: 'camera',
          child: Text('Capture with Camera'),
        ),
      ],
    ).then((value) {
      if (value == 'gallery') {
        state.pickImageFromGallery(notifier);
      } else if (value == 'camera') {
        state.captureImageWithCamera(notifier);
      }
    });
  }
}
