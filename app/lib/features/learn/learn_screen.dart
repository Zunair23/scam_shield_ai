import 'package:flutter/material.dart';

import '../../core/theme/ui.dart';

class _Q {
  final String text;
  final bool isScam;
  final String explanation;
  const _Q(this.text, this.isScam, this.explanation);
}

const _questions = <_Q>[
  _Q(
    'JazzCash: Your account will be suspended in 2 hours. Reply with your '
        'MPIN to verify.',
    true,
    'Wallets never ask for your PIN by message, and the 2-hour deadline is a '
        'pressure tactic.',
  ),
  _Q(
    'HBL: Rs. 2,500 debited from A/C *4821 via POS. For queries call the '
        'number on the back of your card.',
    false,
    'A normal alert: no link, no request for personal details, and it points '
        'you to the official number.',
  ),
  _Q(
    'Congratulations! You won Rs. 50,000. Pay a Rs. 2,000 processing fee to '
        'claim your prize.',
    true,
    'Real prizes never require a fee. You cannot win a draw you never '
        'entered.',
  ),
  _Q(
    'Your verification code is 482913. Do not share it with anyone.',
    false,
    'This is a genuine OTP message. It only becomes dangerous if someone '
        'later asks you to read it out to them.',
  ),
  _Q(
    'Your parcel is on hold. Pay Rs. 150 customs at http://track-parcel.xyz '
        'within 12 hours.',
    true,
    'Odd .xyz domain, a small fee, and a deadline: the classic fake courier '
        'pattern.',
  ),
  _Q(
    'Hello, we are hiring. Pay a Rs. 5,000 registration fee to secure your '
        'remote job offer today.',
    true,
    'Real employers never charge you to hire you.',
  ),
];

const _lessons = <(String, String)>[
  (
    'Why do scammers create urgency?',
    'Fear and hurry stop you from thinking. A real bank gives you time and '
        'official ways to verify.',
  ),
  (
    'What is an OTP and why never share it?',
    'An OTP approves a payment or login. Whoever has it can act as you, so '
        'no genuine staff member will ever ask for it.',
  ),
  (
    'How can I spot a fake link?',
    'Look for extra words, spelling tricks and endings like .xyz or .top. '
        'When unsure, type the official address yourself.',
  ),
  (
    'What should I do if I already replied?',
    'Contact your bank or wallet provider right away using the official '
        'number, change your PIN, and report the number.',
  ),
];

/// "Spot the Scam" mini game + quick lessons.
class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  bool _started = false;
  int _i = 0;
  int _score = 0;
  int _streak = 0;
  int _best = 0;
  bool? _correct; // null = not answered yet

  bool get _finished => _started && _i >= _questions.length;

  void _start() => setState(() {
    _started = true;
    _i = 0;
    _score = 0;
    _streak = 0;
    _correct = null;
  });

  void _answer(bool saysScam) {
    if (_correct != null) return;
    final ok = saysScam == _questions[_i].isScam;
    setState(() {
      _correct = ok;
      if (ok) {
        _score++;
        _streak++;
        if (_streak > _best) _best = _streak;
      } else {
        _streak = 0;
      }
    });
  }

  void _next() => setState(() {
    _i++;
    _correct = null;
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Spot the Scam')),
      body: !_started
          ? _intro()
          : _finished
          ? _result()
          : _question(),
    );
  }

  Widget _intro() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: UI.heroGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.radar, color: Colors.white, size: 40),
              const SizedBox(height: 12),
              const Text(
                'Test your scam radar',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${_questions.length} real-style messages. Decide: scam or '
                'legit?',
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: UI.primaryDark,
                  foregroundColor: Colors.white,
                ),
                onPressed: _start,
                icon: const Icon(Icons.play_arrow),
                label: Text(_best > 0 ? 'Play again' : 'Start game'),
              ),
              if (_best > 0) ...[
                const SizedBox(height: 8),
                Text(
                  'Best streak: $_best',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ],
          ),
        ),
        const SectionHeader('Quick lessons'),
        for (final l in _lessons)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: UI.card(context: context),
            child: ExpansionTile(
              shape: const Border(),
              collapsedShape: const Border(),
              title: Text(
                l.$1,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.$2, style: const TextStyle(fontSize: 16, height: 1.4)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _question() {
    final q = _questions[_i];
    final answered = _correct != null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (_i + (answered ? 1 : 0)) / _questions.length,
            minHeight: 8,
            backgroundColor: UI.border,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(
              'Question ${_i + 1} of ${_questions.length}',
              style: TextStyle(color: UI.muted),
            ),
            const Spacer(),
            const Icon(
              Icons.local_fire_department,
              color: Color(0xFFE65100),
              size: 20,
            ),
            const SizedBox(width: 4),
            Text(
              'Streak $_streak',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: UI.surfaceFor(context),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(18),
            ),
            border: Border.fromBorderSide(BorderSide(color: UI.border)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.person_outline, size: 18, color: UI.muted),
                  const SizedBox(width: 6),
                  Text(
                    'Unknown sender',
                    style: TextStyle(fontSize: 13, color: UI.muted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(q.text, style: const TextStyle(fontSize: 18, height: 1.4)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Is this a scam?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: UI.danger),
                onPressed: answered ? null : () => _answer(true),
                icon: const Icon(Icons.dangerous),
                label: const Text('Scam'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: UI.safe),
                onPressed: answered ? null : () => _answer(false),
                icon: const Icon(Icons.check_circle),
                label: const Text('Legit'),
              ),
            ),
          ],
        ),
        if (answered) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (_correct! ? UI.safe : UI.danger).withAlpha(25),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _correct! ? UI.safe : UI.danger),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _correct! ? Icons.check_circle : Icons.cancel,
                      color: _correct! ? UI.safe : UI.danger,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _correct! ? 'Correct!' : 'Not quite',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _correct! ? UI.safe : UI.danger,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'This one is ${q.isScam ? 'a scam' : 'legit'}. '
                  '${q.explanation}',
                  style: const TextStyle(fontSize: 16, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _next,
            child: Text(
              _i == _questions.length - 1 ? 'See results' : 'Next question',
            ),
          ),
        ],
      ],
    );
  }

  Widget _result() {
    final total = _questions.length;
    final title = _score >= total - 1
        ? 'Scam-proof!'
        : _score >= total ~/ 2
        ? 'Getting sharp'
        : 'Keep practicing';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, size: 80, color: Color(0xFFF9A825)),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'You scored $_score / $total',
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 4),
            Text(
              'Best streak: $_best',
              style: TextStyle(color: UI.muted, fontSize: 16),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _start, child: const Text('Play again')),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => setState(() => _started = false),
              child: const Text('Back to lessons'),
            ),
          ],
        ),
      ),
    );
  }
}
