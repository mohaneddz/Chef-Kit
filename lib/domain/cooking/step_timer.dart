/// The waiting time a step mentions, such as "bake for 25 minutes". The longer
/// end of a range is used.
Duration? timerIn(String step) {
  final match = RegExp(
    r'(\d+)(?:\s*(?:-|to|à|أو|إلى)\s*(\d+))?\s*'
    r'(hours?|hrs?|heures?|ساعة|ساعات|minutes?|mins?|دقيقة|دقائق)',
    caseSensitive: false,
  ).firstMatch(step);
  if (match == null) return null;
  final amount = int.parse(match.group(2) ?? match.group(1)!);
  if (amount == 0) return null;
  final unit = match.group(3)!.toLowerCase();
  final isHours = unit.startsWith('h') || unit.startsWith('س');
  return isHours ? Duration(hours: amount) : Duration(minutes: amount);
}
