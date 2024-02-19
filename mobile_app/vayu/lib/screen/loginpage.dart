import 'package:flutter/material.dart';
import '../widgets/loginform.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
              top: 0,
              left: -50,
              child: Image.asset(
                'assets/main_top.png',
                width: size.width * 0.31,
              )),
          Positioned(
            bottom: 0,
            right: 0,
            child: Image.asset('assets/login_bottom.png'),
            width: size.width * 0.3,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'LOGIN',
                style: Theme.of(context).copyWith().primaryTextTheme.bodyLarge,
              ),
              Flexible(
                  child: Image.asset(
                'assets/welcome.jpg',
              )),
              LoginForm(),
            ],
          ),
        ],
      ),
    );
  }
}
