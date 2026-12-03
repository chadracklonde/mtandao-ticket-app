import 'package:flutter/material.dart';

import '../models.dart';
import '../services/mikhmon_service.dart';
import '../util.dart';
import '../widgets/async_body.dart';
import '../widgets/desktop.dart';
import '../widgets/ui.dart';

/// Appareils du hotspot : hôtes, liaisons IP (sans authentification, bloqués)
/// et cookies de reconnexion automatique.
class HotspotAccessScreen extends StatelessWidget {
  const HotspotAccessScreen({super.key, required this.service});

  final MikhmonService service;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const TabBar(tabs: [
            Tab(text: 'Hôtes'),
            Tab(text: 'Liaisons IP'),
            Tab(text: 'Cookies'),
          ]),
          Expanded(
            child: TabBarView(
              children: [
                _HostsTab(service: service),
                _BindingsTab(service: service),
                _CookiesTab(service: service),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _run(BuildContext context, Future<void> Function() action, Future<void> Function() reload,
    String done) async {
  try {
    await action();
    await reload();
    if (context.mounted) showMessage(context, done);
  } catch (e) {
    if (context.mounted) showMessage(context, describeError(e));
  }
}

Future<bool> _confirm(BuildContext context, String text, String action) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: Text(text),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(action)),
      ],
    ),
  );
  return ok == true;
}

class _HostsTab extends StatelessWidget {
  const _HostsTab({required this.service});
  final MikhmonService service;

  static String _label(String status) => switch (status) {
        'authorized' => 'Connecté',
        'bypassed' => 'Sans authentification',
        _ => 'Non connecté',
      };

  @override
  Widget build(BuildContext context) {
    return AsyncBody<List<HotspotHost>>(
      load: service.hotspotHosts,
      builder: (context, hosts, reload) {
        if (hosts.isEmpty) return const EmptyList('Aucun appareil vu par le hotspot.');
        return ContentWidth(
          maxWidth: 820,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: hosts.length,
            itemBuilder: (context, i) {
              final h = hosts[i];
              return ListTile(
                leading: Icon(h.status == 'authorized' ? Icons.wifi : Icons.devices_outlined),
                title: Text(h.mac.isEmpty ? h.address : '${h.mac} · ${h.address}'),
                subtitle: Text([
                  _label(h.status),
                  if (h.uptime.isNotEmpty) h.uptime,
                  if (h.bytesIn + h.bytesOut > 0) formatBytes(h.bytesIn + h.bytesOut),
                  if (h.comment.isNotEmpty) h.comment,
                ].join(' · ')),
                trailing: IconButton(
                  tooltip: 'Retirer de la liste',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    if (await _confirm(context, 'Retirer ${h.mac.isEmpty ? h.address : h.mac} de la liste des hôtes ?',
                        'Retirer')) {
                      if (context.mounted) {
                        await _run(context, () => service.removeHost(h.id), reload, 'Hôte retiré.');
                      }
                    }
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _BindingsTab extends StatelessWidget {
  const _BindingsTab({required this.service});
  final MikhmonService service;

  static String _label(String type) => switch (type) {
        'bypassed' => 'Sans authentification',
        'blocked' => 'Bloqué',
        _ => 'Normal',
      };

  Future<void> _add(BuildContext context, Future<void> Function() reload) async {
    final mac = TextEditingController();
    final ip = TextEditingController();
    final note = TextEditingController();
    var type = 'bypassed';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Nouvelle liaison IP'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: mac,
                  autocorrect: false,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                      labelText: 'Adresse MAC', hintText: 'AA:BB:CC:11:22:33', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ip,
                  autocorrect: false,
                  decoration: const InputDecoration(
                      labelText: 'Adresse IP (facultatif)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Type', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'bypassed', child: Text('Sans authentification')),
                    DropdownMenuItem(value: 'blocked', child: Text('Bloqué')),
                    DropdownMenuItem(value: 'regular', child: Text('Normal')),
                  ],
                  onChanged: (v) => setState(() => type = v ?? 'bypassed'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: note,
                  decoration: const InputDecoration(labelText: 'Note (facultatif)', border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Ajouter')),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    await _run(
        context,
        () => service.addIpBinding(mac: mac.text, address: ip.text, type: type, comment: note.text),
        reload,
        'Liaison ajoutée.');
  }

  @override
  Widget build(BuildContext context) {
    return AsyncBody<List<IpBinding>>(
      load: service.ipBindings,
      builder: (context, items, reload) => ContentWidth(
        maxWidth: 820,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _add(context, reload),
                icon: const Icon(Icons.add),
                label: const Text('Ajouter'),
              ),
            ),
            if (items.isEmpty)
              const Padding(padding: EdgeInsets.all(24), child: EmptyState(message: 'Aucune liaison IP.', icon: Icons.link_off)),
            for (final b in items)
              ListTile(
                leading: Icon(b.type == 'blocked' ? Icons.block : Icons.link),
                title: Text([b.mac, b.address].where((e) => e.isNotEmpty).join(' · ')),
                subtitle: Text([_label(b.type), if (b.comment.isNotEmpty) b.comment].join(' · ')),
                trailing: IconButton(
                  tooltip: 'Supprimer',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    if (await _confirm(context, 'Supprimer cette liaison ?', 'Supprimer')) {
                      if (context.mounted) {
                        await _run(context, () => service.removeIpBinding(b.id), reload, 'Liaison supprimée.');
                      }
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CookiesTab extends StatelessWidget {
  const _CookiesTab({required this.service});
  final MikhmonService service;

  @override
  Widget build(BuildContext context) {
    return AsyncBody<List<HotspotCookie>>(
      load: service.hotspotCookies,
      builder: (context, items, reload) {
        if (items.isEmpty) return const EmptyList('Aucun cookie de connexion.');
        return ContentWidth(
          maxWidth: 820,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final c = items[i];
              return ListTile(
                leading: const Icon(Icons.cookie_outlined),
                title: Text(c.user.isEmpty ? c.mac : c.user),
                subtitle: Text([
                  if (c.mac.isNotEmpty && c.user.isNotEmpty) c.mac,
                  if (c.expiresIn.isNotEmpty) 'expire dans ${c.expiresIn}',
                ].join(' · ')),
                trailing: IconButton(
                  tooltip: 'Supprimer',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _run(context, () => service.removeCookie(c.id), reload, 'Cookie supprimé.'),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
