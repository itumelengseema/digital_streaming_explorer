import 'package:digital_streaming_explorer/app/config/app_config.dart';
import 'package:digital_streaming_explorer/app/config/app_config_provider.dart';
import 'package:digital_streaming_explorer/core/enums/app_environment.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('appConfigProvider', () {
    test('requires configuration to be supplied at startup', () {
      final container = ProviderContainer.test();

      expect(
        () => container.read(appConfigProvider),
        throwsA(
          isA<ProviderException>().having(
            (error) => error.exception,
            'exception',
            isA<StateError>().having(
              (error) => error.message,
              'message',
              'AppConfig must be provided at startup.',
            ),
          ),
        ),
      );
    });

    test('keeps configuration overrides isolated between containers', () {
      final containers = <ProviderContainer>[];
      final configs = <AppConfig>[];
      for (final environment in AppEnvironment.values) {
        final config = AppConfig(environment: environment);
        configs.add(config);
        containers.add(
          ProviderContainer.test(
            overrides: [appConfigProvider.overrideWithValue(config)],
          ),
        );
      }

      for (var index = 0; index < containers.length; index++) {
        expect(containers[index].read(appConfigProvider), same(configs[index]));
      }
    });
  });
}
