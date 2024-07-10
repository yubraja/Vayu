import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vayu/auth/Screens/Signup/bloc/signup_bloc.dart';
import 'package:vayu/auth/Screens/Signup/bloc/signup_event.dart';
import 'package:vayu/auth/Screens/Signup/bloc/signup_state.dart';

import 'package:vayu/utils/parameterVal.dart';
import 'package:vayu/utils/customToast.dart';
import '../../../components/already_have_an_account_acheck.dart';
import '../../../../constants.dart';

class SignUpForm extends StatelessWidget {
  SignUpForm({Key? key}) : super(key: key);

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();

  void _submit(BuildContext context) {
    final email = emailController.text;
    final password = passwordController.text;
    final firstName = firstNameController.text;
    final lastName = lastNameController.text;

    context.read<SignUpBloc>().add(SignUpSubmitted(
          email: email,
          password: password,
          firstName: firstName,
          lastName: lastName,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SignUpBloc(),
      child: BlocListener<SignUpBloc, SignUpState>(
        listener: (context, state) {
          if (state is SignUpSuccess) {
            Navigator.pushNamed(context, '/verifypin',
                arguments:
                    ParameterVal(email: emailController.text, text: 'signup'));
          } else if (state is SignUpFailure) {
            CustomToast.showErrorMsg(state.error);
          }
        },
        child: BlocBuilder<SignUpBloc, SignUpState>(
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
                      hintText: "Email",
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
                      textInputAction: TextInputAction.next,
                      cursorColor: kPrimaryColor,
                      controller: firstNameController,
                      decoration: const InputDecoration(
                        hintText: "First Name",
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(defaultPadding),
                          child: Icon(Icons.abc_rounded),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: defaultPadding),
                    child: TextFormField(
                      textInputAction: TextInputAction.next,
                      cursorColor: kPrimaryColor,
                      controller: lastNameController,
                      decoration: const InputDecoration(
                        hintText: "Last Name",
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(defaultPadding),
                          child: Icon(Icons.abc_rounded),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: defaultPadding),
                    child: TextFormField(
                      textInputAction: TextInputAction.done,
                      obscureText: true,
                      controller: passwordController,
                      cursorColor: kPrimaryColor,
                      decoration: const InputDecoration(
                        hintText: "Password",
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(defaultPadding),
                          child: Icon(Icons.lock),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  ElevatedButton(
                    onPressed: () {
                      if (state is! SignUpLoading) {
                        _submit(context);
                      }
                    },
                    child: state is SignUpLoading
                        ? const CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          )
                        : Text("Sign Up".toUpperCase()),
                  ),
                  const SizedBox(height: defaultPadding),
                  AlreadyHaveAnAccountCheck(
                    login: false,
                    press: () {
                      Navigator.pushNamed(context, '/login');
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
