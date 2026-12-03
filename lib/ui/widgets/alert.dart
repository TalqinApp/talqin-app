// A short alert at the screen's bottom, over everything (the bars, a sheet, a dialog), gone by itself. Taps go through
// it to what is under, as with a phone's own toast: a microphone or a bar under it stays usable while it shows. One at
// a time: a new one replaces the one showing. Its host is over every screen (app.dart).
import 'dart:async';

import 'package:flutter/material.dart';

class _Alert {
  final String text;
  final Duration duration;
  const _Alert(this.text, this.duration);
}

final _alert = ValueNotifier<_Alert?>(null);

/// [text] shown at the bottom for [duration], over everything.
void showAlert(String text, {Duration duration = const Duration(seconds: 4)}) => _alert.value = _Alert(text, duration);

/// The alert showing goes now.
void hideAlert() => _alert.value = null;

/// Over every screen (app.dart): the alert showing, if any.
class AlertHost extends StatefulWidget {
  const AlertHost({super.key});

  @override
  State<AlertHost> createState() => _AlertHostState();
}

class _AlertHostState extends State<AlertHost> {
  Timer? _timer;
  _Alert? _shown; // kept while it fades out

  @override
  void initState() {
    super.initState();
    _alert.addListener(_changed);
    _shown = _alert.value;
    _time(_shown);
  }

  @override
  void dispose() {
    _alert.removeListener(_changed);
    _timer?.cancel();
    super.dispose();
  }

  void _time(_Alert? a) {
    _timer?.cancel();
    if (a != null) {
      _timer = Timer(a.duration, () {
        if (identical(_alert.value, a)) _alert.value = null;
      });
    }
  }

  void _changed() {
    final a = _alert.value;
    _time(a);
    if (mounted) setState(() => _shown = a ?? _shown);
  }

  @override
  Widget build(BuildContext context) {
    final on = _alert.value != null;
    final a = _shown;
    final theme = SnackBarTheme.of(context);
    final box = a == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Material(
                color: theme.backgroundColor,
                elevation: 6,
                shape: theme.shape,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(a.text, style: theme.contentTextStyle?.copyWith(fontSize: 14, height: 1.4)),
                  ),
                ),
              ),
            ),
          );
    return IgnorePointer(
      child: Padding(
        // above the keyboard when it is up
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedSlide(
              offset: on ? Offset.zero : const Offset(0, 0.4),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              child: AnimatedOpacity(
                opacity: on ? 1 : 0,
                duration: const Duration(milliseconds: 220),
                onEnd: () {
                  if (!on && mounted) setState(() => _shown = null);
                },
                child: box,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
