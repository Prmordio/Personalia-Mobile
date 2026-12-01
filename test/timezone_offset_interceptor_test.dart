import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/core/network/api_client.dart';
import 'package:personalia_app/core/network/timezone_offset_interceptor.dart';
import 'package:personalia_app/core/network/token_storage.dart';

class _NoopTokenStorage extends TokenStorage {
  @override
  Future<String?> read() async => null;
}

/// Relógio com fuso fixo: `DateTime` real sempre usa o fuso da máquina de teste.
class _FixedOffsetClock implements DateTime {
  _FixedOffsetClock(this.timeZoneOffset);
  @override
  final Duration timeZoneOffset;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Captura os headers da request depois dos interceptors, sem ir à rede.
class _CaptureAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      '{}',
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<String?> _headerFor(Duration offset) async {
  final adapter = _CaptureAdapter();
  final dio = Dio()
    ..httpClientAdapter = adapter
    ..interceptors.add(
      TimezoneOffsetInterceptor(clock: () => _FixedOffsetClock(offset)),
    );
  await dio.get('https://example.test/app/reports/weekly-summary');
  return adapter.requests.single.headers[TimezoneOffsetInterceptor.header]
      as String?;
}

void main() {
  test('sends_the_offset_in_minutes_for_brasilia', () async {
    expect(await _headerFor(const Duration(hours: -3)), '-180');
  });

  test('sends_the_offset_in_minutes_for_india', () async {
    expect(await _headerFor(const Duration(hours: 5, minutes: 30)), '330');
  });

  test('reads_the_clock_on_every_request_so_travel_changes_apply', () async {
    var offset = const Duration(hours: -3);
    final adapter = _CaptureAdapter();
    final dio = Dio()
      ..httpClientAdapter = adapter
      ..interceptors.add(
        TimezoneOffsetInterceptor(clock: () => _FixedOffsetClock(offset)),
      );
    await dio.get('https://example.test/a');
    offset = const Duration(hours: 1);
    await dio.get('https://example.test/b');
    expect(
      adapter.requests.map((r) => r.headers[TimezoneOffsetInterceptor.header]),
      ['-180', '60'],
    );
  });

  test('defaults_to_the_device_clock', () async {
    final adapter = _CaptureAdapter();
    final dio = Dio()
      ..httpClientAdapter = adapter
      ..interceptors.add(TimezoneOffsetInterceptor());
    await dio.get('https://example.test/a');
    expect(
      adapter.requests.single.headers[TimezoneOffsetInterceptor.header],
      '${DateTime.now().timeZoneOffset.inMinutes}',
    );
  });

  test('is_registered_on_ApiClient_dio_interceptors', () {
    final client = ApiClient(_NoopTokenStorage());
    expect(
      client.dio.interceptors.whereType<TimezoneOffsetInterceptor>(),
      hasLength(1),
    );
  });
}
