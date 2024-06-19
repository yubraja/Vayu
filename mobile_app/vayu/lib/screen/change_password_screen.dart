import 'package:flutter/material.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/utils/customToast.dart';

class ChangePasswordState {
  final TextEditingController oldPasswordController;
  final TextEditingController newPasswordController;
  final TextEditingController confirmPasswordController;

  ChangePasswordState({
    required this.oldPasswordController,
    required this.newPasswordController,
    required this.confirmPasswordController,
  });

  Future<bool> changePassword(
      String oldPassword, String newPassword, String confirmPassword) async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));
    print('Old Password: $oldPassword');
    print('New Password: $newPassword');
    print('Confirm Password: $confirmPassword');

    return true;
  }
}

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final editProfileState =
        ValueNotifier<ChangePasswordState>(ChangePasswordState(
      oldPasswordController: TextEditingController(),
      newPasswordController: TextEditingController(),
      confirmPasswordController: TextEditingController(),
    ));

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
        title: const Text('Change Password'),
      ),
      body: ValueListenableBuilder<ChangePasswordState>(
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
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: state.oldPasswordController,
                    autofocus: true,
                    textInputAction: TextInputAction.next,
                    keyboardType: TextInputType.text,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      labelText: 'Old Password',
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: state.newPasswordController,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    autofocus: true,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      labelText: 'Confirm Password',
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: state.confirmPasswordController,
                    textInputAction: TextInputAction.done,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      labelText: 'Confirm Password',
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      //validate first
                      if (state.oldPasswordController.text.isEmpty ||
                          state.newPasswordController.text.isEmpty ||
                          state.confirmPasswordController.text.isEmpty) {
                        CustomToast.showErrorMsg('Please fill all fields');
                        return;
                      } else if (state.newPasswordController.text !=
                          state.confirmPasswordController.text) {
                        CustomToast.showErrorMsg('Passwords do not match');
                        return;
                      }

                      bool val = await state.changePassword(
                          state.oldPasswordController.text,
                          state.newPasswordController.text,
                          state.confirmPasswordController.text);

                      if (val) {
                        CustomToast.showSuccessMsg(
                            'Password changed successfully');
                        Navigator.pop(context);
                      } else {
                        CustomToast.showErrorMsg('Password change failed');
                      }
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
