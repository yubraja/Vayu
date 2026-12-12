import 'package:flutter/material.dart';
import 'package:vayu/core/theme/app_colors.dart';
import 'package:vayu/features/auth/data/auth_repository.dart';
import '../../../../shared/widgets/app_toast.dart';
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
  bool isLoading = false;

  @override
  void dispose() {
    pinController.dispose();
    focusNode.dispose();
    super.dispose();
  }

  Future<void> _submit(String otp, String newPassword) async {
    setState(() {
      isLoading = true;
    });

    if (otp.length < 6) {
      CustomToast.showErrorMsg('Please enter a valid pin');
      setState(() {
        isLoading = false;
      });
      return;
    }

    bool success = false;

    if (widget.text == 'signup' || widget.text == 'login') {
      // Verify pin logic
      final authService = AuthService();
      final response = await authService.verifyPin(otp, widget.email);
      success = response.success;
    } else {
      // Reset password logic
      final authService = AuthService();
      final response = await authService.resetPassword(otp, newPassword);
      success = response.success;
    }

    setState(() {
      isLoading = false;
    });

    if (success && widget.text == 'login') {
      // ignore: use_build_context_synchronously
      Navigator.pushReplacementNamed(context, '/home');
      CustomToast.showSuccessMsg('Pin Verified');
    }

    if (success) {
      // ignore: use_build_context_synchronously
      Navigator.pushReplacementNamed(context, '/login');
      CustomToast.showSuccessMsg('Pin verified');
    } else {
      CustomToast.showErrorMsg('Verification failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    const focusedBorderColor = kPrimaryColor;
    const borderColor = Colors.black;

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
              keyboardType: TextInputType.number,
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
          const SizedBox(height: 30),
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
            ),
          ),
          const SizedBox(height: defaultPadding),
          isLoading
              ? CircularProgressIndicator()
              : ElevatedButton(
                  child: const Text('Submit'),
                  onPressed: () =>
                      _submit(pinController.text, newPasswordController.text),
                ),
        ],
      ),
    );
  }
}
