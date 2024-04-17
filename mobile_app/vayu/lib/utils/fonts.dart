import 'package:flutter/material.dart';

Text smallText(
  String title,
) {
  return Text(
    title,
    style: TextStyle(
      color: Colors.grey,
    ),
  );
}

Text mediumText(String title, {Color? color}) {
  return Text(
    title,
    style: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: color ?? Colors.grey,
    ),
  );
}

Text titleText(String title, {Color? color}) {
  return Text(title,
      style: TextStyle(
        color: color ?? Colors.black,
        fontSize: 23,
        fontWeight: FontWeight.w800,
      ));
}
