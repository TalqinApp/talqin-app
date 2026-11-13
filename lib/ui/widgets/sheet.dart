// Every bottom sheet of the app: a tap beside it (or a drag down) closes it, like its close button. Only a question
// that must be answered (sharing recitations, and what is shared with them) closes from its own buttons alone
// ([mustAnswer]). (Dialogs the same: barrierDismissible: false only for the AI warning.)
import 'package:flutter/material.dart';

/// [builder]'s sheet, with a close button at its top ([close]; else the sheet's own buttons close it, or a tap beside
/// it unless [mustAnswer]).
Future<T?> showSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool close = true,
  bool mustAnswer = false,
  bool scrollControlled = true,
  Color? barrierColor,
}) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: scrollControlled,
      useSafeArea: true,
      isDismissible: !mustAnswer,
      enableDrag: !mustAnswer,
      showDragHandle: false,
      barrierColor: barrierColor,
      builder: (context) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (close && !mustAnswer)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 8, 2),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          )
        else
          const SizedBox(height: 22),
        Flexible(child: builder(context)),
      ]),
    );
