import 'package:flutter/material.dart';
import 'package:vayu/constants.dart';
import 'package:vayu/provider/authService.dart';
import '../../../utils/customToast.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class PInputForm extends StatefulWidget {
  const PInputForm({Key? key, required this.text, required this.email})
      : super(key: key);

  final String text;
  final String email;
  @override
  State<PInputForm> createState() => _PInputFormState();
}

class _PInputFormState extends State<PInputForm> {
  final pinController = TextEditingController();
  final focusNode = FocusNode();
  final formKey = GlobalKey<FormState>();
  final newPasswordController = TextEditingController();

  @override
  void dispose() {
    pinController.dispose();
    focusNode.dispose();
    super.dispose();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  Future _submit(String otp, String newPassword) async {
    print(otp);
    if (otp.length < 6) {
      CustomToast.showErrorMsg('Please enter a valid pin');
      return;
    }

    if (widget.text == 'signup') {
      // verfiy pin logic

      bool val = await AuthService().verifyPin(otp, widget.email);

      if (val) {
        Navigator.pushNamed(context, '/login');

        CustomToast.showSuccessMsg('Pin verified');
      }
    } else {
//if for reset also paassword field is required here so visibility is used
      bool val = await AuthService().resetPassword(otp, newPassword);
      if (val) {
        Navigator.pushNamed(context, '/login');
        CustomToast.showSuccessMsg('Pin verified');
      }
      // Login logic
    }
  }

  @override
  Widget build(BuildContext context) {
    const focusedBorderColor = kPrimaryColor;
    const borderColor = Colors.black;

    /// Optionally you can use form to validate the Pinput
    return Padding(
      padding: const EdgeInsets.only(left: 12.0, right: 12, top: 60),
      child: Column(
        children: [
          Form(
            key: formKey,
            child: PinCodeTextField(
              backgroundColor: Colors.transparent,
              controller: pinController,
              length: 6,
              obscureText: false,
              animationType: AnimationType.fade,
              pinTheme: PinTheme(
                selectedColor: focusedBorderColor,
                inactiveColor: Colors.grey,
                activeColor: borderColor,
                shape: PinCodeFieldShape.underline,
                borderRadius: BorderRadius.circular(5),
                fieldHeight: 50,
                fieldWidth: 40,
              ),
              animationDuration: Duration(milliseconds: 300),
              onChanged: (value) {
                print(value);
                setState(() {});
              },
              appContext: context,
            ),
          ),
          const SizedBox(height: 80),
          Visibility(
              visible: widget.text != 'signup',
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: defaultPadding),
                child: TextFormField(
                  textInputAction: TextInputAction.done,
                  controller: newPasswordController,
                  obscureText: true,
                  cursorColor: kPrimaryColor,
                  decoration: const InputDecoration(
                    hintText: "New password",
                    prefixIcon: Padding(
                      padding: EdgeInsets.all(defaultPadding),
                      child: Icon(Icons.lock),
                    ),
                  ),
                ),
              )),
          ElevatedButton(
            child: const Text('Submit'),
            onPressed: () =>
                _submit(pinController.text, newPasswordController.text),
          )
        ],
      ),
    );
  }
}
