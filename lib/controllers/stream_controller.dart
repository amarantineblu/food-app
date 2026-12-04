// ignore_for_file: unused_local_variable, unused_import, avoid_print, unnecessary_null_comparison, await_only_futures

import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';

// import '../models/all_product.dart';

import 'package:http/http.dart' as http;

class StreamController {
  List<Map<String, dynamic>>? _rebuiltData;

  void streamData(List<Map<String, dynamic>>? groupedData) {
    // print(groupedData.runtimeType);
    _rebuiltData = groupedData;
    // print(_rebuiltData);
  }

  getAllProductsUI() async {
    final streamValue = await Stream.value(_rebuiltData!);
    print(streamValue);
    return streamValue;
    // print(streamValue.runtimeType);
  }
}
