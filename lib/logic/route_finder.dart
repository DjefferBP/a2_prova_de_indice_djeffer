import 'package:a2_prova_de_indice_djeffer/models/road.dart';
import 'package:a2_prova_de_indice_djeffer/models/route_result.dart';

class RouteFinder {
  static int comparePaths(List<String> a, List<String> b) {
    final length = a.length < b.length ? a.length : b.length;
    for (var i = 0; i < length; i++) {
      final c = a[i].compareTo(b[i]);
      if (c != 0) return c;
    }

    return a.length.compareTo(b.length);
  }

  static RouteResult? shortest({
    required List<String> nodes,
    required List<Road> roads,
    required List<String> blocked,
    required String origin,
    required String destination,
  }) {
    if (origin == destination) return null;

    final adjacency = <String, List<Road>>{for (final n in nodes) n: []};
    for (final road in roads) {
      if (blocked.contains(road.id)) continue;
      adjacency[road.source]?.add(road);
      adjacency[road.target]?.add(road);
    }
    final cost = <String, int>{origin: 0};
    final path = <String, List<String>>{
      origin: [origin],
    };
    final done = <String>{};
    while (true) {
      String? current;
      for (final node in cost.keys) {
        if (done.contains(node)) continue;
        if (current == null ||
            cost[node]! < cost[current]! ||
            (cost[node] == cost[current] &&
                comparePaths(path[node]!, path[current]!) < 0)) {
          current = node;
        }
      }
      if (current == null) return null;
      if (current == destination) {
        return RouteResult(path[current]!, cost[current]!);
      }
      done.add(current);
      for (final road in adjacency[current]!) {
        final next = road.other(current);
        if (done.contains(next)) continue;
        final newCost = cost[current]! + road.cost;
        final newPath = [...path[current]!, next];
        if (!cost.containsKey(next) ||
            newCost < cost[next]! ||
            (newCost == cost[next] && comparePaths(newPath, path[next]!) < 0)) {
          cost[next] = newCost;
          path[next] = newPath;
        }
      }
    }
  }
}
