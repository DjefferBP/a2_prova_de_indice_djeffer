import 'package:material_ui/material_ui.dart';

import '../controllers/app_scope.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import '../widgets/section_card.dart';
import 'session_actions.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final history = controller.history;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico de Viagens'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed:
                history.isEmpty ? null : () => confirmClearHistory(context),
          ),
        ],
      ),
      body: history.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.history, size: 64, color: AppColors.muted),
                  const SizedBox(height: 12),
                  Text(controller.msg('historyEmpty'),
                      style: const TextStyle(
                          fontSize: 20, color: AppColors.muted)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                for (final trip in history)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SectionCard(
                      child: Row(
                        children: [
                          const Icon(Icons.directions_car,
                              color: AppColors.primary, size: 30),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${trip.origin} → ${trip.destination}',
                                    style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.navy)),
                                Text(formatPath(trip.traversed),
                                    style: const TextStyle(
                                        color: AppColors.muted)),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(formatDateTime(trip.dateTime),
                                style:
                                    const TextStyle(color: AppColors.muted)),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text('Custo',
                                  style: TextStyle(
                                      fontSize: 12, color: AppColors.muted)),
                              Text('${trip.cost}',
                                  style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.navy)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.red,
                    side: const BorderSide(color: AppColors.red),
                  ),
                  onPressed: () => confirmClearHistory(context),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Limpar Histórico'),
                ),
              ],
            ),
    );
  }
}
