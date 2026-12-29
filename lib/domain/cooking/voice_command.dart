/// What a cook can say while their hands are busy.
enum VoiceCommand { next, back, repeat, finish, stop }

const _words = {
  'en': {
    VoiceCommand.next: 'next continue forward ahead skip advance onward',
    VoiceCommand.back: 'back previous before return rewind backward backwards',
    VoiceCommand.repeat: 'repeat again replay reread read pardon',
    VoiceCommand.finish: 'finish finished done end exit complete',
    VoiceCommand.stop: 'stop quiet pause silence mute cancel enough',
  },
  'fr': {
    VoiceCommand.next:
        'suivant suivante continue continuer continuez avance avancer avancez après ensuite prochain prochaine passe',
    VoiceCommand.back:
        'retour précédent précédente arrière reviens revenir recule reculer reculez',
    VoiceCommand.repeat:
        'répète répéter répétez encore relis relire redis pardon',
    VoiceCommand.finish: 'terminer terminé termine fini finir fin quitter',
    VoiceCommand.stop: 'stop arrête arrêter arrêtez silence pause suffit',
  },
  // Standard Arabic and the Algerian words for the same thing.
  'ar': {
    VoiceCommand.next:
        'التالي التالية بعدها الجاية زيد قدم قدام القدام للأمام تقدم كمل واصل استمر تابع بعد موراها',
    VoiceCommand.back:
        'السابق السابقة رجوع ارجع رجع ولي للخلف الخلف قبل قبلها اللور لور',
    VoiceCommand.repeat: 'أعد أعدها كرر عاود عاودها ثاني تاني اقرأ',
    VoiceCommand.finish: 'انتهيت انتهى خلاص كملت خلصت إنهاء انهي اخرج خرج',
    VoiceCommand.stop: 'توقف قف وقف اسكت حبس كفى صمت بركا',
  },
};

/// Lower case, and Arabic without its vowel marks or hamza seats, which the
/// recogniser writes inconsistently.
String _plain(String text) => text
    .toLowerCase()
    .replaceAll(RegExp('[\u064B-\u0652\u0640]'), '')
    .replaceAll(RegExp('[أإآ]'), 'ا');

/// The command in [heard], taking the last one said when there are several.
VoiceCommand? voiceCommandIn(String heard, String language) {
  final commands = _words[language] ?? _words['en']!;
  final spoken = _plain(heard).split(RegExp(r'[^\p{L}\p{M}]+', unicode: true));
  for (final word in spoken.reversed) {
    for (final MapEntry(key: command, value: words) in commands.entries) {
      if (_plain(words).split(' ').contains(word)) return command;
    }
  }
  return null;
}
