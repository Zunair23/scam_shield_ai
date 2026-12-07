import 'dart:math' as math;

import '../models/scan_result.dart';

class _Sig {
  final String flag;
  final int weight;
  final String reason;
  final String tip;
  const _Sig(this.flag, this.weight, this.reason, this.tip);
}

class _Rule {
  final RegExp pattern;
  final _Sig sig;
  _Rule(String p, String flag, int weight, String reason, String tip)
    : pattern = RegExp(p, caseSensitive: false, dotAll: true),
      sig = _Sig(flag, weight, reason, tip);
}

/// On-device checker (offline fallback). Same logic as the backend:
/// a link is only "Safe" if the site is recognised as official.
/// "No red flags found" is NOT treated as "safe" for unknown websites.
class LocalAnalyzer {
  LocalAnalyzer._();

  static const _linkTip =
      'Do not enter passwords or personal details on sites you cannot verify. '
      'Type the official address yourself.';

  // Sites we positively recognise. Edit/extend (check each domain yourself).
  static const Set<String> _trusted = {
    'google.com',
    'youtube.com',
    'facebook.com',
    'instagram.com',
    'whatsapp.com',
    'wikipedia.org',
    'github.com',
    'microsoft.com',
    'apple.com',
    'amazon.com',
    'paypal.com',
    'netflix.com',
    'linkedin.com',
    'x.com',
    'bbc.com',
    'stackoverflow.com',
    'flutter.dev',
    'jazzcash.com.pk',
    'easypaisa.com.pk',
    'hbl.com',
    'ubl.com.pk',
    'meezanbank.com',
    'daraz.pk',
    'nadra.gov.pk',
    'pakpost.gov.pk',
    'bisp.gov.pk',
    'dawn.com',
  };
  static const Set<String> _riskyTlds = {
    'xyz',
    'top',
    'click',
    'buzz',
    'icu',
    'club',
    'online',
    'site',
    'shop',
    'live',
    'work',
    'support',
    'link',
    'info',
    'tk',
    'ml',
    'ga',
    'cf',
    'gq',
  };
  static const Set<String> _shorteners = {
    'bit.ly',
    'tinyurl.com',
    't.co',
    'cutt.ly',
    'is.gd',
    'goo.gl',
    'rb.gy',
    'ow.ly',
  };
  static const Set<String> _secondLevel = {
    'com.pk',
    'org.pk',
    'gov.pk',
    'net.pk',
    'edu.pk',
    'co.uk',
    'com.au',
  };
  static const List<String> _brands = [
    'jazzcash',
    'easypaisa',
    'hbl',
    'ubl',
    'meezan',
    'paypal',
    'google',
    'facebook',
    'whatsapp',
    'pakistanpost',
    'daraz',
    'nadra',
    'bisp',
    'ehsaas',
    'netflix',
    'amazon',
    'apple',
    'microsoft',
    'instagram',
  ];
  static const List<String> _keywords = [
    'login',
    'verify',
    'update',
    'secure',
    'account',
    'confirm',
    'bank',
    'wallet',
    'claim',
    'reward',
    'track',
    'parcel',
    'signin',
    'password',
  ];

  static final RegExp _urlRe = RegExp(
    r'''(https?://[^\s<>"']+|www\.[^\s<>"']+)''',
    caseSensitive: false,
  );

  static final List<_Rule> _rules = [
    _Rule(
      r'\b(pin|mpin|otp|password|cvv|cnic)\b',
      'Asks for sensitive personal or account details',
      45,
      'Banks and wallets never ask for your PIN, OTP, password or CNIC in a message.',
      'Never share a PIN or OTP with anyone. Call the official helpline instead.',
    ),
    _Rule(
      r'\b(immediately|urgent(ly)?|within \d+ (hours?|minutes?)|blocked|suspended|last warning|expires?)\b',
      'Creates false urgency',
      25,
      'Scammers add deadlines and threats to make you act before you think.',
      'Pause. Real organizations give you time and official ways to verify.',
    ),
    _Rule(
      r'\b(congratulations|winner|won|prize|reward|lottery|claim)\b',
      'Promises a prize or reward',
      25,
      'Unexpected prizes and rewards are a classic bait. You cannot win a draw you did not enter.',
      'If you did not enter it, you did not win it.',
    ),
    _Rule(
      r'\b(send|transfer|pay|deposit)\b.{0,30}\b(fee|charges?|rs\.?|pkr|\$)',
      'Asks you to send money',
      30,
      'Legitimate programs do not ask you to pay a fee to receive money.',
      'Never pay a fee to unlock a prize, parcel or payment.',
    ),
    _Rule(
      r'\b(verify|confirm|update|validate)\b.{0,40}\b(account|details|information|identity|billing|payment)\b',
      'Asks you to verify or update your account',
      25,
      "Phishing messages often ask you to 'verify' or 'update' account details through a link.",
      'Open the official app or website yourself instead of using the link.',
    ),
    _Rule(
      r'\b(dear (customer|user|client)|valued customer)\b',
      'Generic greeting instead of your name',
      10,
      'Messages from your real bank or provider usually address you by name.',
      'Be careful with messages that do not use your name.',
    ),
  ];

  // ---------- link helpers ----------
  static List<String> _extractUrls(String text) {
    final t = text.replaceAll('[.]', '.').replaceAll('(.)', '.');
    final seen = <String>{};
    final out = <String>[];
    for (final m in _urlRe.allMatches(t)) {
      final u = m.group(0)!.replaceAll(RegExp(r'''[.,);\]'"]+$'''), '');
      if (seen.add(u)) out.add(u);
    }
    return out;
  }

  static String _host(String url) {
    final u = url.contains('://') ? url : 'http://$url';
    return (Uri.tryParse(u)?.host ?? '').toLowerCase();
  }

  static String _registered(String host) {
    final p = host.split('.');
    if (p.length >= 3 &&
        _secondLevel.contains('${p[p.length - 2]}.${p.last}')) {
      return p.sublist(p.length - 3).join('.');
    }
    return p.length >= 2 ? p.sublist(p.length - 2).join('.') : host;
  }

  static String _mainLabel(String host) {
    final p = host.split('.');
    if (p.length >= 3 &&
        _secondLevel.contains('${p[p.length - 2]}.${p.last}')) {
      return p[p.length - 3];
    }
    return p.length >= 2 ? p[p.length - 2] : host;
  }

  static bool _isTrusted(String url) =>
      _trusted.contains(_registered(_host(url)));

  static double _similarity(String a, String b) {
    if (a.isEmpty || b.isEmpty) return 0;
    var prev = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final cur = List<int>.filled(b.length + 1, 0);
      cur[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        cur[j] = math.min(
          math.min(cur[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
      }
      prev = cur;
    }
    return 1 - prev[b.length] / math.max(a.length, b.length);
  }

  static List<_Sig> _urlSignals(String url) {
    final host = _host(url);
    if (host.isEmpty) return [];
    final parts = host.split('.');
    final tld = parts.length > 1 ? parts.last : '';
    final main = _mainLabel(host);
    final trusted = _trusted.contains(_registered(host));
    final lower = url.toLowerCase();
    final out = <_Sig>[];

    if (RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(host)) {
      out.add(
        const _Sig(
          'Link uses a raw IP address instead of a website name',
          35,
          'Real companies use proper website names, not raw IP addresses.',
          _linkTip,
        ),
      );
    }
    if (!trusted && _brands.any(host.contains) && !_brands.contains(main)) {
      out.add(
        const _Sig(
          'Link imitates a well-known brand',
          30,
          'The address contains a famous brand name but is not that brand\'s real website.',
          _linkTip,
        ),
      );
    }
    if (!trusted) {
      var look = false;
      for (final t
          in main.split(RegExp(r'[-_.]')).where((t) => t.length >= 4)) {
        for (final b in _brands) {
          if (t != b && _similarity(t, b) >= 0.8) look = true;
        }
      }
      if (look) {
        out.add(
          const _Sig(
            'Link looks like a misspelled version of a known brand',
            30,
            'The address is a slightly altered copy of a well-known brand name.',
            _linkTip,
          ),
        );
      }
    }
    if (_riskyTlds.contains(tld)) {
      out.add(
        const _Sig(
          'Link uses a risky domain ending',
          25,
          'The link ends in a domain type that scammers often register cheaply.',
          _linkTip,
        ),
      );
    }
    if (_shorteners.contains(host)) {
      out.add(
        const _Sig(
          'Uses a shortened link',
          20,
          'Shortened links hide where they really lead.',
          _linkTip,
        ),
      );
    }
    if (url.contains('@')) {
      out.add(
        const _Sig(
          'Link contains an @ symbol to hide its real address',
          30,
          'An @ in a link can disguise the real destination.',
          _linkTip,
        ),
      );
    }
    if (host.contains('xn--')) {
      out.add(
        const _Sig(
          'Link uses disguised special characters',
          25,
          'Look-alike characters can make a fake address appear genuine.',
          _linkTip,
        ),
      );
    }
    if (parts.length - 2 >= 3 || '-'.allMatches(host).length >= 3) {
      out.add(
        const _Sig(
          'Link has an unusually complicated address',
          15,
          'Very long, hyphen-filled addresses are common in phishing links.',
          _linkTip,
        ),
      );
    }
    if (lower.startsWith('http://')) {
      out.add(
        const _Sig(
          'Link is not encrypted (http, not https)',
          20,
          'The link does not use HTTPS, so anything you type on that site can be seen or changed.',
          _linkTip,
        ),
      );
    }
    if (!trusted) {
      out.add(
        const _Sig(
          'Website is not recognized as official',
          20,
          'This website is not on the list of verified official sites, so it could not be confirmed as safe.',
          _linkTip,
        ),
      );
      if (_keywords.any(lower.contains)) {
        out.add(
          const _Sig(
            'Link asks for login, verification or similar on an unrecognized site',
            15,
            'Words like login or verify on an unfamiliar site are typical of phishing pages.',
            _linkTip,
          ),
        );
      }
    }
    return out;
  }

  // ---------- main entry ----------
  static ScanResult analyze(String content) {
    final text = content.trim();
    final isLink = !RegExp(r'\s').hasMatch(text) && text.contains('.');
    final urls = isLink ? <String>[text] : _extractUrls(text);

    final signals = <_Sig>[];
    var ruleScore = 0;
    if (!isLink) {
      for (final r in _rules) {
        if (r.pattern.hasMatch(text)) {
          signals.add(r.sig);
          ruleScore += r.sig.weight;
        }
      }
    }

    var urlSum = 0;
    var untrusted = false;
    final seen = <String>{};
    for (final u in urls.take(5)) {
      if (!_isTrusted(u)) untrusted = true;
      for (final s in _urlSignals(u)) {
        if (seen.add(s.flag)) {
          signals.add(s);
          urlSum += s.weight;
        }
      }
    }

    var score = ruleScore + urlSum;
    // A link-only check is never "Safe" unless the site is recognised as official.
    if (isLink && untrusted) score = math.max(score, 40);
    score = math.min(100, score);

    signals.sort((a, b) => b.weight.compareTo(a.weight));

    final String explanation;
    final String tip;
    if (signals.isNotEmpty && score > 33) {
      explanation = signals.take(3).map((s) => s.reason).join(' ');
      tip = signals.first.tip;
    } else if (signals.isNotEmpty) {
      explanation =
          'A few weak warning signs were found, but nothing strongly '
          'suggests a scam. ${signals.first.reason}';
      tip =
          'Still verify anything unexpected using the official app or number.';
    } else if (isLink && urls.isNotEmpty && !untrusted) {
      explanation = 'This is a recognized official website.';
      tip =
          'Still make sure the address is typed exactly right before '
          'entering any details.';
    } else {
      explanation =
          'No common scam patterns were found. The message does not '
          'ask for personal details, money or urgent action.';
      tip =
          'Still verify anything unexpected using the official app or number.';
    }

    return ScanResult(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      input: content,
      score: score,
      flags: signals.take(6).map((s) => s.flag).toList(),
      explanation: explanation,
      tip: tip,
      scannedAt: DateTime.now(),
    );
  }
}
