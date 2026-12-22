import 'package:digital_streaming_explorer/core/enums/app_environment.dart';

class AppConfig {
  const AppConfig({required this.environment});

  final AppEnvironment environment;

  factory AppConfig.fromEnvironment(String name, String? flavor) {
    if (flavor != null && name != flavor) {
      throw StateError('APP_ENV must match the selected flavour.');
    }

    return AppConfig(environment: AppEnvironment.values.byName(name));
  }
}
