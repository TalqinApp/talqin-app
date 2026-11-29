// Every bottom sheet of the app: no close button; its own buttons close it, or a tap beside it (or a drag down).
// Only a question that must be answered (sharing recitations, and what is shared with them) closes from its own
// buttons alone ([mustAnswer]). (Dialogs the same: barrierDismissible: false only for the AI warning.)
import 'package:flutter/material.dart';

/// [builder]'s sheet: closed by its own buttons, or by a tap beside it unless [mustAnswer].
Future<T?> showSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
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
      // above the phone's own bar (useSafeArea keeps the top and sides only): a sheet adding that room itself gets none
      // twice, as the padding is taken off under this
      // ...and above the keyboard while one is open (a number typed in a sheet: its field and its buttons in view)
      // (taken here: the sheet's own content no longer sees it, not to add it twice)
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: MediaQuery.removeViewInsets(
          context: context,
          removeBottom: true,
          child: SafeArea(
            top: false,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SizedBox(height: 22),
              Flexible(child: Builder(builder: builder)),
            ]),
          ),
        ),
      ),
    );
