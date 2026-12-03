import 'package:flutter/material.dart';

import '../theme.dart';

/// Sens d'un état : toujours signalé par une icône et un texte, jamais par la
/// couleur seule (daltonisme, écran au soleil).
enum Tone { neutral, success, warning, danger, info }

({Color fg, Color bg}) toneColors(BuildContext context, Tone tone) {
  final c = context.appColors;
  final s = Theme.of(context).colorScheme;
  switch (tone) {
    case Tone.success:
      return (fg: c.onSuccessContainer, bg: c.successContainer);
    case Tone.warning:
      return (fg: c.onWarningContainer, bg: c.warningContainer);
    case Tone.danger:
      return (fg: s.onErrorContainer, bg: s.errorContainer);
    case Tone.info:
      return (fg: c.onInfoContainer, bg: c.infoContainer);
    case Tone.neutral:
      return (fg: s.onSurfaceVariant, bg: s.surfaceContainerHighest);
  }
}

/// Couleur de premier plan d'un état, pour une icône ou un texte posé sur la surface.
Color toneForeground(BuildContext context, Tone tone) {
  final c = context.appColors;
  final s = Theme.of(context).colorScheme;
  switch (tone) {
    case Tone.success:
      return c.success;
    case Tone.warning:
      return c.warning;
    case Tone.danger:
      return s.error;
    case Tone.info:
      return c.info;
    case Tone.neutral:
      return s.onSurfaceVariant;
  }
}

/// Petite pastille d'état : icône + texte.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.tone, this.icon});

  final String label;
  final Tone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = toneColors(context, tone);
    return DecoratedBox(
      decoration: BoxDecoration(color: colors.bg, borderRadius: BorderRadius.circular(999)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: colors.fg),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: colors.fg, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bandeau d'information, d'avertissement ou d'erreur, avec icône.
class InfoBanner extends StatelessWidget {
  const InfoBanner({super.key, required this.text, this.tone = Tone.info, this.icon, this.margin});

  final String text;
  final Tone tone;
  final IconData? icon;
  final EdgeInsetsGeometry? margin;

  static IconData _defaultIcon(Tone t) => switch (t) {
        Tone.success => Icons.check_circle_outline,
        Tone.warning => Icons.warning_amber_rounded,
        Tone.danger => Icons.error_outline,
        Tone.info => Icons.info_outline,
        Tone.neutral => Icons.info_outline,
      };

  @override
  Widget build(BuildContext context) {
    final colors = toneColors(context, tone);
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: colors.bg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? _defaultIcon(tone), color: colors.fg),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: TextStyle(color: colors.fg, height: 1.4))),
        ],
      ),
    );
  }
}

/// Titre de section dans une liste ou un formulaire.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Space.md, bottom: Space.sm),
      child: Row(
        children: [
          Expanded(child: Semantics(header: true, child: Text(text, style: Theme.of(context).textTheme.titleMedium))),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// État vide : une icône, une phrase claire et, si possible, l'action suivante.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.message, this.icon = Icons.inbox_outlined, this.action});

  final String message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: scheme.onSurfaceVariant),
            const SizedBox(height: Space.md),
            Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
            if (action != null) ...[const SizedBox(height: Space.md), action!],
          ],
        ),
      ),
    );
  }
}
