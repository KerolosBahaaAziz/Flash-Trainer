import 'package:flash_trainer_app_bloc/app/data/services/deep_link_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DeepLink? parse(String link) => parseDeepLink(Uri.parse(link));

  group('parseDeepLink', () {
    test('recognises a verify-email link', () {
      expect(
        parse('flashtrainer://verify-email?token=abc'),
        const DeepLink(type: DeepLinkType.verifyEmail, token: 'abc'),
      );
    });

    test('recognises a reset-password link', () {
      expect(
        parse('flashtrainer://reset-password?token=xyz'),
        const DeepLink(type: DeepLinkType.resetPassword, token: 'xyz'),
      );
    });

    test('accepts an upper-case scheme', () {
      expect(parse('FLASHTRAINER://reset-password?token=t')?.token, 't');
    });

    test('decodes a percent-encoded token once', () {
      // Backend: encodeURIComponent('a+b/c') == 'a%2Bb%2Fc'
      expect(
          parse('flashtrainer://verify-email?token=a%2Bb%2Fc')?.token, 'a+b/c');
    });

    test('ignores extra query parameters', () {
      expect(
        parse('flashtrainer://verify-email?utm=mail&token=abc&x=1')?.token,
        'abc',
      );
    });

    test('rejects another scheme', () {
      expect(parse('https://verify-email?token=abc'), isNull);
    });

    test('rejects an unknown link type', () {
      expect(parse('flashtrainer://admin?token=abc'), isNull);
    });

    test('rejects a missing token', () {
      expect(parse('flashtrainer://reset-password'), isNull);
    });

    test('rejects an empty token', () {
      expect(parse('flashtrainer://reset-password?token='), isNull);
    });
  });

  test('toString never contains the token', () {
    const link = DeepLink(type: DeepLinkType.resetPassword, token: 'secret');
    expect(link.toString(), isNot(contains('secret')));
  });
}
