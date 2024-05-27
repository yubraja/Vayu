import 'package:flutter/material.dart';
import 'package:vayu/config/constant.dart';
import 'package:vayu/constants.dart';
import '/utils/parameterVal.dart';
import './components/pinput_form.dart';
import '/utils/fonts.dart';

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
          const SizedBox(
            height: 20,
          ),
          titleText('Verification'),
          const SizedBox(
            height: 40,
          ),
          mediumText('Enter the pin sent to Email', color: Colors.black),
          const SizedBox(
            height: 10,
          ),
          mediumText('${val.email}', color: kPrimaryColor),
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
