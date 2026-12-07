class Intersection {
  final String id;
  final String name;
  final String trafficLight;
  final double x;
  final double y;

  const Intersection({
    required this.id,
    required this.name,
    required this.trafficLight,
    required this.x,
    required this.y,
  });

  factory Intersection.fromJson(Map<String, dynamic> json) {
    final position = json['position'] as Map<String, dynamic>;
    return Intersection(
      id: json['id'] as String,
      name: json['name'] as String,
      trafficLight: json['trafficLight'] as String,
      x: (position['x'] as num).toDouble(),
      y: (position['y'] as num).toDouble(),
    );
  }
}
