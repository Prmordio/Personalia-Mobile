/// Período do dia para a saudação (`homeGreeting`): manhã até 11h59, tarde até 17h59.
String greetingPeriod(DateTime now) {
  if (now.hour < 12) return 'morning';
  if (now.hour < 18) return 'afternoon';
  return 'evening';
}

/// Primeiro nome para a saudação; `null` se não houver nome. Exibido como está (pode ter
/// emoji/pontuação). É PII: nunca enviar para analytics nem logs.
String? firstName(String? fullName) {
  final trimmed = fullName?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  return trimmed.split(RegExp(r'\s+')).first;
}
