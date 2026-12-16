// The reader's account on a computer (Windows, later Linux): Firebase's plugin is not made for apps given to people
// there, and Google's sign-in has none, so Firebase Authentication is asked through its web addresses. Nothing here in a
// browser or on a phone (account.dart uses the plugins there).
export 'desk_auth_io.dart' if (dart.library.js_interop) 'desk_auth_none.dart';
