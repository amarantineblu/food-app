// ignore_for_file: unused_import

import 'package:flutter/material.dart';

//font family
var poppins = 'Poppins';

//font sizes
var fontSize30 = 30.0;
// var fontSize40 = 40.0;

//font weights

var fontWeightBold700 = FontWeight.w700;

//food categories list
final List<String> foodCategories = ['Snacks', 'Drinks', 'Fast Food'];

final inputDecorations = InputDecoration(
  // labelText: 'Email',
  
  filled: true,
  fillColor: Colors.white,
  enabledBorder: OutlineInputBorder(
    borderSide: BorderSide(color: Colors.white, width: 2.0),
  ),
  focusedBorder: OutlineInputBorder(
    borderSide: BorderSide(color: Colors.pink, width: 2.0),
  ),
  // border: InputBorder
);
