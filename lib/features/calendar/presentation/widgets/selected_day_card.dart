import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_format.dart';
import '../../../../core/design_system/app_theme.dart';
import '../../../../core/design_system/components/luminous_glass_card.dart';
import '../../../../core/design_system/tokens.dart';
import 'calendar_glass.dart';
import 'calendar_header.dart';

/// Luminous glass card for one day: a frosted date pill, then either the
/// scheduled items ([agenda]) or, when the day is free, the 3D illustration,
/// a localized title and subtitle and a glossy `+ New event` button.
class SelectedDayCard extends StatelessWidget {
  const SelectedDayCard({
    super.key,
    required this.dateLabel,
    required this.onNewEvent,
    this.agenda,
  });

  final String dateLabel;
  final VoidCallback onNewEvent;

  /// Scheduled items; null shows the empty state.
  final Widget? agenda;

  @override
  Widget build(BuildContext context) => Directionality(
    // Widget tests may pump this without a Directionality ancestor.
    textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
    child: Builder(builder: _content),
  );

  Widget _content(BuildContext context) {
    return LuminousGlassCard(
      key: const Key('calendarDayCard'),
      accentColor: CalendarColors.tealLight,
      padding: const EdgeInsetsDirectional.fromSTEB(Space.md, Space.md, Space.md, Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: _DatePill(label: dateLabel)),
          const SizedBox(height: Space.sm),
          if (agenda != null) agenda! else _EmptyDay(onNewEvent: onNewEvent),
        ],
      ),
    );
  }
}

class _DatePill extends StatelessWidget {
  const _DatePill({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: FrostedPill(
        minHeight: 40,
        minWidth: 0,
        alpha: 0.7,
        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.xxs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.calendar_today_rounded, size: 20, color: CalendarColors.tealDeep),
            const SizedBox(width: Space.xs),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall?.copyWith(
                  color: CalendarColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyDay extends StatelessWidget {
  const _EmptyDay({required this.onNewEvent});
  final VoidCallback onNewEvent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: const _BlendedArt(),
          ),
        ),
        Text(
          l10n.calendarNoEvents,
          textAlign: TextAlign.center,
          style: context.text.titleLarge?.copyWith(
            color: CalendarColors.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: Space.xxs),
        Text(
          l10n.calendarNoEventsHint,
          textAlign: TextAlign.center,
          style: context.text.bodyMedium?.copyWith(
            color: CalendarColors.ink.withValues(alpha: 0.78),
          ),
        ),
        const SizedBox(height: Space.md),
        Center(
          child: _NewEventButton(label: l10n.eventNew, onTap: onNewEvent),
        ),
      ],
    );
  }
}

/// The empty-state artwork with all four edges faded out, so it melts into
/// the glass card instead of showing a rectangle.
class _BlendedArt extends StatelessWidget {
  const _BlendedArt();

  static const _clear = Color(0x00FFFFFF);
  static const _fade = [_clear, Color(0xFFFFFFFF), Color(0xFFFFFFFF), _clear];
  static const _stops = [0.0, 0.16, 0.84, 1.0];

  @override
  Widget build(BuildContext context) {
    // Directional alignments need the reading direction when the shader is built.
    final dir = Directionality.of(context);
    Widget mask(Widget child, AlignmentGeometry from, AlignmentGeometry to) => ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) => LinearGradient(
        begin: from,
        end: to,
        colors: _fade,
        stops: _stops,
      ).createShader(r, textDirection: dir),
      child: child,
    );
    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 1600 / 893,
        child: mask(
          mask(
            Image.asset(
              CalendarAssets.emptyState,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
              errorBuilder: (_, _, _) => const Icon(
                Icons.event_available_rounded,
                size: 72,
                color: CalendarColors.tealLight,
              ),
            ),
            AlignmentDirectional.centerStart,
            AlignmentDirectional.centerEnd,
          ),
          Alignment.topCenter,
          Alignment.bottomCenter,
        ),
      ),
    );
  }
}

class _NewEventButton extends StatelessWidget {
  const _NewEventButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: const Key('calendarEmptyNewEvent'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.pill),
          child: GlossyTeal(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: Space.xl),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add_rounded, size: 26, color: Colors.white),
                const SizedBox(width: Space.xs),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
