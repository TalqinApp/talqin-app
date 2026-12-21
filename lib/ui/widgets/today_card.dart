// A page's one thing to do now (today's review, today's lesson, a challenge to try), on top of it: what it is, where
// it stands, and one big button; done, a check, a word of praise and what comes next, with no button.
import 'package:flutter/material.dart';

import '../theme.dart';
import 'common.dart';

class TodayCard extends StatelessWidget {
  final IconData icon;
  final String title; // «مراجعة اليوم»
  final String? what; // the part, lesson or challenge
  final String? status; // where it stands, or (done) what comes next
  final bool done;
  final String? action; // the button's words (none: no button)
  final IconData actionIcon;
  final VoidCallback? onAction;
  final Key? actionKey;

  const TodayCard(
      {super.key,
      required this.icon,
      required this.title,
      this.what,
      this.status,
      this.done = false,
      this.action,
      this.actionIcon = Icons.play_arrow_rounded,
      this.onAction,
      this.actionKey});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SoftCard(
      color: done ? c.card : c.primarySoft,
      borderColor: done ? c.line : c.primary.withValues(alpha: 0.35),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: done ? c.primarySoft : c.primary, shape: BoxShape.circle),
            child: Icon(done ? Icons.check_rounded : icon, size: 22, color: done ? c.primary : c.onPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.primaryText)),
              if (what != null) ...[
                const SizedBox(height: 2),
                Text(what!, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: c.text, height: 1.4)),
              ],
              if (status != null) ...[
                const SizedBox(height: 2),
                Text(status!, style: TextStyle(fontSize: 12.5, color: c.soft, height: 1.45)),
              ],
            ]),
          ),
        ]),
        if (action != null && onAction != null) ...[
          const SizedBox(height: 14),
          FilledButton.icon(
            key: actionKey,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: onAction,
            icon: Icon(actionIcon),
            label: Text(action!, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
          ),
        ],
      ]),
    );
  }
}
