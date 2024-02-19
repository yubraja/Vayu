import 'package:flutter/material.dart';
import '../widgets/button.dart';

class SignupForm extends StatefulWidget {
  SignupForm({Key? key}) : super(key: key);

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  bool _otpSent = false;
  static final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController phoneController = TextEditingController();
  TextEditingController passController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // _load();
    return SingleChildScrollView(
      child: Form(
        key: formKey,
        child: Column(
          children: [
            Image.asset(
              'assets/signup.jpg',
              height: MediaQuery.of(context).size.height * 0.55,
            ),
            Visibility(
              visible: !_otpSent,
              child: Column(
                children: [
                  Container(
                    margin: EdgeInsets.only(left: 12, right: 12),
                    child: TextFormField(
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      onSaved: (phone) {},
                      validator: (phone) {
                        if (phone == null || phone.isEmpty) {
                          return 'Please enter your phone number';
                        } else if (phone.length < 10) {
                          return 'Phone number must be at least 10 characters long';
                        }
                        return null;
                      },
                      controller: phoneController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(20))),
                        hintText: "Enter Your Phone",
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(5),
                          child: Icon(Icons.phone),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(top: 20),
                    child: Button(
                        text: 'Next',
                        onTap: () {
                          if (formKey.currentState!.validate()) {
                            setState(() {
                              _otpSent = true;
                            });
                          }
                        }),
                  )
                ],
              ),
            ),
            Visibility(
              visible: _otpSent,
              child: Column(
                children: [
                  Container(
                    margin: EdgeInsets.only(left: 12, right: 12),
                    child: TextFormField(
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      onSaved: (pass) {},
                      validator: (pass) {
                        if (pass == null || pass.isEmpty) {
                          return 'Enter a Password';
                        } else if (pass.length < 8) {
                          return 'Password must be at least 8 characters long';
                        }
                        return null;
                      },
                      controller: passController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(20))),
                        hintText: "Enter a Password",
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(5),
                          child: Icon(Icons.pin),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Button(
                    text: 'Sign Up',
                    onTap: () {
                      if (formKey.currentState!.validate()) {
                        setState(() {
                          _otpSent = true;
                          print("Sign Up Successful!");
                        });
                      }
                    },
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
