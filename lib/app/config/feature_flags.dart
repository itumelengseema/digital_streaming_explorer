import 'package:digital_streaming_explorer/core/enums/app_environment.dart';

class FeatureFlags {
  FeatureFlags({required this.watchlistEnabled});

  final bool watchlistEnabled;

  factory FeatureFlags.forEnvironment(AppEnvironment environment){
    return switch(environment){


      AppEnvironment.integration =>  FeatureFlags(watchlistEnabled: true),

      AppEnvironment.staging =>  FeatureFlags(watchlistEnabled: true),

      AppEnvironment.production =>  FeatureFlags(watchlistEnabled: true),
      };
    }
  }

