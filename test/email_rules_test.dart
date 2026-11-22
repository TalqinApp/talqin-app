// An account with an email: only a known provider's address (no throwaway ones), and a password not too easy.
import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/data/email_rules.dart';

void main() {
  test('a known provider only', () {
    for (final ok in ['someone@gmail.com', ' Some.One@Hotmail.FR ', 'a+talqin@outlook.com', 'x@icloud.com']) {
      expect(emailProblem(ok, builtInEmailDomains), isNull, reason: ok);
    }
    for (final temp in ['someone@yopmail.com', 'someone@mailinator.com', 'x@gmail.com.example.org', 'x@10minutemail.com']) {
      expect(emailProblem(temp, builtInEmailDomains), 'provider', reason: temp);
    }
    for (final bad in ['', 'someone', 'someone@', '@gmail.com', 'some one@gmail.com', 'someone@gmail']) {
      expect(emailProblem(bad, builtInEmailDomains), 'format', reason: bad);
    }
    // the server's list, when it says more
    expect(emailProblem('a@school.example', {...builtInEmailDomains, 'school.example'}), isNull);
  });

  test('a password not too easy', () {
    expect(passwordProblem('abc123'), 'short');
    expect(passwordProblem('abcdefgh'), 'simple');
    expect(passwordProblem('12345678'), 'simple');
    expect(passwordProblem('salam2026'), isNull);
    expect(passwordProblem('سلام عليكم 12'), isNull); // letters of any language
  });
}
