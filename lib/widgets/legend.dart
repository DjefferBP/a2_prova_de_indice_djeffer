import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class LegendItem {
  final String label;
  final Color color;
  final bool dashed;
  final bool circle;

  const LegendItem(this.label, this.color,
      {this.dashed = false, this.circle = false});
}

class Legend extends StatelessWidget {
  final List<LegendItem> items;

  const Legend({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 20,
      runSpacing: 6,
      children: [
        for (final item in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item.circle)
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: item.color, width: 3),
                  ),
                )
              else if (item.dashed)
                Row(
                  children: List.generate(
                    3,
                    (_) => Container(
                      width: 6,
                      height: 4,
                      margin: const EdgeInsets.only(right: 3),
                      color: item.color,
                    ),
                  ),
                )
              else
                Container(width: 26, height: 4, color: item.color),
              const SizedBox(width: 6),
              Text(item.label,
                  style: const TextStyle(fontSize: 13, color: AppColors.muted)),
            ],
          ),
      ],
    );
  }
}
