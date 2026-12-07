import 'package:flutter_test/flutter_test.dart';
import 'package:scam_shield_ai/services/local_analyzer.dart';

void main() {
  test('detects homograph characters in a domain', () {
    final result = LocalAnalyzer.analyze('http://gоogle.com');

    expect(
      result.flags,
      contains(
        'Lookalike / Homograph domain detected using non-standard characters',
      ),
    );
    expect(result.score, greaterThanOrEqualTo(34));
  });

  test('detects deceptive words in the registered domain', () {
    final result = LocalAnalyzer.analyze('http://account-update-login.net');

    expect(result.flags, contains('Fake subdomain / path tricking detected'));
  });

  test('detects the misspelled brand example', () {
    final result = LocalAnalyzer.analyze('http://teuinet.com/wu');

    expect(
      result.flags,
      contains('Domain name may imitate the brand "telenet"'),
    );
  });

  test('detects an unencrypted connection', () {
    final result = LocalAnalyzer.analyze('http://secure-login-bank.com');

    expect(
      result.flags,
      contains('Unencrypted connection (http:// instead of https://)'),
    );
  });

  test('detects a shortener without requiring a trailing slash', () {
    final result = LocalAnalyzer.analyze('https://bit.ly');

    expect(result.flags, contains('Uses a URL shortener'));
  });

  test('keeps the legitimate UK government domain safe', () {
    final result = LocalAnalyzer.analyze('https://www.gov.uk');

    expect(result.score, lessThan(34));
    expect(result.verdict.name, 'safe');
  });

  test('detects a fake government payment lure', () {
    final result = LocalAnalyzer.analyze(
      'https://gov-uk-payment-fine-verify.com',
    );

    expect(
      result.flags,
      contains('Uses government branding with a payment or verification lure'),
    );
    expect(result.score, greaterThanOrEqualTo(34));
  });

  test('detects a misspelled brand with deceptive domain words', () {
    final result = LocalAnalyzer.analyze('http://netfiix-account-update.com');

    expect(
      result.flags,
      contains('Domain name may imitate the brand "netflix"'),
    );
    expect(result.score, greaterThanOrEqualTo(34));
  });

  test('detects a brand name hidden before the real registered domain', () {
    final result = LocalAnalyzer.analyze(
      'https://microsoft.com.secure-login-update.net',
    );

    expect(result.flags, contains('Fake subdomain / path tricking detected'));
    expect(result.score, greaterThanOrEqualTo(34));
  });
}
