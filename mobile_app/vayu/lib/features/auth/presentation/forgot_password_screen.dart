import 'package:flutter/material.dart';

import 'package:vayu/features/auth/presentation/widgets/forgot_password_top_image.dart';
import 'package:vayu/features/auth/presentation/widgets/forgot_password_form.dart';
import 'package:vayu/features/auth/presentation/widgets/auth_background.dart';

class ForgotPassword extends StatelessWidget {
  const ForgotPassword({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Background(
      child: SingleChildScrollView(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const ForgetScreenTopImage(),

                  const SizedBox(height: 20), // Add spacing
                  Text(
                    'Forget Password',
                    style: Theme.of(context).primaryTextTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20), // Add spacing
                  const ForgetForm(),
                  const SizedBox(height: 20), // Add spacing
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
