// Small pieces every screen uses: the Talqin mark, the page's soft emerald glow, cards, pills and notes, a dot for
// numbers on their way, and a list that says there is more of it below.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:path_drawing/path_drawing.dart';

import '../../data/mushafs.dart' show MushafKind;
import '../../l10n/app_localizations.dart';
import '../drawings.dart';
import '../mushaf/ornaments.dart';
import '../theme.dart';

final _logoDots = parseSvgPathData(logoDots + logoInner);
final _logoSwoosh = parseSvgPathData(logoSwoosh);

/// The Talqin mark.
class TalqinMark extends StatelessWidget {
  final double size;
  final Color? color;
  const TalqinMark({super.key, this.size = 24, this.color});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _MarkPainter(color ?? context.colors.primary));
}

class _MarkPainter extends CustomPainter {
  final Color color;
  _MarkPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200, size.height / 200);
    final p = Paint()..color = color;
    canvas.drawPath(_logoDots, p);
    canvas.drawPath(_logoSwoosh, p);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color;
}

/// The mark in its emerald tile, as in the web page's header.
class LogoTile extends StatelessWidget {
  final double size;
  const LogoTile({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.32),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Palette.emerald600, Palette.emerald800],
          ),
          boxShadow: [BoxShadow(color: Palette.emerald900.withValues(alpha: 0.22), blurRadius: 14, offset: const Offset(0, 6))],
        ),
        alignment: Alignment.center,
        child: TalqinMark(size: size * 0.58, color: Colors.white),
      );
}

/// The mark alone in an emerald gradient, with a soft glow behind it (the dashboard's header).
class LogoMark extends StatelessWidget {
  final double size;
  const LogoMark({super.key, this.size = 34});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final colors = dark ? const [Palette.emerald300, Palette.emerald500] : const [Palette.emerald500, Palette.emerald800];
    return Container(
      width: size * 1.5,
      height: size * 1.5,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [colors.first.withValues(alpha: dark ? 0.16 : 0.14), colors.first.withValues(alpha: 0)]),
      ),
      alignment: Alignment.center,
      child: ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (r) => LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors).createShader(r),
        child: TalqinMark(size: size, color: Colors.white),
      ),
    );
  }
}

/// The page background: a soft emerald glow on near-white (or deep green-black).
class Backdrop extends StatelessWidget {
  final Widget child;
  const Backdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(color: c.page),
      child: Stack(children: [
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.9, -1.1),
                  radius: 1.1,
                  colors: [c.glow1, c.glow1.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-1.1, -0.45),
                  radius: 0.9,
                  colors: [c.glow2, c.glow2.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
        ),
        child,
      ]),
    );
  }
}

/// A white card with a soft border and shadow (.card on the web page).
/// A small dot that fades in and out: numbers on their way (a long history's statistics being added up).
class LoadingDot extends StatefulWidget {
  final double size;
  const LoadingDot({super.key, this.size = 8});

  @override
  State<LoadingDot> createState() => _LoadingDotState();
}

class _LoadingDotState extends State<LoadingDot> with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700), lowerBound: 0.25)
    ..repeat(reverse: true);

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _fade,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(color: context.colors.primary, shape: BoxShape.circle),
        ),
      );
}

/// [child] once [ready]; until then its room kept empty (so that nothing moves), with a [LoadingDot] there ([dot]: one
/// a card, the other lines just empty).
class Pending extends StatelessWidget {
  final bool ready, dot;
  final Widget child;
  const Pending({super.key, required this.ready, required this.child, this.dot = true});

  @override
  Widget build(BuildContext context) => ready
      ? child
      : Stack(alignment: AlignmentDirectional.centerStart, children: [
          Visibility(visible: false, maintainSize: true, maintainAnimation: true, maintainState: true, child: child),
          if (dot) const LoadingDot(),
        ]);
}

class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double radius;

  const SoftCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(16),
      this.onTap,
      this.color,
      this.borderColor,
      this.radius = 20});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: borderColor ?? CardOutline.of(context) ?? c.line));
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        color: color ?? c.card,
        shadows: dark
            ? const []
            : const [
                BoxShadow(color: Color(0x0A101828), blurRadius: 2, offset: Offset(0, 1)),
                BoxShadow(color: Color(0x0F101828), blurRadius: 3, offset: Offset(0, 1)),
              ],
      ),
      child: Material(
        type: MaterialType.transparency,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? Padding(padding: padding, child: child) : InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

/// The outline of the [SoftCard]s inside it (the home's parts: each in its colour).
class CardOutline extends InheritedWidget {
  final Color color;
  const CardOutline({super.key, required this.color, required super.child});

  static Color? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<CardOutline>()?.color;

  @override
  bool updateShouldNotify(CardOutline old) => old.color != color;
}

/// A small rounded label.
class Pill extends StatelessWidget {
  final Widget child;
  final Color background;
  final Color foreground;
  final Widget? leading;
  final EdgeInsetsGeometry padding;

  const Pill(
      {super.key,
      required this.child,
      required this.background,
      required this.foreground,
      this.leading,
      this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6)});

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: foreground, fontSize: 13, height: 1.3),
          child: IconTheme.merge(
            data: IconThemeData(color: foreground, size: 15),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (leading != null) ...[leading!, const SizedBox(width: 6)],
              Flexible(child: child),
            ]),
          ),
        ),
      );
}

/// A small dot in the colour of what goes on (still: nothing on the reciting screens moves for nothing).
class StatusDot extends StatelessWidget {
  final Color color;
  const StatusDot({super.key, required this.color});

  @override
  Widget build(BuildContext context) =>
      Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

enum NoteKind { warn, info, danger, success }

/// A note with an icon: the AI warning (amber), an explanation (sky), an error (red), good news (emerald).
class Note extends StatelessWidget {
  final NoteKind kind;
  final Widget child;
  final IconData? icon;
  final Widget? action;
  final VoidCallback? onClose; // a close button at its end

  const Note({super.key, required this.kind, required this.child, this.icon, this.action, this.onClose});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, line, fg, ic) = switch (kind) {
      NoteKind.warn => (c.warnBg, c.warnLine, c.warnText, c.warnIcon),
      NoteKind.info => (c.infoBg, c.infoBg, c.infoText, c.infoText),
      NoteKind.danger => (c.dangerBg, c.dangerBg, c.dangerText, c.danger),
      NoteKind.success => (c.primarySoft, c.primarySoft, c.primaryText, c.primary),
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
              icon ??
                  switch (kind) {
                    NoteKind.warn => Icons.info_outline_rounded,
                    NoteKind.info => Icons.lightbulb_outline_rounded,
                    NoteKind.danger => Icons.error_outline_rounded,
                    NoteKind.success => Icons.check_circle_outline_rounded,
                  },
              color: ic,
              size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: DefaultTextStyle.merge(
            style: TextStyle(color: fg, fontSize: 14, height: 1.6),
            child: action == null
                ? child
                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [child, const SizedBox(height: 8), action!]),
          ),
        ),
        if (onClose != null)
          IconButton(
            onPressed: onClose,
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: Icon(Icons.close_rounded, size: 18, color: fg),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 28, height: 28),
          ),
      ]),
    );
  }
}

/// [question] asked before something is recorded for the reader (a tap by mistake): true once they choose [yes].
Future<bool> askYes(BuildContext context, String question, String yes) async {
  final t = AppLocalizations.of(context);
  final r = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(question),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(t.cancel)),
        FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(yes)),
      ],
    ),
  );
  return r ?? false;
}

/// A section's heading in a list: dark, apart from the grey text under it.
class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 6, top: 18, bottom: 8),
        child: Text(text,
            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: context.colors.text)),
      );
}

/// A step's number on a page read in order (1, 2, 3...): a green disc ([muted]: a step not reached yet, its ring
/// only; [onColor]: on a green button, white with green figures).
class StepNumber extends StatelessWidget {
  final int n;
  final double size;
  final bool muted, onColor;
  const StepNumber(this.n, {super.key, this.size = 26, this.muted = false, this.onColor = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = onColor
        ? (Colors.white, c.primary)
        : muted
            ? (Colors.transparent, c.faint)
            : (c.primary, Colors.white);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle, border: muted ? Border.all(color: c.faint, width: 1.5) : null),
      child: Text('$n',
          style: TextStyle(fontSize: size * 0.52, fontWeight: FontWeight.w700, color: fg, height: 1.1)),
    );
  }
}

/// A numbered step's title on a page read in order, with a line under it if need be.
class StepHeader extends StatelessWidget {
  final int n;
  final String title;
  final String? help;
  const StepHeader(this.n, this.title, {super.key, this.help});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(2, 20, 2, 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        StepNumber(n, size: 28),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(title, style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: c.text, height: 1.3)),
            ),
            if (help != null) Text(help!, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.5)),
          ]),
        ),
      ]),
    );
  }
}

/// A surah's number in a little eight-pointed star (as the Mushaf's ayah ornaments).
class NumberBadge extends StatelessWidget {
  final int n;
  final double size;
  const NumberBadge(this.n, {super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox.square(dimension: size, child: CustomPaint(painter: _BadgePainter(n, c.ayahMark, c.primarySoft)));
  }
}

/// The number in the Mushaf's ayah sign (ornaments.dart), as tall as the badge.
class _BadgePainter extends CustomPainter {
  final int n;
  final Color color, fill;
  _BadgePainter(this.n, this.color, this.fill);

  @override
  void paint(Canvas canvas, Size size) {
    final signSize = size.height / ayahSignHeight;
    paintAyahMark(canvas, size.center(Offset(0, -0.015 * signSize)), signSize, n, color, fill: fill);
  }

  @override
  bool shouldRepaint(_BadgePainter old) => old.n != n || old.color != color || old.fill != fill;
}

/// What a dashboard card as wide as the page, or a row of a list in one, shows: its icon (or ring) drawn at 40, its title
/// (with a [badge] at the line's other end) and a line under it, and an arrow at the end (or [trailing]).
class DashRow extends StatelessWidget {
  final Widget leading;
  final String title;
  final Widget subtitle;
  final Widget? badge, trailing;
  final bool muted; // not open yet: its title softer
  const DashRow(
      {super.key,
      required this.leading,
      required this.title,
      required this.subtitle,
      this.badge,
      this.trailing,
      this.muted = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final name = Text(title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: muted ? c.soft : c.text, height: 1.35));
    return Row(children: [
      SizedBox.square(dimension: 40, child: FittedBox(child: leading)),
      const SizedBox(width: 12),
      Expanded(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (badge == null)
            name
          else // beside the title, or under it where there is no room
            SizedBox(
              width: double.infinity,
              child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 2,
                  children: [name, badge!]),
            ),
          const SizedBox(height: 2),
          DefaultTextStyle.merge(style: TextStyle(fontSize: 12, color: c.soft, height: 1.45), child: subtitle),
        ]),
      ),
      if (badge == null) ...[
        const SizedBox(width: 10),
        trailing ?? Icon(Icons.chevron_right_rounded, size: 22, color: c.primary),
      ],
    ]);
  }
}

/// A dashed outline with rounded corners: what is not open yet.
class DashedOutline extends CustomPainter {
  final Color color;
  final double radius;
  const DashedOutline({required this.color, this.radius = 20});

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
      dashPath(Path()..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(0.5), Radius.circular(radius))),
          dashArray: CircularIntervalList([4.0, 3.0])),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1);

  @override
  bool shouldRepaint(DashedOutline old) => old.color != color || old.radius != radius;
}

/// A dashboard tile, two to a row (or one as wide as the page: [wide], a [DashRow]): what it shows at the top (an icon, or a ring), its title and a line or two; a lock
/// in the corner when the reader's plan does not open it.
class DashTile extends StatelessWidget {
  final Widget leading;
  final String title;
  final Widget subtitle;
  final VoidCallback onTap;
  final bool locked;
  final bool compact; // small: its icon beside one line of title and one of subtitle (the lock in the subtitle)
  final bool wide;
  const DashTile(
      {super.key,
      required this.leading,
      required this.title,
      required this.subtitle,
      required this.onTap,
      this.locked = false,
      this.compact = false,
      this.wide = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (wide) {
      return SoftCard(
        onTap: onTap,
        padding: const EdgeInsets.all(12),
        child: DashRow(leading: leading, title: title, subtitle: subtitle),
      );
    }
    if (compact) {
      return SoftCard(
        onTap: onTap,
        radius: 18,
        padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 12, 10),
        child: Row(children: [
          leading,
          const SizedBox(width: 10),
          Expanded(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: locked ? c.soft : c.text, height: 1.3)),
              const SizedBox(height: 2),
              DefaultTextStyle.merge(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: c.soft, height: 1.35),
                  child: subtitle),
            ]),
          ),
        ]),
      );
    }
    // the dashboard's tiles, two side by side: the icon (or ring) drawn at 40, whatever size it was made at
    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox.square(dimension: 40, child: FittedBox(child: leading)),
          const Spacer(),
          if (locked) Icon(Icons.lock_rounded, size: 15, color: c.faint),
        ]),
        const SizedBox(height: 9),
        Text(title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: locked ? c.soft : c.text, height: 1.35)),
        const SizedBox(height: 2),
        DefaultTextStyle.merge(style: TextStyle(fontSize: 12, color: c.soft, height: 1.45), child: subtitle),
      ]),
    );
  }
}

/// How a Mushaf counts its ayahs, small under its name where one is chosen: Madani (the Warsh texts), or Kufan (the
/// Warsh 6236 one, its ayahs so numbered everywhere while it is read).
class CountBadge extends StatelessWidget {
  final MushafKind kind;
  final bool on; // the Mushaf chosen: on its tinted tile
  final String? label; // another word about it in the same badge (its dabt), not its count
  const CountBadge(this.kind, {super.key, this.on = false, this.label});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1.5),
      decoration: BoxDecoration(
        color: on ? c.card : c.primarySoft,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: c.line),
      ),
      // a narrow tile: smaller, never cut
      child: FittedBox(
        fit: BoxFit.scaleDown,
        // with its number of ayahs, so the count is understood
        child: Text(label ?? (kind.kufan ? '${t.countKufi} 6236' : '${t.countMadani} 6214'),
            maxLines: 1,
            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: c.primaryText, height: 1.4)),
      ),
    );
  }
}

/// A tile's icon in its rounded square (grey when locked).
class TileIcon extends StatelessWidget {
  final IconData? icon;
  final Widget Function(double size, Color color)? drawn; // ...or a drawing of the app's own
  final bool locked;
  final Color? background, color;
  final double size;
  final bool warm; // amber: what is for today, on the dashboard
  const TileIcon(this.icon,
      {super.key, this.locked = false, this.background, this.color, this.size = 46, this.warm = false})
      : drawn = null;
  const TileIcon.drawn(this.drawn, {super.key, this.background, this.color, this.size = 46, this.warm = false})
      : icon = null,
        locked = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ink = locked ? c.faint : color ?? (warm ? c.warnIcon : c.primary);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
          color: locked ? c.cardHigh : background ?? (warm ? c.warnLine.withValues(alpha: 0.55) : c.primarySoft),
          borderRadius: BorderRadius.circular(size / 3)),
      alignment: Alignment.center,
      child: drawn?.call(size * 0.58, ink) ?? Icon(icon, color: ink, size: size * 0.52),
    );
  }
}

/// Home, from a page's top bar.
class HomeButton extends StatelessWidget {
  const HomeButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: AppLocalizations.of(context).homeTitle,
        onPressed: () {
          // a page that asks before it is left (changes not saved): asked, home after
          final route = ModalRoute.of(context);
          if (route != null && route.popDisposition == RoutePopDisposition.doNotPop) {
            return route.onPopInvokedWithResult(false, home);
          }
          context.go('/');
        },
        icon: const Icon(Icons.home_rounded),
      );

  /// What Home asks a page that may not be left yet: go home once it may.
  static const home = '/';
}

/// A page with changes not saved: leaving it (back, the system's back, Home) asks first.
class UnsavedGuard extends StatelessWidget {
  final bool changed;
  final Widget child;
  const UnsavedGuard({super.key, required this.changed, required this.child});

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
        canPop: !changed,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          final t = AppLocalizations.of(context);
          final leave = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(t.unsavedTitle),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.stayHere)),
                TextButton(onPressed: () => Navigator.pop(context, true), child: Text(t.unsavedLeave)),
              ],
            ),
          );
          if (leave != true || !context.mounted) return;
          if (result == HomeButton.home) {
            context.go('/');
          } else {
            Navigator.of(context).pop();
          }
        },
        child: child,
      );
}

/// A list ([builder], with its controller) that shows, while more of it is below, a fade at its bottom and a small
/// round arrow that scrolls on: the reader sees there is more. As tall as it is given, or (given room to spare, as in a
/// sheet) as its list. On every page of cards that can be longer than the screen (the places an ayah was found at
/// too); not on the Quran's pages (it would hide words), nor on long lists of the same rows (the surahs), plainly
/// scrolled.
class MoreBelow extends StatefulWidget {
  final Widget Function(ScrollController scroll) builder;
  final ScrollController? controller; // the list's own (a sheet dragged up): else one made here
  final bool inSheet; // on a sheet's colour (the fade into it), not the page's
  // the room left empty at the list's end (its padding): not "more below" (a tall screen shows all but that); null:
  // the usual, 20 and the phone's own bar
  final double? end;
  const MoreBelow({super.key, required this.builder, this.controller, this.inSheet = false, this.end});

  /// In place of a ListView of [children] (with its [controller], if it has one).
  MoreBelow.list(
      {super.key,
      this.controller,
      EdgeInsetsGeometry? padding,
      required List<Widget> children,
      this.inSheet = false,
      ScrollCacheExtent? scrollCacheExtent}) // all built: tour.dart's keepBuilt
      : builder = ((scroll) =>
            ListView(controller: scroll, padding: padding, scrollCacheExtent: scrollCacheExtent, children: children)),
        end = padding?.resolve(TextDirection.ltr).bottom ?? 0;

  /// The store's pictures (tool/store_test.dart): no arrow nor fade over them.
  @visibleForTesting
  static bool debugOff = false;

  @override
  State<MoreBelow> createState() => _MoreBelowState();
}

class _MoreBelowState extends State<MoreBelow> {
  late final _scroll = widget.controller ?? ScrollController();
  bool _more = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    if (widget.controller == null) _scroll.dispose();
    super.dispose();
  }

  void _check() {
    // not laid out yet (a page built under another one): asked again when it scrolls
    if (!mounted || !_scroll.hasClients || !_scroll.position.hasContentDimensions) return;
    // only the list's empty end below: nothing more to see
    final end = widget.end ?? 20 + MediaQuery.paddingOf(context).bottom;
    final more = !MoreBelow.debugOff && _scroll.position.extentAfter > end + 24;
    if (more == _more) return;
    // told during a layout (the list's height changed while scrolled): shown once the frame is done
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _check());
      return;
    }
    setState(() => _more = more);
  }

  void _down() {
    final p = _scroll.position;
    _scroll.animateTo((p.pixels + p.viewportDimension * 0.7).clamp(0, p.maxScrollExtent),
        duration: const Duration(milliseconds: 350), curve: Curves.easeInOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bg = widget.inSheet ? c.card : c.page;
    return NotificationListener<Notification>(
      onNotification: (n) {
        if (n is ScrollNotification || n is ScrollMetricsNotification) _check();
        return false;
      },
      child: Stack(fit: StackFit.passthrough, children: [
        widget.builder(_scroll),
        if (_more) ...[
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 56,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [bg.withValues(alpha: 0), bg],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 6,
            left: 0,
            right: 0,
            child: Center(
              child: Material(
                color: c.card,
                shape: CircleBorder(side: BorderSide(color: c.line)), // no shadow: it drew a dark ring
                // small: no 48 wide touch area round it (it would make the circle that big)
                child: IconButton(
                  tooltip: AppLocalizations.of(context).moreBelow,
                  onPressed: _down,
                  iconSize: 20,
                  padding: EdgeInsets.zero,
                  style: const ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                  icon: Icon(Icons.keyboard_arrow_down_rounded, color: c.primary),
                ),
              ),
            ),
          ),
        ],
      ]),
    );
  }
}

/// An option of a dock (check mistakes, hide the text): a round icon and its name, highlighted when on; off, faded (it
/// can be turned on).
class DockOption extends StatelessWidget {
  final IconData icon;
  final String label, tooltip;
  final bool on;
  final VoidCallback? onTap; // null: cannot change now
  final (String, VoidCallback)? badge; // a small amber "!" beside it, and what it opens (even while reciting)
  const DockOption(
      {super.key,
      required this.icon, required this.label, required this.tooltip, required this.on, required this.onTap, this.badge});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final option = Semantics(
      toggled: on,
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Opacity(
          opacity: (onTap == null ? 0.45 : 1) * (on ? 1 : 0.55),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on ? c.primarySoft : c.cardHigh,
                    border: Border.all(color: on ? c.primary : c.line, width: on ? 1.5 : 1),
                  ),
                  child: Icon(icon, size: 18, color: on ? c.primary : c.soft),
                ),
                const SizedBox(height: 2),
                Text(label,
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: on ? c.primaryText : c.soft)),
              ]),
            ),
          ),
        ),
      ),
    );
    final b = badge;
    if (b == null) return option;
    return Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      option,
      Padding(
        padding: const EdgeInsets.only(top: 7), // level with the round icon
        child: Tooltip(
          message: b.$1,
          child: InkResponse(
            onTap: b.$2,
            radius: 18,
            child: Padding(
              padding: const EdgeInsets.all(4), // a larger place to tap than the badge
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                    color: c.warnBg, shape: BoxShape.circle, border: Border.all(color: c.warnIcon, width: 1.2)),
                child: Icon(Icons.priority_high_rounded, size: 13, color: c.warnIcon),
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}

/// A titled card: its icon, its texts, and what to do about them (the about and support pages).
class InfoPart extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final List<String> texts;
  final Widget? action;
  const InfoPart({super.key, required this.icon, this.iconColor, required this.title, required this.texts, this.action});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SoftCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(icon, color: iconColor ?? c.primary, size: 22),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.text))),
          ]),
          for (final p in texts) ...[
            const SizedBox(height: 8),
            Text(p,
                // the notice's Arabic text on an English page
                textDirection: RegExp('^[\u0600-\u06FF]').hasMatch(p) ? TextDirection.rtl : null,
                style: TextStyle(fontSize: 14, height: 1.75, color: c.text)),
          ],
          if (action != null) ...[const SizedBox(height: 12), Align(alignment: AlignmentDirectional.centerStart, child: action!)],
        ]),
      ),
    );
  }
}

/// Once the page of [context] has slid in: heavy cards are not first built in the middle of the slide (a tenth of a
/// second on a phone).
Future<void> slidIn(BuildContext context) async {
  final a = context.mounted ? ModalRoute.of(context)?.animation : null;
  if (a == null || a.status != AnimationStatus.forward) return;
  final done = Completer<void>();
  void settled(AnimationStatus s) {
    if (s != AnimationStatus.forward && !done.isCompleted) done.complete();
  }

  a.addStatusListener(settled);
  await done.future;
  a.removeStatusListener(settled);
}
