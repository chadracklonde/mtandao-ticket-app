import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/live_notification.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/sessions_screen.dart';
import 'screens/cloud_access_screen.dart';
import 'services/cloud_config.dart';
import 'theme.dart';
import 'widgets/desktop.dart';
import 'widgets/lock_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LiveNotification.initPort();
  await CloudConfig.initialize();
  runApp(const MtandaoApp());
}

class CloudAuthGate extends StatelessWidget {
  const CloudAuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: CloudConfig.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = CloudConfig.client.auth.currentSession;
        return session == null ? const CloudAccessScreen() : const CloudSitesScreen();
      },
    );
  }
}

class MtandaoApp extends StatelessWidget {
  const MtandaoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mtandao Ticket',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      // Téléphone : le contenu garde une largeur de téléphone large, centrée.
      // Ordinateur (Windows, macOS) : toute la fenêtre est utilisée, la mise en
      // page s'adapte (barre latérale, colonnes).
      builder: (context, child) => LockGate(
        child: isDesktopPlatform
            ? child!
            : ColoredBox(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: child,
                  ),
                ),
              ),
      ),
      home: CloudConfig.isConfigured ? const CloudAuthGate() : const SessionsScreen(),
    );
  }
}
