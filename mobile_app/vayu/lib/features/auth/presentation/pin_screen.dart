import 'package:flutter/material.dart';
import 'package:vayu/core/theme/app_colors.dart';
import '../../../shared/utils/parameter_value.dart';
import './widgets/pin_form.dart';
import '../../../shared/utils/app_fonts.dart';

class InputPin extends StatefulWidget {
  const InputPin({super.key});

  @override
  State<InputPin> createState() => _InputPinState();
}

class _InputPinState extends State<InputPin> {
  @override
  Widget build(BuildContext context) {
    final val = ModalRoute.of(context)!.settings.arguments as ParameterVal;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(),
      body: Column(
        children: [
          titleText('Verification'),
          const SizedBox(
            height: 40,
          ),
          mediumText('Enter the pin sent to Email', color: Colors.black),
          const SizedBox(
            height: 10,
          ),
          mediumText(val.email, color: kPrimaryColor),
          PInputForm(
            text: val.text,
            email: val.email,
          ),
          const SizedBox(
            height: 50,
          ),
        ],
      ),
    );
  }
}
