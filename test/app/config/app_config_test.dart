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

      for (final environment in AppEnvironment.values) {
        test('accepts ${environment.name} when flavour is null', () {
          // Arrange
          final name = environment.name;

          // Act
          final config = AppConfig.fromEnvironment(name, null);

          // Assert
          expect(config.environment, environment);
        });
      }

      test('throws ArgumentError for an unknown environment', () {
        expect(
          () => AppConfig.fromEnvironment('unknown', null),
          throwsArgumentError,
        );
      });

      test('rejects an unknown environment even when flavour matches', () {
        expect(
          () => AppConfig.fromEnvironment('unknown', 'unknown'),
          throwsArgumentError,
        );
      });

      for (final environment in AppEnvironment.values) {
        for (final flavour in AppEnvironment.values) {
          if (environment == flavour) continue;
          test('rejects ${environment.name} with ${flavour.name} flavour', () {
            expect(
              () => AppConfig.fromEnvironment(environment.name, flavour.name),
              throwsStateError,
            );
          });
        }
      }
    });
  });
}
