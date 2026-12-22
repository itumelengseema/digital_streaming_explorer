import 'package:digital_streaming_explorer/app/config/app_config.dart';
import 'package:digital_streaming_explorer/core/enums/app_environment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppConfig', () {
    group('fromEnvironment', () {
      for (final environment in AppEnvironment.values) {
        test('returns ${environment.name} when flavour matches', () {
          // Arrange
          final name = environment.name;

          // Act
          final config = AppConfig.fromEnvironment(name, name);

          // Assert
          expect(config.environment, environment);
        });
      }

      test('accepts a valid environment when flavour is null', () {
        // Arrange
        const name = 'integration';

        // Act
        final config = AppConfig.fromEnvironment(name, null);

        // Assert
        expect(config.environment, AppEnvironment.integration);
      });

      test('throws ArgumentError for an unknown environment', () {
        expect(
          () => AppConfig.fromEnvironment('unknown', null),
          throwsArgumentError,
        );
      });

      test('throws StateError when flavour does not match', () {
        expect(
          () => AppConfig.fromEnvironment('integration', 'production'),
          throwsStateError,
        );
      });
    });
  });
}
