# EpicStream architecture

EpicStream uses Flutter with feature-first MVVM. A feature owns its screens and presentation state. Features share data access through repositories. Riverpod constructs dependencies, GoRouter selects the active screen, and Dio supplies the HTTP client.

## Where code belongs

| Path | Responsibility |
| --- | --- |
| `lib/main.dart` | Resolve the launch environment and start the app inside a Riverpod `ProviderScope`. |
| `lib/app/config/` | Validate the environment and expose the resulting `AppConfig` through `appConfigProvider`. |
| `lib/app/epic_stream_app.dart` | Configure the root app, theme and environment banner. Connect the router to the widget tree. |
| `lib/app/router/` | Define routes and own the router provider. |
| `lib/core/enums/` and `lib/core/results.dart` | Define shared environment and error values and the `Result<T>` contract. |
| `lib/core/network/` | Create and dispose of the shared Dio instance. |
| `lib/data/services/` | Communicate with external data sources. |
| `lib/data/repositories/` | Coordinate data access for consumers and translate failures into application errors. |
| `lib/data/models/` | Hold data structures shared across features as they become necessary. |
| `lib/features/<feature>/` | Group feature-specific `views/`, `viewmodels/` and `widgets/` when a feature needs them. |
| `lib/shared/widgets/` | Share UI components used by multiple features. |
| `test/` | Mirror the relevant production paths and place reusable widget setup in `test/helpers/`. |

## Dependency direction

A view watches its ViewModel and sends it user actions. The ViewModel calls a repository. The repository uses a service, and the service uses the HTTP client. Services and repositories have no dependency on screens or navigation.

The provider registrations for movie data establish the following constructor dependencies.

| Provider | Creates | Reads |
| --- | --- | --- |
| `movieRepositoryProvider` | `MovieRepository` | `movieServiceProvider` |
| `movieServiceProvider` | `MovieService` | `dioProvider` |
| `dioProvider` | `Dio` | No other provider yet |

Riverpod owns the lifetime of the objects it creates. The providers that create Dio and GoRouter each register a disposal callback. Tests can override a dependency in a fresh scope without changing production registration.

## Startup and routing

The launch configuration resolves `APP_ENV` against the Flutter flavour. With no explicit environment, use the selected flavour, falling back to integration. Reject unknown names and conflicting values before starting the UI.

| Environment | Expected presentation |
| --- | --- |
| Integration | Green INT banner around the routed screen |
| Staging | Orange STG banner around the routed screen |
| Production | Routed screen without an environment banner |

The root widget must pass the instance from `appRouterProvider` to `MaterialApp.router` through `routerConfig`. The initial path is `/`, named `home`. Any environment banner must wrap the child supplied to the app builder. Production can omit the builder. A banner may render even if the routed screen was accidentally dropped, so test both together.

## Results and presentation state

Use `Success<T>` for a successful repository operation and `Failure<T>` for an expected failure described by `AppError`. The ViewModel translates the outcome into UI state. For asynchronous screens, use Riverpod's `AsyncValue` to express loading, data and errors. Keep user-facing error messages in the presentation layer.

## Verification and scope

Run **EpicStream Checks** in IntelliJ for formatting, analysis, tests and the 90% line coverage threshold. For a routing regression test, inject a router with a uniquely keyed destination and pump the real root app in each environment. Verify the destination and the expected banner behaviour without a network request.

Issue #3 establishes the wiring and conventions. Issue #4 covers TMDB credentials, HTTP options and mapping network and decoding failures. Issue #5 covers the navigation shell and tab behaviour.
