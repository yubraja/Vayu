import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vayu/features/auth/application/login_event.dart';
import 'package:vayu/core/models/user.dart';
import 'package:vayu/shared/widgets/app_toast.dart';
import 'package:vayu/shared/utils/parameter_value.dart';
import './already_have_account.dart';
import '../../../../core/theme/app_colors.dart';
import '../../application/login_bloc.dart';
import '../../application/login_state.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();

    return BlocProvider(
      create: (context) => LoginBloc(),
      child: BlocListener<LoginBloc, LoginState>(
        listener: (context, state) {
          if (state is LoginSuccess) {
            User user = state.user;

            if (user.isVerified) {
              Navigator.pushNamedAndRemoveUntil(
                  context, '/home', (route) => false);
            } else {
              Navigator.pushNamed(
                context,
                '/verifypin',
                arguments:
                    ParameterVal(email: emailController.text, text: 'login'),
              );
            }
          } else if (state is LoginFailure) {
            CustomToast.showErrorMsg(state.error);
          }
        },
        child: BlocBuilder<LoginBloc, LoginState>(
          builder: (context, state) {
            return Form(
              child: Column(
                children: [
                  TextFormField(
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    cursorColor: kPrimaryColor,
                    controller: emailController,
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
                    padding:
                        const EdgeInsets.symmetric(vertical: defaultPadding),
                    child: TextFormField(
                      textInputAction: TextInputAction.done,
                      obscureText: true,
                      cursorColor: kPrimaryColor,
                      controller: passwordController,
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
                  state is LoginLoading
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: () {
                            context.read<LoginBloc>().add(LoginSubmitted(
                                  email: emailController.text,
                                  password: passwordController.text,
                                ));
                          },
                          child: Text("Login".toUpperCase()),
                        ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/forgot_password');
                    },
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(
                          color: kPrimaryColor, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: defaultPadding),
                  AlreadyHaveAnAccountCheck(
                    press: () {
                      Navigator.pushNamed(context, '/signup');
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
