import 'package:flutter/material.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/provider/authService.dart';
import 'package:vayu/utils/parameterVal.dart';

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

  @override
  void initState() {
    super.initState();
  }

  Future<void> _submit() async {
    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();

      final val = await AuthService().requestOTP(emailController.text);
      if (val) {
        Navigator.pushNamed(context, '/verifypin',
            arguments:
                ParameterVal(email: emailController.text, text: "forget"));//if for reset also paassword field is required here so visibility is used

        CustomToast.showSuccessMsg('Pin is sent to your email');
      }
      // Navigate to a new screen or perform other actions upon successful signup
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      child: Column(
        children: [
          TextFormField(
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            cursorColor: kPrimaryColor,
            onSaved: (email) {},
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
          ElevatedButton(
            onPressed: () {
              _submit();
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
