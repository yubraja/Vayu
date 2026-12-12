import 'package:flutter/material.dart';
import '../../core/theme/palette.dart';

class Button extends StatelessWidget {
  final String text;
  final Function()? onTap;

  Button({required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: backgroundColor.withOpacity(1),
        ),
        width: size.width * 0.9,
        height: size.height * 0.072,
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: ElevatedButton(
            onPressed: onTap,
            child: Text(
              text,
              style: const TextStyle(color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: backgroundColor,
            )));
  }
}
