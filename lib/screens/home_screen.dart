import 'package:material_ui/material_ui.dart';

import '../controllers/app_controller.dart';
import '../controllers/app_scope.dart';
import '../models/trip_status.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import '../widgets/brand_title.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/section_card.dart';
import 'history_screen.dart';
import 'map_routes_screen.dart';
import 'session_actions.dart';
import 'settings_screen.dart';
import 'simulation_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => AppScope.read(context).loadFromApi(),
    );
  }

  Future<void> _start(AppController controller) async {
    if (controller.hasSavedSimulation) {
      final ok = await showConfirmDialog(
        context,
        title: controller.msg('confirmReplaceSimulationTitle'),
        body: controller.msg('confirmReplaceSimulationBody'),
        confirmLabel: 'Substituir',
      );
      if (!ok || !mounted) return;
    }
    controller.newSimulation();
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const MapRoutesScreen()));
  }

  void _continue(AppController controller) {
    final navigator = Navigator.of(context);
    navigator.push(MaterialPageRoute(builder: (_) => const MapRoutesScreen()));
    if (controller.simulation!.status == TripStatus.emAndamento) {
      navigator.pushReplacement(
        MaterialPageRoute(builder: (_) => const SimulationScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Row(
                children: [
                  Image.asset('assets/images/simbolo.png', height: 44),
                  const SizedBox(width: 10),
                  const BrandTitle(size: 22),
                  const Spacer(),
                  const Icon(Icons.person_outline, color: AppColors.text),
                  const SizedBox(width: 6),
                  Text(
                    controller.user ?? '',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 16),
                  OutlinedButton.icon(
                    onPressed: () => confirmLogout(context),
                    icon: const Icon(Icons.logout),
                    label: const Text('Sair'),
                  ),
                ],
              ),
            ),
            if (controller.loadingApi)
              const LinearProgressIndicator(minHeight: 3),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  if (controller.loadingApi)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 10),
                          Text(controller.msg('apiLoading')),
                        ],
                      ),
                    ),
                  if (controller.apiWarning != null) _warning(controller),
                  Row(
                    children: [
                      Expanded(
                        child: _MenuCard(
                          icon: Icons.play_arrow_rounded,
                          title: 'Iniciar Simulação',
                          subtitle:
                              'Nova viagem com origem ${controller.data.defaultOrigin} e destino ${controller.data.defaultDestination}',
                          highlight: true,
                          onTap: () => _start(controller),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _MenuCard(
                          icon: Icons.replay,
                          title: 'Continuar Simulação',
                          subtitle: controller.hasSavedSimulation
                              ? '${controller.simulation!.origin} → ${controller.simulation!.destination} • ${controller.simulation!.status.label}'
                              : controller.msg('noSavedSimulation'),
                          onTap: controller.hasSavedSimulation
                              ? () => _continue(controller)
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _MenuCard(
                          icon: Icons.history,
                          title: 'Histórico',
                          subtitle: 'Últimas 5 viagens concluídas',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const HistoryScreen(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _MenuCard(
                          icon: Icons.settings_outlined,
                          title: 'Configurações',
                          subtitle: 'Reiniciar, histórico, API e sessão',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _networkData(controller),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _warning(AppController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.warning,
        border: Border.all(color: AppColors.warningBorder),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.warningText),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.apiWarning!,
                  style: const TextStyle(
                    color: AppColors.warningText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${controller.sourceLabel} • Última tentativa: ${formatTime(controller.lastAttempt!)}',
                  style: const TextStyle(
                    color: AppColors.warningText,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: controller.loadingApi
                ? null
                : () => controller.loadFromApi(),
            icon: const Icon(Icons.refresh, color: AppColors.muted),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: AppColors.muted, width: 1),
            ),
            label: const Text(
              'Tentar novamente',
              style: TextStyle(color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _networkData(AppController controller) {
    final blocked = controller.simulation?.blockedRoads.length ?? 0;
    final ids = controller.data.ids;
    Widget item(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
    return SectionCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dados da malha',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              item('Cruzamentos', '${ids.length} (${ids.first} a ${ids.last})'),
              item('Vias', '${controller.data.roads.length}'),
              item('Vias bloqueadas', '$blocked'),
              item('Fonte', controller.sourceLabel.replaceFirst('Fonte: ', '')),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            controller.sourceLabel,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool highlight;
  final VoidCallback? onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.highlight = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final color = enabled ? AppColors.navy : AppColors.muted;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: highlight && enabled
                        ? AppColors.primary
                        : const Color(0xFFE8EDF5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    size: 34,
                    color: highlight && enabled ? Colors.white : color,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: highlight && enabled
                              ? AppColors.primary
                              : color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
