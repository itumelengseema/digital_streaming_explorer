import 'package:digital_streaming_explorer/core/enums/app_error.dart';
import 'package:digital_streaming_explorer/core/network/dio_provider.dart';
import 'package:digital_streaming_explorer/core/network/request_handler.dart';
import 'package:digital_streaming_explorer/core/results.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/network.dart';

void main() {
  group('executeRequest', () {
    Future<Result<int>> run(
      String body, {
      int status = 200,
      int Function(Map<String, Object?>)? decode,
    }) {
      final dio = networkContainer().read(dioProvider);
      dio.httpClientAdapter = MemoryAdapter(body: body, status: status);
      return executeRequest<int>(
        request: () => dio.get<Object?>('/movie/42'),
        decode: decode ?? (_) => fail('Decoder should not run'),
      );
    }

    Matcher failure(AppError error) =>
        isA<Failure<int>>().having((result) => result.error, 'error', error);

    test('returns the decoded value as Success<int>', () async {
      final result = await run(
        '{"id":42}',
        decode: (json) => json['id'] as int,
      );
      expect(
        result,
        isA<Success<int>>().having((value) => value.data, 'data', 42),
      );
    });
    for (final entry in const {
      401: AppError.unauthorized,
      403: AppError.forbidden,
      404: AppError.notFound,
      408: AppError.timeout,
      429: AppError.unknown,
      503: AppError.server,
    }.entries) {
      test('returns Failure<int> for HTTP ${entry.key}', () async {
        expect(await run('{}', status: entry.key), failure(entry.value));
      });
    }
    for (final body in ['{"id":', 'null', '[]', '42', 'true', '"text"', '']) {
      test(
        'rejects malformed or non-object JSON "$body" before decoding',
        () async {
          expect(await run(body), failure(AppError.invalidResponse));
        },
      );
    }
    test('maps decoder FormatException to invalidResponse', () async {
      final result = await run(
        '{}',
        decode: (_) => throw const FormatException('missing id'),
      );
      expect(result, failure(AppError.invalidResponse));
    });
  });
}
