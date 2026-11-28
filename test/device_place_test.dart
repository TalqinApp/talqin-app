// One phone and one browser at a time for each account (device_place.dart), with a fake server: the place held here,
// taken when free, asked about when another device holds it, signed out here when another device takes it, left on
// signing out; and the server's "device-replaced" answer heard from any request.
import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/api.dart';
import 'package:talqin/data/device_place.dart';

void main() {
  late Account account;
  late List<String> asked; // the requests the server got: GET, POST, DELETE
  late Map<String, Object?> answer; // GET's answer
  late int signOuts;
  var offline = false;

  DevicePlace make() {
    asked = [];
    signOuts = 0;
    offline = false;
    account = Account.off();
    return DevicePlace(account, (method, token) async {
      if (offline) throw Exception('no internet');
      asked.add(method);
      return (200, method == 'GET' ? answer : <String, Object?>{'mine': true});
    }, signOut: () async {
      signOuts++;
      account.debugProfile = null;
    }, watch: false);
  }

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 10));

  test('held here already: nothing asked of the reader', () async {
    answer = {'slot': 'phone', 'mine': true, 'other': false};
    final p = make();
    account.debugProfile = ('Reader', 'r@example.com');
    await settle();
    expect(p.state, PlaceState.held);
    expect(asked, ['GET']);
  });

  test('held by no device: taken at once', () async {
    answer = {'slot': 'phone', 'mine': false, 'other': false};
    final p = make();
    account.debugProfile = ('Reader', 'r@example.com');
    await settle();
    expect(p.state, PlaceState.held);
    expect(asked, ['GET', 'POST']);
  });

  test('held by another device: the reader is asked; going on here takes it, then another device takes it back',
      () async {
    answer = {'slot': 'web', 'mine': false, 'other': true};
    final p = make();
    account.debugProfile = ('Reader', 'r@example.com');
    await settle();
    expect((p.state, p.slot), (PlaceState.asking, 'web'));
    ThisDevice.heard(401, {'detail': 'device-replaced'}); // a request of the app meanwhile: still asking
    expect(p.state, PlaceState.asking);
    expect(await p.take(), isTrue);
    expect(p.state, PlaceState.held);
    // another device took the place since: signed out here, and told (until read)
    ThisDevice.heard(401, {'detail': 'something else'});
    expect(p.state, PlaceState.held);
    ThisDevice.heard(401, {'detail': 'device-replaced'});
    await settle();
    expect((p.state, signOuts, account.uid), (PlaceState.replaced, 1, null));
    p.dismiss();
    expect(p.state, PlaceState.none);
  });

  test('not here: signed out on this device, the other keeps the place', () async {
    answer = {'slot': 'phone', 'mine': false, 'other': true};
    final p = make();
    account.debugProfile = ('Reader', 'r@example.com');
    await settle();
    await p.leave();
    expect((p.state, signOuts), (PlaceState.none, 1));
    expect(asked, ['GET']); // nothing taken, nothing left
  });

  test('signing out leaves the place, only when this device holds it', () async {
    answer = {'slot': 'phone', 'mine': true, 'other': false};
    final p = make();
    await p.release();
    expect(asked, isEmpty); // signed out: nothing held
    account.debugProfile = ('Reader', 'r@example.com');
    await settle();
    await p.release();
    expect(asked, ['GET', 'DELETE']);
  });

  test('no internet: not known, asked again later (a "device-replaced" answer asks too)', () async {
    answer = {'slot': 'phone', 'mine': false, 'other': true};
    final p = make();
    offline = true;
    account.debugProfile = ('Reader', 'r@example.com');
    await settle();
    expect(p.state, PlaceState.none);
    offline = false;
    p.replaced(); // not known yet: the server is asked, and the reader then
    await settle();
    expect(p.state, PlaceState.asking);
    offline = true;
    expect(await p.take(), isFalse); // could not: still asking, to try again
    expect(p.state, PlaceState.asking);
  });
}
