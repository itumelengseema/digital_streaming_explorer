import 'package:digital_streaming_explorer/app/config/app_config_provider.dart';
import 'package:digital_streaming_explorer/app/config/feature_flags.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final featureFlagsProvider = Provider<FeatureFlags>((ref) {
  final environment = ref.watch(appConfigProvider).environment;
  return FeatureFlags.forEnvironment(environment);
});
