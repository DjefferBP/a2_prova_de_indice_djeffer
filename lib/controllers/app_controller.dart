import 'package:material_ui/material_ui.dart';

import '../logic/route_finder.dart';
import '../models/city_data.dart';
import '../models/route_result.dart';
import '../models/simulation_state.dart';
import '../models/trip_record.dart';
import '../models/trip_status.dart';
import '../services/api_service.dart';
import '../services/local_data_service.dart';
import '../services/storage_service.dart';

enum DataSource { api, local }

class AppController extends ChangeNotifier {
  final StorageService storage = StorageService();
  final LocalDataService local = LocalDataService();

  late CityData localData;
  late CityData data;
  late ApiService api;
  List<Map<String, dynamic>> _users = [];

  DataSource source = DataSource.local;
  bool loadingApi = false;
  String? apiWarning;
  String lastApiStatus = 'não testado';
  DateTime? lastAttempt;

  String? user;
  SimulationState? simulation;
  List<TripRecord> history = [];
  String? vehicleMessage;

  Future<void> init() async {
    await storage.init();
    localData = await local.loadCityData();
    data = localData;
    final config = await local.loadConfig();
    final apiConfig = config['api'] as Map<String, dynamic>;
    api = ApiService(
      baseUrl: apiConfig['baseUrl'] as String,
      endpoint: apiConfig['mainEndpoint'] as String,
      timeout: Duration(milliseconds: (apiConfig['timeoutMs'] as num).toInt()),
    );
    _users = await local.loadUsers();
    user = storage.sessionUser;
    simulation = storage.loadSimulation();
    history = storage.loadHistory();
  }

  String msg(String key, [Map<String, String> params = const {}]) =>
      data.message(key, params);

  String? login(String username, String password) {
    if (username.trim().isEmpty || password.isEmpty) {
      return msg('loginEmpty');
    }
    final valid = _users.any(
      (u) => u['username'] == username && u['password'] == password,
    );
    if (!valid) return msg('loginInvalid');
    final usuarioFinal = _users.firstWhere(
      (u) => u["username"] == username && u["password"] == password,
    );
    user = usuarioFinal["displayName"];

    storage.saveSession(username);
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    user = null;
    await storage.clearSession();
    notifyListeners();
  }

  String _failureMessage(ApiResult result) {
    switch (result.failure!) {
      case ApiFailure.offline:
        return localData.message('apiOffline');
      case ApiFailure.timeout:
        return localData.message('apiTimeout');
      case ApiFailure.httpError:
        return localData.message('apiHttpError', {
          'code': '${result.statusCode}',
        });
      case ApiFailure.invalidData:
        return localData.message('apiInvalidData');
    }
  }

  Future<ApiResult> loadFromApi() async {
    loadingApi = true;
    notifyListeners();
    final result = await api.fetch();
    lastAttempt = DateTime.now();
    if (result.ok) {
      data = result.data!;
      source = DataSource.api;
      apiWarning = null;
      lastApiStatus = 'sucesso';
    } else {
      data = localData;
      source = DataSource.local;
      apiWarning = _failureMessage(result);
      lastApiStatus = 'erro — ${apiWarning!}';
    }
    loadingApi = false;
    notifyListeners();
    return result;
  }

  Future<String> testConnection() async {
    final result = await loadFromApi();
    return result.ok ? msg('apiTestSuccess') : apiWarning!;
  }

  String get sourceLabel =>
      source == DataSource.api ? msg('apiSourceApi') : msg('apiSourceLocal');

  bool get hasSavedSimulation =>
      simulation != null &&
      (simulation!.status == TripStatus.pronta ||
          simulation!.status == TripStatus.emAndamento);

  SimulationState _fresh() => SimulationState(
    origin: data.defaultOrigin,
    destination: data.defaultDestination,
    blockedRoads: [],
    trafficLights: Map.of(data.initialLights),
  );

  void _save() {
    if (simulation != null) storage.saveSimulation(simulation!);
    notifyListeners();
  }

  void newSimulation() {
    simulation = _fresh();
    vehicleMessage = null;
    _save();
  }

  void resetSimulation() {
    simulation = _fresh();
    vehicleMessage = null;
    _save();
  }

  bool get inTrip => simulation?.status == TripStatus.emAndamento;

  RouteResult? get route {
    final s = simulation;
    if (s == null) return null;
    return RouteFinder.shortest(
      nodes: data.ids,
      roads: data.roads,
      blocked: s.blockedRoads,
      origin: s.origin,
      destination: s.destination,
    );
  }

  void _toReady() {
    final s = simulation!;
    if (s.status == TripStatus.cancelada || s.status == TripStatus.concluida) {
      s.status = TripStatus.pronta;
      s.tripRoute = [];
      s.traversed = [];
      s.position = 0;
      s.accumulatedCost = 0;
      s.tripCost = 0;
      s.recorded = false;
    }
  }

  String? setOrigin(String id) {
    final s = simulation!;
    if (inTrip) return null;
    if (id == s.destination) return msg('sameOriginDestination');
    s.origin = id;
    _toReady();
    _save();
    return null;
  }

  String? setDestination(String id) {
    final s = simulation!;
    if (inTrip) return null;
    if (id == s.origin) return msg('sameOriginDestination');
    s.destination = id;
    _toReady();
    _save();
    return null;
  }

  void toggleRoad(String id) {
    if (inTrip) return;
    final s = simulation!;
    if (!s.blockedRoads.remove(id)) s.blockedRoads.add(id);
    _toReady();
    _save();
  }

  void restoreRoads() {
    if (inTrip) return;
    simulation!.blockedRoads.clear();
    _toReady();
    _save();
  }

  bool startTrip() {
    final r = route;
    if (r == null || inTrip) return false;
    final s = simulation!;
    s.status = TripStatus.emAndamento;
    s.tripRoute = r.path;
    s.tripCost = r.cost;
    s.position = 0;
    s.traversed = [r.path.first];
    s.accumulatedCost = 0;
    s.recorded = false;
    vehicleMessage = null;
    _save();
    return true;
  }

  void advanceCycle() {
    final s = simulation!;
    if (s.status != TripStatus.emAndamento) return;
    final cycle = data.lightCycle;
    s.trafficLights = s.trafficLights.map((k, v) {
      final next = cycle[(cycle.indexOf(v) + 1) % cycle.length];
      return MapEntry(k, next);
    });
    s.cycleCount++;
    vehicleMessage = null;
    _save();
  }

  bool advanceVehicle() {
    final s = simulation!;
    if (s.status != TripStatus.emAndamento) return false;
    final current = s.tripRoute[s.position];
    if (s.trafficLights[current] != 'VERDE') {
      vehicleMessage = msg('waitingGreen', {'intersection': current});
      notifyListeners();
      return false;
    }
    final next = s.tripRoute[s.position + 1];
    final road = data.roadBetween(current, next)!;
    s.position++;
    s.traversed = [...s.traversed, next];
    s.accumulatedCost += road.cost;
    vehicleMessage = null;
    if (s.position == s.tripRoute.length - 1) {
      s.status = TripStatus.concluida;
      _record(s);
    }
    _save();
    return s.status == TripStatus.concluida;
  }

  void _record(SimulationState s) {
    if (s.recorded) return;
    s.recorded = true;
    history = [
      TripRecord(
        origin: s.tripRoute.first,
        destination: s.tripRoute.last,
        traversed: List.of(s.traversed),
        cost: s.accumulatedCost,
        dateTime: DateTime.now(),
      ),
      ...history,
    ].take(data.historyLimit).toList();
    storage.saveHistory(history);
  }

  void cancelTrip() {
    final s = simulation!;
    if (s.status != TripStatus.emAndamento) return;
    s.status = TripStatus.cancelada;
    vehicleMessage = null;
    _save();
  }

  void clearHistory() {
    history = [];
    storage.saveHistory(history);
    notifyListeners();
  }
}
