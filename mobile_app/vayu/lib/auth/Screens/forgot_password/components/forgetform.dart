import 'package:flutter/material.dart';
import 'package:vayu/config/apiResponse.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/services/authService.dart';
import 'package:vayu/utils/parameterVal.dart';
import 'package:vayu/utils/customToast.dart';

import '../../../../utils/customToast.dart';
import '../../../components/already_have_an_account_acheck.dart';

class ForgetForm extends StatefulWidget {
  ForgetForm({Key? key}) : super(key: key);

  @override
  State<ForgetForm> createState() => _ForgetFormState();
}

class _ForgetFormState extends State<ForgetForm> {
  static final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController emailController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          TextFormField(
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            cursorColor: kPrimaryColor,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              return null;
            },
            controller: emailController,
            decoration: const InputDecoration(
              hintText: "Your email",
              prefixIcon: Padding(
                padding: EdgeInsets.all(defaultPadding),
                child: Icon(Icons.person),
              ),
            ),
          ),
          const SizedBox(height: defaultPadding),
          _isLoading
              ? CircularProgressIndicator()
              : ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      setState(() {
                        _isLoading = true;
                      });
                      final authService =
                          AuthService(); // Initialize AuthService
                      final val = await authService
                          .forgotPassword(
                              emailController.text) // Use forgotPassword method
                          .timeout(
                        const Duration(seconds: 20),
                        onTimeout: () {
                          setState(() {
                            _isLoading = false;
                          });

                          return APIResponse(
                            success: false,
                            message: 'Request OTP timeout',
                          ); // Return appropriate APIResponse here
                        },
                      );
                      if (val.success) {
                        // Check if the request was successful
                        setState(() {
                          _isLoading = false;
                        });
                        Navigator.restorablePushNamedAndRemoveUntil(
                            context, '/verifypin', (route) => false,
                            arguments: ParameterVal(
                                email: emailController.text, text: "forget"));
                        CustomToast.showSuccessMsg('Pin is sent to your email');
                      } else {
                        setState(() {
                          _isLoading = false;
                        });
                        CustomToast.showErrorMsg(
                            val.message ?? 'Unknown error');
                      }
                    }
                  },
                  child: Text(
                    "Get OTP".toUpperCase(),
                  ),
                ),
          const SizedBox(height: defaultPadding),
          AlreadyHaveAnAccountCheck(
            press: () {
              Navigator.pushNamed(context, '/login');
            },
          ),
        ],
      ),
    );
  }
}
