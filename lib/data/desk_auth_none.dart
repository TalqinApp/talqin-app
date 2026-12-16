// desk_auth.dart in a browser: never made.
import 'desk_user.dart';

class DeskAuth {
  DeskUser? get user => null;

  static Future<DeskAuth?> create() async => null;

  Never _none() => throw UnsupportedError('a computer only');

  void Function()? onChange;
  Future<String?> token({bool renew = false}) => _none();
  Future<bool> withGoogle() => _none();
  Future<bool> againWithGoogle() => _none();
  void stopWaiting() {}
  Future<void> signUp(String name, String email, String password, String language) => _none();
  Future<void> signIn(String email, String password) => _none();
  Future<void> againWithPassword(String password) => _none();
  Future<void> sendConfirmation(String language) => _none();
  Future<void> reload() => _none();
  Future<void> sendReset(String email, String language) => _none();
  Future<void> setPassword(String password) => _none();
  Future<void> delete() => _none();
  Future<void> signOut() => _none();
}
