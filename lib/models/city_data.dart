import 'intersection.dart';
import 'road.dart';

class CityData {
  static const requiredFields = [
    'metadata',
    'graph',
    'config',
    'initialState',
    'messages',
    'actions',
    'rules',
    'publicScenarios',
  ];

  final List<Intersection> intersections;
  final List<Road> roads;
  final Map<String, String> initialLights;
  final List<String> lightCycle;
  final String defaultOrigin;
  final String defaultDestination;
  final int historyLimit;
  final Map<String, String> messages;

  const CityData({
    required this.intersections,
    required this.roads,
    required this.initialLights,
    required this.lightCycle,
    required this.defaultOrigin,
    required this.defaultDestination,
    required this.historyLimit,
    required this.messages,
  });

  factory CityData.fromJson(Object? decoded) {
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('root');
    }
    for (final field in requiredFields) {
      if (!decoded.containsKey(field) || decoded[field] == null) {
        throw FormatException(field);
      }
    }
    final graph = decoded['graph'] as Map<String, dynamic>;
    final config = decoded['config'] as Map<String, dynamic>;
    final intersections = (graph['intersections'] as List)
        .map((e) => Intersection.fromJson(e as Map<String, dynamic>))
        .toList();
    final roads = (graph['roads'] as List)
        .map((e) => Road.fromJson(e as Map<String, dynamic>))
        .toList();
    if (intersections.isEmpty || roads.isEmpty) {
      throw const FormatException('graph');
    }
    final ids = intersections.map((e) => e.id).toSet();
    for (final road in roads) {
      if (!ids.contains(road.source) || !ids.contains(road.target)) {
        throw const FormatException('roads');
      }
    }
    final initialLights = (config['initialTrafficLights'] as Map<String, dynamic>)
        .map((key, value) => MapEntry(key, value as String));
    final lightCycle =
        (config['trafficLightCycle'] as List).map((e) => e as String).toList();
    final messages = (decoded['messages'] as Map<String, dynamic>)
        .map((key, value) => MapEntry(key, value.toString()));
    return CityData(
      intersections: intersections,
      roads: roads,
      initialLights: initialLights,
      lightCycle: lightCycle,
      defaultOrigin: config['defaultOrigin'] as String,
      defaultDestination: config['defaultDestination'] as String,
      historyLimit: (config['historyLimit'] as num).toInt(),
      messages: messages,
    );
  }

  List<String> get ids => intersections.map((e) => e.id).toList()..sort();

  Intersection intersection(String id) =>
      intersections.firstWhere((e) => e.id == id);

  Road? roadBetween(String a, String b) {
    for (final road in roads) {
      if (road.connects(a, b)) return road;
    }
    return null;
  }

  String message(String key, [Map<String, String> params = const {}]) {
    var text = messages[key] ?? key;
    params.forEach((k, v) => text = text.replaceAll('{$k}', v));
    return text;
  }
}
