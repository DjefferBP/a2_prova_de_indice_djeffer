import 'package:material_ui/material_ui.dart';

import '../models/city_data.dart';
import '../theme/app_colors.dart';

class GraphView extends StatelessWidget {
  final CityData data;
  final String? origin;
  final String? destination;
  final Set<String> blocked;
  final List<String> plannedPath;
  final List<String> traversedPath;
  final Map<String, String>? lights;
  final String? vehicleAt;
  final ValueChanged<String>? onTapNode;

  const GraphView({
    super.key,
    required this.data,
    this.origin,
    this.destination,
    this.blocked = const {},
    this.plannedPath = const [],
    this.traversedPath = const [],
    this.lights,
    this.vehicleAt,
    this.onTapNode,
  });

  static const double _inset = 44;
  static const double _radius = 24;

  Offset _point(String id, Size size) {
    final node = data.intersection(id);
    return Offset(
      _inset + node.x * (size.width - _inset * 2),
      _inset + node.y * (size.height - _inset * 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final size = Size(constraints.maxWidth, constraints.maxHeight);
      final vehicle = vehicleAt == null ? null : _point(vehicleAt!, size);
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: onTapNode == null
            ? null
            : (details) {
                for (final node in data.intersections) {
                  if ((_point(node.id, size) - details.localPosition).distance <=
                      _radius + 10) {
                    onTapNode!(node.id);
                    return;
                  }
                }
              },
        child: Stack(
          children: [
            CustomPaint(
              size: size,
              painter: _GraphPainter(this, size),
            ),
            if (vehicle != null)
              Positioned(
                left: vehicle.dx - 18,
                top: vehicle.dy + _radius - 2,
                child: Container(
                  width: 36,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.directions_car,
                      color: Colors.white, size: 20),
                ),
              ),
          ],
        ),
      );
    });
  }
}

class _GraphPainter extends CustomPainter {
  final GraphView view;
  final Size size;

  _GraphPainter(this.view, this.size);

  bool _inPath(List<String> path, String a, String b) {
    for (var i = 0; i < path.length - 1; i++) {
      if ((path[i] == a && path[i + 1] == b) ||
          (path[i] == b && path[i + 1] == a)) {
        return true;
      }
    }
    return false;
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
    final total = (b - a).distance;
    final dir = (b - a) / total;
    var d = 0.0;
    while (d < total) {
      final end = (d + 10).clamp(0, total).toDouble();
      canvas.drawLine(a + dir * d, a + dir * end, paint);
      d += 18;
    }
  }

  void _text(Canvas canvas, String text, Offset center, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
        canvas, center - Offset(painter.width / 2, painter.height / 2));
  }

  @override
  void paint(Canvas canvas, Size _) {
    final data = view.data;
    for (final road in data.roads) {
      final a = view._point(road.source, size);
      final b = view._point(road.target, size);
      final isBlocked = view.blocked.contains(road.id);
      final traversed = _inPath(view.traversedPath, road.source, road.target);
      final planned = _inPath(view.plannedPath, road.source, road.target);
      final paint = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 4
        ..color = AppColors.road;
      if (isBlocked) {
        paint.color = AppColors.red;
        _dashed(canvas, a, b, paint);
      } else {
        if (traversed) {
          paint
            ..color = AppColors.green
            ..strokeWidth = 7;
        } else if (planned) {
          paint
            ..color = AppColors.primary
            ..strokeWidth = 7;
        }
        canvas.drawLine(a, b, paint);
      }
      final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
      final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(center: mid, width: 30, height: 24),
          const Radius.circular(4));
      canvas.drawRRect(rect, Paint()..color = Colors.white);
      canvas.drawRRect(
          rect,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = isBlocked ? AppColors.red : AppColors.border);
      _text(
        canvas,
        '${road.cost}',
        mid,
        TextStyle(
          color: isBlocked ? AppColors.red : AppColors.text,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      );
    }
    for (final node in data.intersections) {
      final c = view._point(node.id, size);
      var border = AppColors.primary;
      if (node.id == view.origin) border = AppColors.green;
      if (node.id == view.destination) border = AppColors.red;
      canvas.drawCircle(c, GraphView._radius, Paint()..color = Colors.white);
      canvas.drawCircle(
          c,
          GraphView._radius,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = border);
      _text(
        canvas,
        node.id,
        c,
        const TextStyle(
            color: AppColors.navy, fontSize: 20, fontWeight: FontWeight.w800),
      );
      final light = view.lights?[node.id];
      if (light != null) {
        final dot = c + const Offset(19, -19);
        canvas.drawCircle(dot, 9, Paint()..color = Colors.white);
        canvas.drawCircle(dot, 7, Paint()..color = AppColors.light(light));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GraphPainter oldDelegate) => true;
}
