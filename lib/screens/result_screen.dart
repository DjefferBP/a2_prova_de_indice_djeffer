import 'package:material_ui/material_ui.dart';

import '../controllers/app_scope.dart';
import '../theme/app_colors.dart';
import '../widgets/section_card.dart';
import 'home_screen.dart';
import 'map_routes_screen.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final sim = controller.simulation!;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Resultado da Simulação'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7F6EC),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 34,
                        backgroundColor: AppColors.green,
                        child: Icon(Icons.check, color: Colors.white, size: 40),
                      ),
                      const SizedBox(width: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller.msg('tripCompleted'),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                            ),
                          ),
                          const Text(
                            'O veículo chegou ao destino.',
                            style: TextStyle(color: AppColors.muted),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _box('Origem', sim.tripRoute.firstOrNull ?? "Sem dados"),
                    _box('Destino', sim.tripRoute.lastOrNull ?? "Sem dados"),
                    _box('Custo total', '${sim.accumulatedCost}'),
                    _box('Ciclos usados', '${sim.cycleCount}'),
                  ],
                ),
                const SizedBox(height: 16),
                SectionCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sequência percorrida',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          for (var i = 0; i < sim.traversed.length; i++) ...[
                            if (i > 0)
                              const Icon(
                                Icons.arrow_forward,
                                color: AppColors.muted,
                              ),
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: AppColors.primary,
                              child: CircleAvatar(
                                radius: 21,
                                backgroundColor: Colors.white,
                                child: Text(
                                  sim.traversed[i],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.navy,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          controller.newSimulation();

                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) => const MapRoutesScreen(),
                            ),
                            (route) => route.isFirst,
                          );
                        },
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Nova Simulação'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context)
                            .pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) => const HomeScreen(),
                              ),
                              (_) => false,
                            ),
                        icon: const Icon(Icons.home_outlined),
                        label: const Text('Voltar ao Início'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _box(String label, String value) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: SectionCard(
          child: Column(
            children: [
              Text(label, style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
