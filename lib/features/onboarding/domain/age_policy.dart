/// Regras de idade do cadastro (ADR 0002, D2). Funções puras: a idade é só calculada no
/// aparelho e nunca vai para analytics, logs ou Crashlytics (é dado pessoal de menor).
library;

/// Idade mínima usada enquanto o Remote Config não responde. O backend (`MIN_USER_AGE`)
/// é quem decide; o app só antecipa a interface.
const defaultMinUserAge = 16;

/// Maioridade usada para o checkbox dos responsáveis e para os sinais de anúncio.
const adultAge = 18;

/// Piso de idade mínima: 16 em todos os países (ADR 0002). Na UE, 13 a 15 anos exigem
/// consentimento parental verificável para dado de saúde (GDPR Art. 8 e 9).
const minUserAgeFloor = 16;

/// Teto de `min_user_age`. Valores acima disso não fazem sentido para o produto.
const minUserAgeCeiling = 21;

/// Lê `min_user_age` do Remote Config. Valor vazio, inválido ou fora de
/// `[minUserAgeFloor, minUserAgeCeiling]` cai no padrão de 16. Nunca permite menor de 16,
/// mesmo que o Remote Config peça: o servidor aplica a mesma faixa.
int parseMinUserAge(String raw) {
  final value = int.tryParse(raw.trim());
  if (value == null || value < minUserAgeFloor || value > minUserAgeCeiling) {
    return defaultMinUserAge;
  }
  return value;
}

/// Anos completos na data local de [today]. Quem faz aniversário hoje já conta a nova
/// idade; nascido em 29/02 completa anos em 01/03 nos anos não bissextos.
int ageOn(DateTime birthDate, DateTime today) {
  var age = today.year - birthDate.year;
  final hadBirthday =
      today.month > birthDate.month ||
      (today.month == birthDate.month && today.day >= birthDate.day);
  if (!hadBirthday) age--;
  return age;
}

enum AgeBand {
  /// Abaixo da idade mínima: o backend recusa e o app mostra o bloqueio.
  belowMinimum,

  /// Entre a idade mínima e 17 anos: exige a ciência dos responsáveis.
  minor,
  adult,
}

AgeBand ageBandOf(int age, {required int minAge}) {
  if (age < minAge) return AgeBand.belowMinimum;
  if (age < adultAge) return AgeBand.minor;
  return AgeBand.adult;
}

/// `true` para menores de 18 (inclui quem está abaixo da idade mínima).
bool isMinorAt(DateTime birthDate, DateTime today) =>
    ageOn(birthDate, today) < adultAge;

/// Data `dd/mm/aaaa` do backend; `null` se vier em outro formato.
DateTime? parseBrDate(String? value) {
  final parts = (value ?? '').split('/');
  if (parts.length != 3) return null;
  final day = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final year = int.tryParse(parts[2]);
  if (day == null || month == null || year == null) return null;
  final date = DateTime(year, month, day);
  // DateTime normaliza 31/02 para março: data inexistente não é aceita.
  if (date.day != day || date.month != month) return null;
  return date;
}

/// A conta só é excluída quando o **backend** recusou a idade (`AGE_BELOW_MINIMUM`) e o
/// onboarding ainda não terminou. Uma conta adulta (onboarding concluído) nunca é apagada,
/// nem por validação local.
bool shouldDeleteAccountOnAgeBlock({
  required bool rejectedByBackend,
  required bool onboardingCompleted,
}) => rejectedByBackend && !onboardingCompleted;
