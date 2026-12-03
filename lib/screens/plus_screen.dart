import 'package:flutter/material.dart';

import '../models.dart';
import '../services/mikhmon_service.dart';
import '../theme.dart';
import '../widgets/desktop.dart';
import '../widgets/ui.dart';
import 'abuse_screen.dart';
import 'backup_screen.dart';
import 'cash_screen.dart';
import 'profit_screen.dart';
import 'quick_sale_screen.dart';
import 'announcement_screen.dart';
import 'diagnosis_screen.dart';
import 'hotspot_access_screen.dart';
import 'hotspot_pages_screen.dart';
import 'hotspot_setup_screen.dart';
import 'monitor_screen.dart';
import 'network_screen.dart';
import 'search_screen.dart';
import 'profiles_screen.dart';
import 'security_screen.dart';
import 'single_ticket_screen.dart';
import 'usage_screen.dart';
import 'ticket_layout_screen.dart';
import 'users_screen.dart';

/// Onglet « Plus » : tout ce qui n'est pas dans la barre du bas.
class PlusScreen extends StatelessWidget {
  const PlusScreen({super.key, required this.service, required this.session});

  final MikhmonService service;
  final Session session;

  void _open(BuildContext context, String title, Widget body) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(appBar: AppBar(title: Text(title)), body: body),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget tile(IconData icon, String title, String subtitle, String screenTitle, Widget Function() body) =>
        ListTile(
          leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _open(context, screenTitle, body()),
        );

    final items = <(IconData, String, String, String, Widget Function())>[
      (Icons.search, 'Rechercher un ticket', 'Par code, appareil, montant ou heure de vente', 'Recherche',
          () => SearchScreen(service: service, session: session)),
      (Icons.tune, 'Ticket sur mesure', 'Ajouter un utilisateur : profil, durée, préfixe, code…',
          'Ticket sur mesure', () => SingleTicketScreen(service: service, session: session)),
      (Icons.health_and_safety_outlined, 'Ce ticket ne marche pas', 'Trouver la cause et réparer, ou remplacer',
          'Ce ticket ne marche pas', () => DiagnosisScreen(service: service, session: session)),
      (Icons.bolt, 'Vente rapide', 'Un ticket à envoyer par WhatsApp ou SMS', 'Vente rapide',
          () => QuickSaleScreen(service: service, session: session)),
      (Icons.campaign_outlined, 'Annonce du jour', 'Un message en haut de la page de connexion',
          'Annonce du jour', () => AnnouncementScreen(service: service)),
      (Icons.lock_clock, 'Clôture de caisse', 'Attendu contre encaissé, tickets à vérifier',
          'Clôture de caisse', () => CashScreen(service: service, session: session)),
      (Icons.savings_outlined, 'Bénéfice net', 'Encaissé moins vos coûts du mois', 'Bénéfice net',
          () => ProfitScreen(service: service, session: session)),
      (Icons.shield_outlined, 'Abus et appareils bloqués', 'Tickets partagés, gros consommateurs, liste noire',
          'Abus et appareils bloqués', () => AbuseScreen(service: service)),
      (Icons.tune, 'Profils', 'Prix, limites de temps et de données, vitesse', 'Profils',
          () => ProfilesScreen(service: service, session: session)),
      (Icons.people_outline, 'Utilisateurs', 'Tous les tickets : consommation, prolonger, désactiver',
          'Utilisateurs', () => UsersScreen(service: service, session: session)),
      (Icons.print_outlined, 'Mise en page du ticket', 'Colonnes, logo, rouleau 58/80 mm, aperçu',
          'Mise en page du ticket', () => TicketLayoutScreen(session: session)),
      (Icons.speed, 'Vitesse et équité', 'Bande passante partagée, connexions par appareil',
          'Vitesse et équité', () => NetworkScreen(service: service)),
      (Icons.leaderboard_outlined, 'Qui consomme le plus', 'Débit de chaque client en direct, ralentir ou bloquer',
          'Qui consomme le plus', () => UsageScreen(service: service)),
      (Icons.monitor_heart_outlined, 'Surveillance', 'Processeur, mémoire, trafic en direct',
          'Surveillance', () => MonitorScreen(service: service)),
      (Icons.devices_outlined, 'Appareils (DHCP)', 'Les appareils connus du routeur', 'Appareils',
          () => LeasesScreen(service: service)),
      (Icons.link, 'Hôtes, liaisons IP et cookies', 'Appareils du hotspot, accès sans ticket, appareils bloqués',
          'Hôtes et liaisons IP', () => HotspotAccessScreen(service: service)),
      (Icons.code, 'Pages du hotspot', 'Modifier la page de connexion, d\'état, de déconnexion',
          'Pages du hotspot', () => HotspotPagesScreen(service: service)),
      (Icons.receipt_long_outlined, 'Journal', 'Événements du routeur', 'Journal',
          () => LogScreen(service: service)),
      (Icons.router_outlined, 'Installer un hotspot', 'Équiper un routeur neuf : réseau, hotspot, profils, sécurité',
          'Installer un hotspot', () => HotspotSetupScreen(service: service, session: session)),
      (Icons.backup_outlined, 'Sauvegarde', 'Profils et sauvegarde du routeur', 'Sauvegarde',
          () => BackupScreen(service: service, session: session)),
      (Icons.lock_outline, 'Sécurité et alertes', 'Code de verrouillage, stock bas, notification permanente', 'Sécurité et alertes',
          () => SecurityScreen(session: session)),
    ];

    // Regroupement par thème (indices dans `items`), pour s'y retrouver vite.
    const groups = <(String, List<int>)>[
      ('Ventes et caisse', [3, 1, 0, 5, 6]),
      ('Clients et tickets', [9, 2, 7, 8, 10]),
      ('Réseau et surveillance', [12, 11, 13, 14, 15, 17]),
      ('Page de connexion', [4, 16]),
      ('Routeur et sécurité', [18, 19, 20]),
    ];

    if (isDesktopPlatform) {
      // Ordinateur : cartes en grille, par thème.
      return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final g in groups) ...[
              SectionTitle(g.$1),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (final i in g.$2)
                    SizedBox(
                      width: 340,
                      child: Card(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _open(context, items[i].$4, items[i].$5()),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Icon(items[i].$1, size: 32, color: Theme.of(context).colorScheme.primary),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(items[i].$2, style: Theme.of(context).textTheme.titleMedium),
                                      const SizedBox(height: 4),
                                      Text(items[i].$3, style: Theme.of(context).textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      );
    }

    // Téléphone : liste par thème.
    return ListView(
      padding: const EdgeInsets.only(bottom: Space.lg),
      children: [
        for (final g in groups) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.md),
            child: SectionTitle(g.$1),
          ),
          for (final i in g.$2) tile(items[i].$1, items[i].$2, items[i].$3, items[i].$4, items[i].$5),
        ],
      ],
    );
  }
}
