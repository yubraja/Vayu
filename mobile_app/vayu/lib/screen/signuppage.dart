import 'package:flutter/material.dart';
import '../widgets/signupForm.dart';
import '../widgets/alreadyHave.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Container(
        height: size.height,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
                top: 0,
                left: -77,
                child: Image.asset(
                  'assets/signup_top.png',
                  width: size.width * 0.31,
                )),
            Positioned(
              bottom: 0,
              right: 0,
              child: Image.asset('assets/login_bottom.png'),
              width: size.width * 0.3,
            ),
            SingleChildScrollView(
              child: Container(
                height: size.height * 0.97,
                child: Column(
                  children: [
                    Text(
                      'SignUp',
                      style: Theme.of(context)
                          .copyWith()
                          .primaryTextTheme
                          .bodyLarge,
                    ),
                    Expanded(
                        child: Column(
                      children: [
                        SignupForm(),
                        SizedBox(height: 10),
                        AlreadyHaveAnAccountCheck(
                          login: false,
                          press: () {
                            Navigator.pushNamed(context, '/login');
                          },
                        ),
                      ],
                    )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
