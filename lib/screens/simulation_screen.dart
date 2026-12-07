import 'package:material_ui/material_ui.dart';

import '../controllers/app_controller.dart';
import '../controllers/app_scope.dart';
import '../models/trip_status.dart';
import '../theme/app_colors.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/graph_view.dart';
import '../widgets/legend.dart';
import '../widgets/section_card.dart';
import 'home_screen.dart';
import 'result_screen.dart';

class SimulationScreen extends StatelessWidget {
  const SimulationScreen({super.key});

  void _advanceVehicle(BuildContext context, AppController controller) {
    if (!controller.advanceVehicle()) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ResultScreen()),
      (route) => route.isFirst,
    );
  }

  Future<void> _cancel(BuildContext context, AppController controller) async {
    final ok = await showConfirmDialog(
      context,
      title: controller.msg('confirmCancelTripTitle'),
      body: controller.msg('confirmCancelTripBody'),
      confirmLabel: 'Cancelar viagem',
    );
    if (!ok || !context.mounted) return;
    controller.cancelTrip();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final sim = controller.simulation!;
    final running = sim.status == TripStatus.emAndamento;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulação de Trânsito'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => showMessage(
              context,
              'O veículo só sai de um cruzamento com sinal VERDE. Use "Avançar Ciclo" para trocar os semáforos.',
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: SectionCard(
                child: Column(
                  children: [
                    Expanded(
                      child: GraphView(
                        data: controller.data,
                        origin: sim.tripRoute.first,
                        destination: sim.tripRoute.last,
                        blocked: sim.blockedRoads.toSet(),
                        plannedPath: sim.tripRoute,
                        traversedPath: sim.traversed,
                        lights: sim.trafficLights,
                        vehicleAt: sim.vehicleAt,
                      ),
                    ),
                    const Legend(
                      items: [
                        LegendItem('Trecho percorrido', AppColors.green),
                        LegendItem('Rota planejada', AppColors.primary),
                        LegendItem(
                          'Via bloqueada',
                          AppColors.red,
                          dashed: true,
                        ),
                        LegendItem('Via livre', AppColors.road),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 420,
              child: SectionCard(
                child: ListView(
                  children: [
                    const Text(
                      'Estado da viagem',
                      style: TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Chip(
                        label: Text(
                          sim.status.label,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        backgroundColor: const Color(0xFFEAF1FC),
                        side: BorderSide.none,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _stat('Ciclos', '${sim.cycleCount}')),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _stat(
                            'Custo acumulado',
                            '${sim.accumulatedCost} / ${sim.tripCost}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Semáforos',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 2.3,
                      children: [
                        for (final id in controller.data.ids)
                          _light(id, sim.trafficLights[id]!),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (controller.vehicleMessage != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDECEC),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.traffic, color: AppColors.red),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                controller.vehicleMessage!,
                                style: const TextStyle(
                                  color: AppColors.red,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: running ? controller.advanceCycle : null,
                            icon: const Icon(Icons.sync),
                            label: const Text('Avançar Ciclo'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: running
                                ? () => _advanceVehicle(context, controller)
                                : null,
                            icon: const Icon(Icons.directions_car),
                            label: const Text('Avançar Veículo'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Bloqueios ficam desabilitados durante a viagem.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.red,
                        side: const BorderSide(color: AppColors.red),
                      ),
                      onPressed: running
                          ? () => _cancel(context, controller)
                          : null,
                      icon: const Icon(Icons.close),
                      label: const Text('Cancelar viagem'),
                    ),
                    if (!running)
                      TextButton(
                        onPressed: () => Navigator.of(context)
                            .pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) => const HomeScreen(),
                              ),
                              (_) => false,
                            ),
                        child: const Text('Voltar ao Início'),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.muted)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _light(String id, String state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.circle, color: AppColors.light(state), size: 20),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(id, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(
                state,
                style: const TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
