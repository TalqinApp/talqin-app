// Every bottom sheet of the app: it closes only from inside it (an answer, or its close button), never by a tap
// outside it or a drag, so none is lost by a tap by mistake. (Dialogs: barrierDismissible: false.)
import 'package:flutter/material.dart';

/// [builder]'s sheet, with a close button at its top ([close]; else the sheet's own buttons close it).
Future<T?> showSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool close = true,
  bool scrollControlled = true,
  Color? barrierColor,
}) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: scrollControlled,
      useSafeArea: true,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: false,
      barrierColor: barrierColor,
      builder: (context) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (close)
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
