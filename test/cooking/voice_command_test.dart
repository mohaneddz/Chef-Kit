import 'package:chefkit/domain/cooking/voice_command.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hears a command inside a sentence in each language', () {
    expect(voiceCommandIn('OK, next please', 'en'), VoiceCommand.next);
    expect(voiceCommandIn('Répète', 'fr'), VoiceCommand.repeat);
    expect(voiceCommandIn('ولي للي قبل', 'ar'), VoiceCommand.back);
    expect(voiceCommandIn('زيد', 'ar'), VoiceCommand.next);
  });

  test('takes the last command said and ignores other talk', () {
    expect(voiceCommandIn('next no go back', 'en'), VoiceCommand.back);
    expect(voiceCommandIn('the nextdoor bakery', 'en'), isNull);
  });
}
