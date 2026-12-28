# Networking with TMDB

[Back to EpicStream](../README.md)

The Movie Database (TMDB) provides an application programming interface (API) for catalogue data. EpicStream configures a shared Dio client so each request follows the same authentication and error handling rules. The current screens do not request catalogue data.

## Configure live requests

The [Dio provider](../lib/core/network/dio_provider.dart) validates the settings when first used. Skip this setup for [automated tests](testing.md).

1. Create a [local configuration file](environments.md#local-configuration) for your flavour.
2. Create a [TMDB account](https://www.themoviedb.org/).
3. Navigate to [API settings](https://www.themoviedb.org/settings/api).
4. Obtain your API Read Access Token.
5. Set `TMDB_ACCESS_TOKEN` in your local configuration file. Supply the raw token without the `Bearer` prefix.
6. Launch with the file as shown in the [environment guide](environments.md#local-configuration).

[TmdbConfig](../lib/app/config/tmdb_config.dart) requires a non-empty token and positive timeouts in milliseconds. Both URLs must use HTTPS on port 443 with no embedded credentials, query or fragment. Use `api.themoviedb.org` for the API and `image.tmdb.org` for images.

Never commit credentials or put them in the example file. Values compiled into a distributed app can be extracted. Keep privileged credentials on a trusted server.

## Follow a request

An interceptor is code that runs as a request leaves or a response arrives. The [authentication interceptor](../lib/core/network/interceptors/tmdb_auth_interceptor.dart) checks the destination against the API host and port before adding the authorisation header. It rejects untrusted destinations and disables automatic redirects.

The [logging interceptor](../lib/core/network/interceptors/logging_interceptor.dart) runs only in debug builds outside production with `ENABLE_LOGGING=true`. It records the method, a filtered endpoint, status, duration and error type where available. It omits headers, query values and bodies. For example, movie identifiers appear as `/movie/{id}`.

## Request results

[executeRequest](../lib/core/network/request_handler.dart) expects a JSON object. It passes the object to a decoder, a function that converts JSON into a Dart value. Return values become `Success<T>`, where `T` is the value type. Throw `FormatException` for missing or incorrectly typed required fields.

The helper and [DioErrorMapper](../lib/core/network/dio_error_mapper.dart) turn expected errors into `Failure<T>` with an `AppError`.

| Example | Error |
| --- | --- |
| Unexpected JSON shape or decoding format error | `invalidResponse` |
| Connection failure | `network` |
| Timeout or HTTP 408 | `timeout` |
| HTTP 401, 403 or 404 | `unauthorized`, `forbidden` or `notFound` respectively |
| HTTP 500–599 | `server` |
| Unmapped status or cancellation | `unknown` |

See the [request tests](../test/core/network/request_handler_test.dart) for examples. The [TMDB data mapping](../design/tmdb/TMDB-DATA-MAPPING.md) describes design examples and planned endpoints.
