import 'package:material_ui/material_ui.dart';

import '../controllers/app_scope.dart';
import '../widgets/confirm_dialog.dart';
import 'login_screen.dart';

Future<void> confirmLogout(BuildContext context) async {
  final controller = AppScope.read(context);
  final ok = await showConfirmDialog(
    context,
    title: controller.msg('confirmLogoutTitle'),
    body: controller.msg('confirmLogoutBody'),
    confirmLabel: 'Sair',
  );
  if (!ok || !context.mounted) return;
  await controller.logout();
  if (!context.mounted) return;
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (_) => false,
  );
}

Future<bool> confirmClearHistory(BuildContext context) async {
  final controller = AppScope.read(context);
  final ok = await showConfirmDialog(
    context,
    title: controller.msg('confirmClearHistoryTitle'),
    body: controller.msg('confirmClearHistoryBody'),
    confirmLabel: 'Limpar',
  );
  if (ok) controller.clearHistory();
  return ok;
}
