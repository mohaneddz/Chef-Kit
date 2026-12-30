import 'package:chefkit/domain/cooking/voice_command.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hears a command inside a sentence in each language', () {
    expect(voiceCommandIn('OK, next please', 'en'), VoiceCommand.next);
    expect(voiceCommandIn('Répète', 'fr'), VoiceCommand.repeat);
    expect(voiceCommandIn('ولي للي قبل', 'ar'), VoiceCommand.back);
    expect(voiceCommandIn('زيد', 'ar'), VoiceCommand.next);
  });

  test('hears finish and repeat', () {
    expect(voiceCommandIn('I am done', 'en'), VoiceCommand.finish);
    expect(voiceCommandIn('repeat', 'en'), VoiceCommand.repeat);
    expect(voiceCommandIn('terminer', 'fr'), VoiceCommand.finish);
    expect(voiceCommandIn('خلاص', 'ar'), VoiceCommand.finish);
  });

  test('understands other ways of saying it', () {
    expect(voiceCommandIn('ارجع', 'ar'), VoiceCommand.back);
    expect(voiceCommandIn('قدّم', 'ar'), VoiceCommand.next);
    expect(voiceCommandIn('أرجع', 'ar'), VoiceCommand.back);
    expect(voiceCommandIn('go forward', 'en'), VoiceCommand.next);
    expect(voiceCommandIn('avancez', 'fr'), VoiceCommand.next);
  });

  test('takes the last command said and ignores other talk', () {
    expect(voiceCommandIn('next no go back', 'en'), VoiceCommand.back);
    expect(voiceCommandIn('the nextdoor bakery', 'en'), isNull);
  });
}
