# EpicStream architecture

[Back to EpicStream](../README.md)

EpicStream groups screens by feature so that related changes stay together. Shared code handles configuration, navigation and network access. Riverpod connects these parts through providers, objects that supply values or create dependencies when needed.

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
| `lib/data/repositories/` | Give features a shared entry point for data access. |
| `lib/features/<feature>/` | Group feature-specific `views/`, `viewmodels/` and `widgets/` when a feature needs them. |
| `test/` | Mirror the relevant production paths and place reusable widget setup in `test/helpers/`. |

## Dependency direction

[MovieRepository](../lib/data/repositories/movie_repository.dart) currently holds a [MovieService](../lib/data/services/movie_service.dart), which holds the Dio HTTP client. Neither class has a method to fetch films yet.

The provider registrations for movie data establish the following constructor dependencies.

| Provider | Creates | Reads |
| --- | --- | --- |
| `movieRepositoryProvider` | `MovieRepository` | `movieServiceProvider` |
| `movieServiceProvider` | `MovieService` | `dioProvider` |
| `dioProvider` | `Dio` | `tmdbConfigProvider` and `appConfigProvider` |

Riverpod owns the lifetime of the objects it creates. The providers that create Dio and GoRouter each register a disposal callback. Tests can override a dependency in a fresh scope without changing production registration.

## Startup and routing

1. [main.dart](../lib/main.dart) checks the [launch environment](environments.md) and supplies the configuration inside `ProviderScope`, the widget that shares provider values with the app.
2. [EpicStreamApp](../lib/app/epic_stream_app.dart) passes the router from `appRouterProvider` to `MaterialApp.router` through `routerConfig`. The initial route is `home` at `/`. Outside production, the banner wraps the routed child.
3. [HomeScreen](../lib/features/home/views/home_screen.dart) opens Search with `context.pushNamed(AppRoute.search.name)`. Watchlist also checks a [feature flag](feature-flags.md). The [router](../lib/app/router/app_router.dart) applies that rule to direct links.

## When a screen needs data

The project follows the Model–View–ViewModel (MVVM) convention. The current features contain views only. When adding presentation logic, use this flow.

```mermaid
flowchart LR
    View -->|User action| VM[ViewModel]
    VM --> Repository --> Service --> Dio
```

A view displays state and sends actions to its ViewModel. The ViewModel prepares data for display. The repository coordinates access to models, the objects that represent data. Keep navigation and screen code out of services and repositories. Add shared models under `lib/data/models/` and reusable components under `lib/shared/widgets/` when needed.

Use `Success<T>` for a successful repository operation and `Failure<T>` for an expected failure described by `AppError`. The ViewModel translates the outcome into UI state. For asynchronous screens, use Riverpod's `AsyncValue` to express loading, data and errors. Keep user-facing error messages in the presentation layer.

## Verify a routing change

Run [the local checks](testing.md) or **EpicStream Checks** in IntelliJ. For a routing regression test, inject a router with a uniquely keyed destination and pump the real root app in each environment. Verify the destination and the expected banner behaviour without a network request.

See the [root widget tests](../test/app/epic_stream_app_test.dart) and the [network error mapping](networking.md#request-results).
