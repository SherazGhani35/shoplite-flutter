# Auth

## What it does
Log in with a DummyJSON username and password. The session is kept on the device, so the user
stays logged in after closing the app. Log out deletes the tokens and returns to Login.

## Flow
```
LoginScreen
  → LoginNotifier (autoDispose)
  → AuthRepository (domain, abstract)
  → AuthRepositoryImpl (data)
  → AuthRemoteDataSource (dio) → POST /auth/login
  → tokens saved in flutter_secure_storage
  → SessionNotifier.setUser(user)
  → router redirect → Home
```

On app start:
```
routerProvider reads SessionNotifier → build() → getCurrentUser()
  loading / error → Splash (spinner / Retry)
  null            → Login
  user            → Home
```

## Key decisions
- **Clean architecture:** presentation → domain ← data. Domain is pure Dart, so it is easy to test
  and does not depend on Flutter, dio or storage.
- **Typed failures:** DioException is converted into Failure types in the data layer. Screens never
  see dio errors; they show friendly messages (Login shows the API's message).
- **Map body, no request DTOs:** the login body is a small Map; request DTOs added boilerplate
  without real benefit here.
- **AsyncValue as UI state:** no custom Resource/UiState wrapper. Screens use `.when(data, loading, error)`.
- **LoginNotifier is autoDispose:** its state only matters while Login is open; leaving the screen
  clears old errors.
- **SessionNotifier is keepAlive:** the logged-in user is needed for the whole app lifetime.
- **No auto-retry for the session:** a failed check shows Retry on Splash; the user decides when
  to try again.
- **Router listens, not watches:** `ref.listen` copies the session into a `ValueNotifier` used as
  `refreshListenable`. `ref.watch` would rebuild the provider and create a new GoRouter on every
  session change, losing the navigation stack.
- **Screens never navigate after login/logout:** they only change the session; the redirect
  decides where to go. All rules live in one place.
- **NoTransitionPage for Splash and Login:** the app chooses the start screen, the user did not
  navigate, so there is no slide/zoom animation.
- **Tokens in flutter_secure_storage:** Keychain on iOS, encrypted storage on Android. Never in
  shared_preferences (plain text).
- **AuthInterceptor:** adds the Bearer token to every request automatically.

## Tests
mocktail for mocks, `ProviderContainer.test` with overrides for Riverpod.
- `AuthRepositoryImpl`: success, failures, token saving and clearing.
- `LoginNotifier`: loading, success, error, clearError.
- `SessionNotifier`: build (loading, user, null, failure), setUser, logout, retry.
- Router (`test/core/router/app_router_test.dart`): widget tests with the real app and a mock
  repository; checks the path for loading, error, logged out, logged in, after login and after logout.

## Open items
- Token refresh on 401; when refresh fails, log out and show
  "Your session expired. Please log in again."
- `UnauthorizedFailure` type.
- AutofillGroup + onFieldSubmitted on the Login form.
- LogInterceptor logs password and tokens in debug builds.
- `dio_client` imports `auth_providers` (core → feature dependency).
- Missing tests: dio_error_mapper, AuthLocalDataSource, LoginScreen widget test.

## Interview questions

**Why is the session provider keepAlive, but the login provider autoDispose?**
autoDispose cleans a provider up when no screen uses it. The login provider is only needed on the
Login screen, so it cleans up when I leave, and next time it starts fresh. Almost every screen needs
to know who is logged in, so the session stays alive for the whole app.

**How does the app know the user is already logged in?**
On start, the router reads the session provider. Its build method checks the saved token and loads
the user. Meanwhile the user sees Splash. Then the router sends them to Home or Login.

**Why does the router use ref.listen and not ref.watch?**
go_router only understands a Listenable. ref.listen copies the session into a ValueNotifier that is
the refreshListenable, so go_router runs redirect again on every change. watch would rebuild the
provider and create a new GoRouter, losing the navigation history.

**What does the redirect do?**
It is a gatekeeper: loading or error → Splash, nobody logged in → Login, logged in but on
Splash/Login → Home, otherwise go where the user asked.

**Why don't screens call context.go after login or logout?**
Then the navigation rules would be spread across screens. Screens only change the session; the
router reacts. All rules are in one place and easy to test.

**Where do you handle Dio errors, and why there?**
In the data layer: DioException becomes my own Failure types. Screens and domain never know about
Dio, so changing the HTTP library only changes the data layer.

**Why an abstract repository and an Impl class?**
The abstract class says what the app can do; the Impl says how (dio, secure storage). In tests I
pass a mock instead, so I can test notifiers without a real API.

**Where do you save the token?**
flutter_secure_storage: Keychain on iOS, encrypted storage on Android. Tokens are like passwords,
so not shared_preferences, which is plain text.

**Why AsyncValue and not your own state class?**
It already has loading, data and error. A custom wrapper would be extra code doing the same thing.

**Why no automatic retry when the session check fails?**
If the internet is down, retrying by itself doesn't help and wastes battery. The user taps Retry.

**How do you test the router?**
Widget tests with the real app and a mock repository. Each test makes the mock return loading, an
error, no user or a user, then checks the router's path. Login and logout are tested too.
