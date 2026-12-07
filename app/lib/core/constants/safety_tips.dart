import 'package:flutter/material.dart';

class SafetyTip {
  final IconData icon;
  final String title;
  final String body;
  const SafetyTip(this.icon, this.title, this.body);
}

const List<SafetyTip> safetyTips = [
  SafetyTip(
    Icons.password,
    'OTP & PIN',
    'Banks and wallets never ask for your PIN or OTP by message or call. '
        'Never share them, even with someone who sounds official.',
  ),
  SafetyTip(
    Icons.link_off,
    'Fake links',
    'Check the domain carefully. Scammers register look-alike addresses '
        'such as extra words or odd endings (.xyz, .top). Type the official '
        'address yourself instead of tapping the link.',
  ),
  SafetyTip(
    Icons.card_giftcard,
    'Prize scams',
    'If you did not enter a draw, you did not win. Real programs do not '
        'ask you to pay a fee or call a private number to claim money.',
  ),
  SafetyTip(
    Icons.timer_outlined,
    'Urgent threats',
    '"Your account will be blocked in 2 hours" is a pressure tactic. Stop, '
        'breathe, and contact the company through its official channel.',
  ),
  SafetyTip(
    Icons.verified_user_outlined,
    'Verify senders',
    'Unknown number claiming to be your bank, courier or a relative? Call '
        'the official number or the real person before acting.',
  ),
];
