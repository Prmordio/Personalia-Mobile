import 'package:dio/dio.dart';

/// Envia `X-Timezone-Offset` (minutos em relação ao UTC, ex.: -180 em Brasília) em toda
/// request, para o backend calcular "hoje"/"semana" no fuso do aparelho (ADR 0001, D5).
/// Calculado a cada request: o fuso muda em viagem. Não identifica o usuário.
class TimezoneOffsetInterceptor extends Interceptor {
  TimezoneOffsetInterceptor({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const header = 'X-Timezone-Offset';
  final DateTime Function() _clock;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers[header] = '${_clock().timeZoneOffset.inMinutes}';
    handler.next(options);
  }
}
