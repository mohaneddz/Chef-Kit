/// What a cook can say while their hands are busy.
enum VoiceCommand { next, back, repeat, stop }

const _words = {
  'en': {
    VoiceCommand.next: ['next', 'continue'],
    VoiceCommand.back: ['back', 'previous'],
    VoiceCommand.repeat: ['repeat', 'again'],
    VoiceCommand.stop: ['stop', 'quiet'],
  },
  'fr': {
    VoiceCommand.next: ['suivant', 'suivante', 'continue'],
    VoiceCommand.back: ['retour', 'précédent', 'précédente'],
    VoiceCommand.repeat: ['répète', 'répéter', 'encore'],
    VoiceCommand.stop: ['stop', 'arrête', 'silence'],
  },
  // Standard Arabic and the Algerian words for the same thing.
  'ar': {
    VoiceCommand.next: ['التالي', 'التالية', 'بعدها', 'الجاية', 'زيد'],
    VoiceCommand.back: ['السابق', 'السابقة', 'رجوع', 'ارجع', 'ولي'],
    VoiceCommand.repeat: ['أعد', 'اعد', 'كرر', 'عاود'],
    VoiceCommand.stop: ['توقف', 'قف', 'أسكت', 'اسكت', 'حبس'],
  },
};

/// The command in [heard], taking the last one said when there are several.
VoiceCommand? voiceCommandIn(String heard, String language) {
  final commands = _words[language] ?? _words['en']!;
  final spoken = heard.toLowerCase().split(
    RegExp(r'[^\p{L}\p{M}]+', unicode: true),
  );
  for (final word in spoken.reversed) {
    for (final MapEntry(key: command, value: words) in commands.entries) {
      if (words.contains(word)) return command;
    }
  }
  return null;
}
