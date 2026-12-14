# ShopLite

Flutter shopping app for Android and iOS, built on the DummyJSON API (https://dummyjson.com).
This is a portfolio project: clean code and pixel-perfect UI matter more than speed.

## Stack
- Flutter 3.50 stable, Dart 3.14
- State: flutter_riverpod (Notifier / AsyncNotifier)
- Navigation: go_router
- Networking: dio
- Models: freezed + json_serializable
- Local database: drift
- Token storage: flutter_secure_storage
- Tests: flutter_test, mocktail, integration_test

## Commands
- Run: `flutter run`
- Analyze: `flutter analyze`
- Test: `flutter test`
- Code generation: `dart run build_runner build --delete-conflicting-outputs`
- Add a package: `flutter pub add <name>` (dev only: `flutter pub add dev:<name>`)

## Folder structure (feature-first)
lib/
  main.dart                 entry point with ProviderScope
  core/
    network/                dio client, interceptors, API endpoints
    router/                 go_router config and route names
    theme/                  AppColors, AppTextStyles, AppSpacing, AppRadius, AppTheme
    errors/                 failure and exception types
    widgets/                shared widgets used by 2+ features
    utils/                  extensions, formatters
  features/<feature>/       auth, products, cart, orders, profile
    data/                   API models, data sources, repository implementations
    domain/                 entities and abstract repositories (pure Dart)
    presentation/           screens, widgets, Riverpod providers and notifiers
test/                       mirrors lib/
design/                     Stitch screen PNGs

## Architecture rules
- Dependencies point inward: presentation -> domain <- data.
- domain/ is pure Dart: no Flutter, dio or drift imports.
- Screens never call dio or drift directly; they go through providers and repositories.
- Screens handle AsyncValue with .when(data:, loading:, error:).
- setState only for purely local UI state (text fields, toggles, animations).
- All routes are defined in core/router.
- Use the same Material import as lib/main.dart (package:material_ui/material_ui.dart).

## Design rules
- Designs come from Google Stitch. DESIGN.md in the root holds the design rules;
  design/ holds one PNG per screen (login.png, home.png, product_detail.png, ...).
- Build each screen to match its PNG pixel for pixel: sizes, spacing, colors, typography, corner radius.
- Screen frame is 412 x 915 logical pixels.
- Use tokens from core/theme only. Never hard-code colors, font sizes, spacing or radius in widgets.
- Support light and dark themes from the start.
- Prefer const constructors; split large build methods into small widgets.

## Naming
- Files: snake_case (product_list_screen.dart). Classes: PascalCase.
- Screens end with Screen, notifiers with Notifier, providers with Provider.
- Repositories: ProductRepository (abstract, in domain) and ProductRepositoryImpl (in data).

## How to work
- One screen or feature per task; keep changes small.
- Before coding, state the plan and which files will change.
- Add unit tests for repositories and notifiers.
- After every change, run `flutter analyze` and `flutter test`, and fix all warnings and failures.
- Don't add a package without explaining why.
- Don't change android/ or ios/ unless the task needs it, and say why.
- Add short comments to non-obvious code. I must be able to explain every line in an interview.
- Don't run git commit or git push. I review and commit myself.