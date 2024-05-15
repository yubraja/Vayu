import 'package:flutter/material.dart';
import 'package:vayu/provider/authService.dart';
import 'package:vayu/utils/customToast.dart';

import '../../../components/already_have_an_account_acheck.dart';
import '../../../../constants.dart';
import '../../Signup/signup_screen.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({
    Key? key,
  }) : super(key: key);

  void login(String email, String password) async {
    // Replace this with your actual authentication logic

    print(email);
    print(password);
    final val = await AuthService().login(email, password);

    if (val) {
      CustomToast.showSuccessMsg('Login successful');
    } else {
      CustomToast.showErrorMsg('Login failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();
    return Form(
      child: Column(
        children: [
          TextFormField(
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            cursorColor: kPrimaryColor,
            onSaved: (email) {},
            decoration: const InputDecoration(
              hintText: "Your email",
              prefixIcon: Padding(
                padding: EdgeInsets.all(defaultPadding),
                child: Icon(Icons.person),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: defaultPadding),
            child: TextFormField(
              textInputAction: TextInputAction.done,
              obscureText: true,
              cursorColor: kPrimaryColor,
              decoration: const InputDecoration(
                hintText: "Your password",
                prefixIcon: Padding(
                  padding: EdgeInsets.all(defaultPadding),
                  child: Icon(Icons.lock),
                ),
              ),
            ),
          ),
          const SizedBox(height: defaultPadding),
          ElevatedButton(
            onPressed: () {
              login(emailController.text, passwordController.text);
            },
            child: Text(
                        "Login".toUpperCase(),
                      ),
            
            
          ),
          TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/forgot_password');
              },
              child: const Text(
                'Forgot Password?',
                style: TextStyle(
                    color: kPrimaryColor, fontWeight: FontWeight.bold),
              )),
          const SizedBox(height: defaultPadding),
          AlreadyHaveAnAccountCheck(
            press: () {
              Navigator.pushNamed(context, '/signup');
            },
          ),
        ],
      ),
    );
  }
}
