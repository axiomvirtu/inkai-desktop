import 'package:flutter/material.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:window_manager/window_manager.dart';
import 'core/auth/app_session.dart';
import 'core/providers/auth_provider.dart';
import 'core/config/role_features.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_wizard_screen.dart';
import 'features/auth/screens/pending_approval_screen.dart';
import 'features/dashboard/data/payment_store.dart';
import 'features/dashboard/screens/main_navigation_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Setup Window Manager untuk menghilangkan title bar default di Windows/Desktop
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    await windowManager.ensureInitialized();
    WindowOptions windowOptions = const WindowOptions(
      size: Size(1280, 720),
      minimumSize: Size(800, 600),
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.hidden, // Sembunyikan default title bar
    );
    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  await AuthProvider.instance.tryRestoreSession();
  await PaymentStore.instance.loadFromCloud();
  runApp(const KarateApp());
}

class KarateApp extends StatelessWidget {
  const KarateApp({super.key});

  String get _initialRoute =>
      AuthProvider.instance.isAuthenticated ? '/dashboard' : '/';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'INKAI Management System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: _initialRoute,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (_) => const LoginScreen());
          case '/register':
            return MaterialPageRoute(builder: (_) => const RegisterWizardScreen());
          case '/pending-approval':
            return MaterialPageRoute(builder: (_) => const PendingApprovalScreen());
          case '/dashboard':
            final role = settings.arguments as AppRole? ?? AppSession.role;
            return MaterialPageRoute(
              builder: (_) => MainNavigationShell(role: role),
            );
          default:
            return MaterialPageRoute(builder: (_) => const LoginScreen());
        }
      },
    );
  }
}
