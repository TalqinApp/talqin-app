// Why a recitation could not go on, in the reader's language.
import 'package:flutter/widgets.dart';

import '../data/settings.dart';
import '../l10n/app_localizations.dart';
import '../recite/ear.dart';
import '../recite/quiet.dart';
import '../recite/recitation.dart';

String errorText(BuildContext context, RecitationError e, Mode mode) {
  final t = AppLocalizations.of(context);
  return switch (e) {
    ConnectError() => mode == Mode.memorize ? t.errorNeedsServer : t.errorConnect,
    ServerError(:final message) => t.errorServer(message),
    MicError(:final denied) => denied ? t.errorMic : t.errorMicBusy,
    QuietStop() => t.errorQuiet(QuietWatch.windowS.round()),
    EarNotReady(:final ear) => switch (ear.kind) {
        EarKind.loading => t.errorEarLoading(ear.total > 0 ? (100 * ear.loaded / ear.total).round() : 0),
        EarKind.starting => t.errorEarLoading(100),
        EarKind.slow => t.errorEarSlow,
        _ => t.errorEarFailed,
      },
  };
}
