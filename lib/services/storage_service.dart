import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/simulation_state.dart';
import '../models/trip_record.dart';

class StorageService {
  static const _sessionActive = 'session_active';
  static const _sessionUser = 'session_user';
  static const _simulation = 'simulation';
  static const _history = 'history';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  String? get sessionUser =>
      _prefs.getBool(_sessionActive) == true ? _prefs.getString(_sessionUser) : null;

  Future<void> saveSession(String user) async {
    await _prefs.setBool(_sessionActive, true);
    await _prefs.setString(_sessionUser, user);
  }

  Future<void> clearSession() async {
    await _prefs.setBool(_sessionActive, false);
    await _prefs.remove(_sessionUser);
  }

  SimulationState? loadSimulation() {
    final raw = _prefs.getString(_simulation);
    if (raw == null) return null;
    try {
      return SimulationState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSimulation(SimulationState state) =>
      _prefs.setString(_simulation, jsonEncode(state.toJson()));

  List<TripRecord> loadHistory() {
    final raw = _prefs.getStringList(_history) ?? [];
    return raw
        .map((e) => TripRecord.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveHistory(List<TripRecord> history) => _prefs.setStringList(
      _history, history.map((e) => jsonEncode(e.toJson())).toList());
}
