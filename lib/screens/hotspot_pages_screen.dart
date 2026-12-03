import 'dart:convert';

import 'package:flutter/material.dart';

import '../services/mikhmon_service.dart';
import '../util.dart';
import '../widgets/async_body.dart';
import '../widgets/desktop.dart';

/// Pages du hotspot (connexion, état, déconnexion…) : liste puis éditeur.
class HotspotPagesScreen extends StatelessWidget {
  const HotspotPagesScreen({super.key, required this.service});

  final MikhmonService service;

  static const _labels = {
    'login.html': 'Page de connexion',
    'alogin.html': 'Après connexion',
    'status.html': 'Page d\'état',
    'logout.html': 'Déconnexion',
    'flogout.html': 'Déconnexion forcée',
    'error.html': 'Erreur',
    'redirect.html': 'Redirection',
    'rlogin.html': 'Reconnexion',
    'radvert.html': 'Publicité',
  };

  @override
  Widget build(BuildContext context) {
    return AsyncBody<List<HotspotPageInfo>>(
      load: service.hotspotPages,
      builder: (context, pages, reload) {
        if (pages.isEmpty) {
          return const EmptyList('Aucune page trouvée dans le dossier du hotspot du routeur.');
        }
        return ContentWidth(
          maxWidth: 820,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text('Une copie de l\'original est faite avant la première modification '
                    'et peut être rétablie à tout moment.'),
              ),
              for (final p in pages)
                ListTile(
                  leading: const Icon(Icons.code),
                  title: Text(_labels[p.fileName] ?? p.fileName),
                  subtitle: Text('${p.fileName} · ${p.size} octets'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => HotspotPageEditor(service: service, name: p.name),
                    ));
                    await reload();
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Éditeur de texte d'une page du hotspot.
class HotspotPageEditor extends StatefulWidget {
  const HotspotPageEditor({super.key, required this.service, required this.name});

  final MikhmonService service;
  final String name;

  @override
  State<HotspotPageEditor> createState() => _HotspotPageEditorState();
}

class _HotspotPageEditorState extends State<HotspotPageEditor> {
  final _text = TextEditingController();
  HotspotPage? _page;
  Object? _error;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final page = await widget.service.readHotspotPage(widget.name);
      if (!mounted) return;
      _text.text = page.contents;
      setState(() {
        _page = page;
        _busy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _busy = false;
      });
    }
  }

  int get _bytes => utf8.encode(_text.text).length;
  bool get _changed => _page != null && _text.text != _page!.contents;

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await widget.service.saveHotspotPage(widget.name, _text.text);
      if (!mounted) return;
      showMessage(context, 'Page enregistrée.');
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, describeError(e));
    }
  }

  Future<void> _restore() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: const Text('Remettre la page d\'origine ? Vos modifications seront perdues.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Rétablir')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.service.restoreHotspotPage(widget.name);
      if (!mounted) return;
      showMessage(context, 'Page d\'origine rétablie.');
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, describeError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = _page;
    final tooBig = _bytes > MikhmonService.pageMaxBytes;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name.substring(widget.name.lastIndexOf('/') + 1)),
        actions: [
          if (page != null && page.hasBackup)
            IconButton(
              tooltip: 'Rétablir l\'original',
              icon: const Icon(Icons.restore),
              onPressed: _busy ? null : _restore,
            ),
          if (page != null && page.readable)
            IconButton(
              tooltip: 'Enregistrer',
              icon: const Icon(Icons.save_outlined),
              onPressed: _busy || !_changed || tooBig ? null : _save,
            ),
        ],
      ),
      body: _busy && page == null
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(describeError(_error!), textAlign: TextAlign.center),
                  ),
                )
              : page != null && !page.readable
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Le routeur ne laisse pas lire cette page (fichier trop grand) : '
                            'elle ne peut pas être modifiée depuis l\'application.',
                            textAlign: TextAlign.center),
                      ),
                    )
                  : ContentWidth(
                      maxWidth: 900,
                      child: Column(
                        children: [
                          if (_busy) const LinearProgressIndicator(),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: TextField(
                                controller: _text,
                                enabled: !_busy,
                                maxLines: null,
                                expands: true,
                                textAlignVertical: TextAlignVertical.top,
                                autocorrect: false,
                                enableSuggestions: false,
                                keyboardType: TextInputType.multiline,
                                style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                                decoration: const InputDecoration(border: OutlineInputBorder()),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '$_bytes / ${MikhmonService.pageMaxBytes} octets'
                                '${tooBig ? ' : trop long pour être enregistré' : ''}',
                                style: TextStyle(color: tooBig ? Theme.of(context).colorScheme.error : null),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
    );
  }
}
