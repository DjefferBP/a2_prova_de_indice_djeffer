import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class BrandTitle extends StatelessWidget {
  final double size;
  final Color first;

  const BrandTitle({super.key, this.size = 40, this.first = AppColors.navy});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: TextStyle(fontSize: size, fontWeight: FontWeight.w800),
        children: [
          TextSpan(text: 'Smart City ', style: TextStyle(color: first)),
          const TextSpan(
              text: 'Traffic', style: TextStyle(color: AppColors.primary)),
        ],
      ),
    );
  }
}
