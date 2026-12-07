import 'package:a2_prova_de_indice_djeffer/controllers/app_scope.dart';
import 'package:a2_prova_de_indice_djeffer/screens/home_screen.dart';
import 'package:a2_prova_de_indice_djeffer/screens/login_screen.dart';
import 'package:a2_prova_de_indice_djeffer/theme/app_colors.dart';
import 'package:a2_prova_de_indice_djeffer/widgets/brand_title.dart';
import 'package:material_ui/material_ui.dart';

class SplashScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    _start();
    super.initState();
  }

  Future<void> _start() async {
    final controller = AppScope.read(context);
    await Future.wait([
      controller.init(),
      Future.delayed(const Duration(seconds: 2)),
    ]);

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            controller.user != null ? HomeScreen() : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/simbolo.png', height: 180),
            const SizedBox(height: 12),
            const BrandTitle(size: 48),
            const SizedBox(height: 8),

            const Text(
              'Sistema Inteligente de Mobilidade Urbana',
              style: TextStyle(fontSize: 22, color: AppColors.muted),
            ),
            const SizedBox(height: 40),
            const SizedBox(
              width: 320,
              child: LinearProgressIndicator(minHeight: 6),
            ),

            const Text(
              'Carregando...',
              style: TextStyle(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
