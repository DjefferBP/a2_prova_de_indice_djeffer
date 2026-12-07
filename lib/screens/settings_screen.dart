import 'package:material_ui/material_ui.dart';

import '../controllers/app_controller.dart';
import '../controllers/app_scope.dart';
import '../theme/app_colors.dart';
import '../widgets/confirm_dialog.dart';
import 'session_actions.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _reset(BuildContext context, AppController controller) async {
    final ok = await showConfirmDialog(
      context,
      title: controller.msg('confirmResetTitle'),
      body: controller.msg('confirmResetBody'),
      confirmLabel: 'Reiniciar',
    );
    if (!ok || !context.mounted) return;
    controller.resetSimulation();
    showMessage(context, 'Simulação reiniciada.');
  }

  Future<void> _test(BuildContext context, AppController controller) async {
    final result = await controller.testConnection();
    if (!context.mounted) return;
    showMessage(context, result, error: controller.apiWarning != null);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _title('Simulação'),
          _tile(
            icon: Icons.restart_alt,
            title: 'Reiniciar Simulação',
            subtitle:
                'Desbloqueia as vias, volta os semáforos ao estado inicial e cancela a viagem',
            onTap: () => _reset(context, controller),
          ),
          _title('Histórico'),
          _tile(
            icon: Icons.delete_outline,
            title: 'Limpar Histórico',
            subtitle: 'Remove as viagens salvas (pede confirmação)',
            onTap: () => confirmClearHistory(context),
          ),
          _title('Fonte de dados (API)'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.dns_outlined, color: AppColors.primary),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('URL base: ${controller.api.baseUrl}',
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy)),
                        Text(
                          'GET ${controller.api.endpoint} • tempo limite de ${controller.api.timeout.inSeconds} s • ${controller.sourceLabel}',
                          style: const TextStyle(color: AppColors.muted),
                        ),
                        Text('Último status: ${controller.lastApiStatus}',
                            style: TextStyle(
                                color: controller.apiWarning != null
                                    ? AppColors.red
                                    : AppColors.green,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  controller.loadingApi
                      ? const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(strokeWidth: 3))
                      : OutlinedButton.icon(
                          onPressed: () => _test(context, controller),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Testar conexão'),
                        ),
                ],
              ),
            ),
          ),
          _title('Sessão'),
          _tile(
            icon: Icons.logout,
            title: 'Sair (logout)',
            subtitle: 'Volta para o Login. Não apaga histórico nem simulação salva.',
            color: AppColors.red,
            onTap: () => confirmLogout(context),
          ),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Voltar'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 8),
        child: Text(text,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.muted)),
      );

  Widget _tile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color color = AppColors.primary,
  }) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Icon(icon, color: color),
        title: Text(title,
            style: TextStyle(
                fontWeight: FontWeight.w700,
                color: color == AppColors.red ? color : AppColors.navy)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
