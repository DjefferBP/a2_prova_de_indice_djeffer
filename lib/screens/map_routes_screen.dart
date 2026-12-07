import 'package:material_ui/material_ui.dart';

import '../controllers/app_controller.dart';
import '../controllers/app_scope.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/graph_view.dart';
import '../widgets/legend.dart';
import '../widgets/section_card.dart';
import 'simulation_screen.dart';

class MapRoutesScreen extends StatefulWidget {
  const MapRoutesScreen({super.key});

  @override
  State<MapRoutesScreen> createState() => _MapRoutesScreenState();
}

class _MapRoutesScreenState extends State<MapRoutesScreen> {
  bool _tapSetsOrigin = true;

  void _select(AppController controller, String id, bool origin) {
    final error = origin
        ? controller.setOrigin(id)
        : controller.setDestination(id);
    if (error != null) showMessage(context, error, error: true);
  }

  void _calculate(AppController controller) {
    final route = controller.route;
    showMessage(
      context,
      route == null
          ? controller.msg('routeUnavailable')
          : '${formatPath(route.path)} • Custo ${route.cost}',
      error: route == null,
    );
  }

  void _openTrip(AppController controller) {
    if (!controller.inTrip && !controller.startTrip()) return;
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const SimulationScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final sim = controller.simulation!;
    final route = controller.route;
    final locked = controller.inTrip;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa e Rotas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => showMessage(
              context,
              'Estado: ${sim.status.label} • Toque em um cruzamento para definir ${_tapSetsOrigin ? 'a origem' : 'o destino'}',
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
                    Row(
                      children: [
                        const Text('Toque no mapa define: '),
                        const SizedBox(width: 8),
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(value: true, label: Text('Origem')),
                            ButtonSegment(value: false, label: Text('Destino')),
                          ],
                          selected: {_tapSetsOrigin},
                          onSelectionChanged: locked
                              ? null
                              : (v) => setState(() => _tapSetsOrigin = v.first),
                        ),
                      ],
                    ),
                    Expanded(
                      child: GraphView(
                        data: controller.data,
                        origin: sim.origin,
                        destination: sim.destination,
                        blocked: sim.blockedRoads.toSet(),
                        plannedPath: locked ? sim.tripRoute : route?.path ?? [],
                        onTapNode: locked
                            ? null
                            : (id) => _select(controller, id, _tapSetsOrigin),
                      ),
                    ),
                    const Legend(
                      items: [
                        LegendItem('Rota calculada', AppColors.primary),
                        LegendItem('Via livre', AppColors.road),
                        LegendItem(
                          'Via bloqueada',
                          AppColors.red,
                          dashed: true,
                        ),
                        LegendItem('Origem', AppColors.green, circle: true),
                        LegendItem('Destino', AppColors.red, circle: true),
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
                    Row(
                      children: [
                        Expanded(
                          child: _picker(
                            controller,
                            'Origem',
                            sim.origin,
                            AppColors.green,
                            true,
                            locked,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _picker(
                            controller,
                            'Destino',
                            sim.destination,
                            AppColors.red,
                            false,
                            locked,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => _calculate(controller),
                      icon: const Icon(Icons.alt_route),
                      label: const Text('Calcular Rota'),
                    ),
                    const SizedBox(height: 12),
                    _routeBox(controller, route),
                    const SizedBox(height: 16),
                    const Text(
                      'Bloquear vias',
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
                      childAspectRatio: 2.4,
                      children: [
                        for (final road in controller.data.roads)
                          _roadToggle(
                            controller,
                            road.id,
                            '${road.label} (${road.cost})',
                            locked,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: locked ? null : controller.restoreRoads,
                      icon: const Icon(Icons.restore),
                      label: const Text('Restaurar vias'),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      locked
                          ? 'Bloqueios ficam desabilitados durante a viagem.'
                          : 'Use a lista para bloquear ou desbloquear vias.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: locked || route != null
                          ? () => _openTrip(controller)
                          : null,
                      icon: const Icon(Icons.directions_car),
                      label: Text(locked ? 'Ver viagem' : 'Iniciar Viagem'),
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

  Widget _picker(
    AppController controller,
    String label,
    String value,
    Color color,
    bool origin,
    bool locked,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          key: ValueKey('$label$value'),
          initialValue: value,
          isExpanded: true,
          items: [
            for (final id in controller.data.ids)
              DropdownMenuItem(
                value: id,
                child: Row(
                  children: [
                    Icon(Icons.circle, size: 12, color: color),
                    const SizedBox(width: 8),
                    Text(
                      id,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
          ],
          onChanged: locked
              ? null
              : (id) {
                  if (id != null) _select(controller, id, origin);
                  setState(() {});
                },
        ),
      ],
    );
  }

  Widget _routeBox(AppController controller, route) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1FC),
        borderRadius: BorderRadius.circular(10),
      ),
      child: route == null
          ? Row(
              children: [
                const Icon(Icons.block, color: AppColors.red),
                const SizedBox(width: 8),
                Text(
                  controller.msg('routeUnavailable'),
                  style: const TextStyle(
                    color: AppColors.red,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Rota de menor custo',
                        style: TextStyle(color: AppColors.muted),
                      ),
                      Text(
                        formatPath(route.path),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Custo total',
                      style: TextStyle(color: AppColors.muted),
                    ),
                    Text(
                      '${route.cost}',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _roadToggle(
    AppController controller,
    String id,
    String label,
    bool locked,
  ) {
    final blocked = controller.simulation!.blockedRoads.contains(id);
    return Container(
      padding: const EdgeInsets.only(left: 10),
      decoration: BoxDecoration(
        border: Border.all(color: blocked ? AppColors.red : AppColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: blocked ? AppColors.red : AppColors.text,
              ),
            ),
          ),
          Transform.scale(
            scale: 0.75,
            child: Switch(
              value: blocked,
              activeThumbColor: AppColors.red,
              onChanged: locked ? null : (_) => controller.toggleRoad(id),
            ),
          ),
        ],
      ),
    );
  }
}
