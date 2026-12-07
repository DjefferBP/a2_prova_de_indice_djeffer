import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/city_data.dart';

class LocalDataService {
  Future<Map<String, dynamic>> _read(String file) async {
    final raw = await rootBundle.loadString('assets/data/$file');
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<CityData> loadCityData() async =>
      CityData.fromJson(await _read('complete.json'));

  Future<Map<String, dynamic>> loadConfig() => _read('config.json');

  Future<List<Map<String, dynamic>>> loadUsers() async {
    final json = await _read('users.json');
    return (json['users'] as List).cast<Map<String, dynamic>>();
  }
}
