import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'screens/main_shell.dart';
import 'screens/welcome_screen.dart';
import 'services/app_state.dart';
import 'services/hardware_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HardwareService.instance.initNotifications();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState()..initialize(),
      child: const PinjamInRtApp(),
    ),
  );
}

class PinjamInRtApp extends StatelessWidget {
  const PinjamInRtApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pinjam.In RT',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Consumer<AppState>(
        builder: (context, state, _) {
          if (!state.isInitialized) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return state.isLoggedIn ? const MainShell() : const WelcomeScreen();
        },
      ),
    );
  }
}
