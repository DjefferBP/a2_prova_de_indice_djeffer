class Road {
  final String id;
  final String source;
  final String target;
  final int cost;
  final bool blocked;

  const Road({
    required this.id,
    required this.source,
    required this.target,
    required this.cost,
    required this.blocked,
  });

  factory Road.fromJson(Map<String, dynamic> json) {
    return Road(
      id: json['id'] as String,
      source: json['source'] as String,
      target: json['target'] as String,
      cost: (json['cost'] as num).toInt(),
      blocked: json['blocked'] as bool,
    );
  }

  String get label => '$source–$target';

  bool connects(String a, String b) =>
      (source == a && target == b) || (source == b && target == a);

  String other(String id) => id == source ? target : source;
}
