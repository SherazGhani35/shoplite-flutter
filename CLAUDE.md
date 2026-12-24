# ShopLite

Flutter shopping app for Android and iOS, built on the DummyJSON API (https://dummyjson.com).
This is a portfolio project: clean code and pixel-perfect UI matter more than speed.

## Stack
- Flutter 3.50 stable, Dart 3.14
- State: flutter_riverpod (Notifier / AsyncNotifier)
- Providers are written by hand (no riverpod_generator), so every line is easy to explain.
- Navigation: go_router
- Bottom navigation uses go_router StatefulShellRoute (each tab keeps its own state).
- Networking: dio
- Models: freezed + json_serializable
- Local database: drift
- Token storage: flutter_secure_storage
- Tests: flutter_test, mocktail, integration_test
- Images: cached_network_image; icons from Material Icons; SVG logo via flutter_svg
- Font: Inter bundled in assets/fonts (no runtime download)
- Connectivity: connectivity_plus
- Saved settings (theme choice, recent searches): shared_preferences

## Commands
- Run: `flutter run`
- Analyze: `flutter analyze`
- Test: `flutter test`
- Code generation: `dart run build_runner build`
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
assets/images/              illustrations and logo (bundled in the app)
assets/fonts/               Inter font files (Regular, Medium, SemiBold, Bold)
api.http                    sample DummyJSON requests (REST Client)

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
- Tap targets are at least 48 x 48; icon-only buttons have a tooltip or semantic label.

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
- Git flow goes through the pr-manager agent (.claude/agents/pr-manager.md), not the main chat:
  "start <feature>" creates the branch; "finish" makes one commit, pushes, opens the PR and gives a CI report;
  it merges into main only when I say "merge". Outside the agent, don't run git commit or push.

## Pricing rules
- Discounted price = price × (1 − discountPercentage / 100), rounded to 2 decimals.
- Product cards, Product detail and cart rows show the discounted price; Product detail also shows the original price struck through.
- Cart Subtotal = sum of original price × quantity.
- Cart Discount = sum of (original − discounted) × quantity.
- Cart Total = Subtotal − Discount (equals the sum of discounted price × quantity).
- Calculate money with integer cents or a decimal type, never by adding doubles directly.

## API (DummyJSON)
- Base URL: https://dummyjson.com. Test user: emilys / emilyspass. Real request examples are in api.http.
- Endpoints: POST /auth/login, GET /auth/me, POST /auth/refresh, GET /products?limit=&skip=,
  GET /products/search?q=, GET /products/categories, GET /products/category/{slug},
  GET /products/{id}, POST /carts/add.
- List responses include total, skip and limit; use them for infinite scroll.
- brand can be missing (for example groceries): keep it nullable and hide the brand line.
- rating has 2 decimals; show 1 (4.94 -> 4.9). There is no review count, so never show one.
- availabilityStatus is "In Stock", "Low Stock" or "Out of Stock".
- DummyJSON only simulates writes and does not store them: the cart and orders live locally in drift.
- The Home promo banner has no API: banners come from a local data source (title, subtitle, category slug).
  The "UP TO X% OFF" badge uses the highest discountPercentage in that category. Explore selects that category on Home.
- Convert DioException into typed failures in data/. Screens show friendly messages; the Login error shows the API's message.

## Screens and design files
| Screen | Files in design/ |
| --- | --- |
| Login | login.png, login_error.png |
| Home | home.png, home_loading.png, home_error.png, home_offline.png |
| Search | search_initial.png, search.png, search_empty.png |
| Product detail | product_detail.png |
| Cart | cart.png, cart_empty.png |
| Checkout | checkout.png, checkout_address_sheet.png |
| Order status | order_status.png |
| My orders | orders.png, orders_empty.png |
| Profile | profile.png |
| Dark mode | Not designed yet. Until the files exist, build dark mode from the dark colors in DESIGN.md. |

## Icons and images
- Icons: Material Icons only. Outlined by default; filled for the active bottom navigation tab.
- Illustrations and the logo live in assets/images/. Never draw them in code.
- Draw the grey rounded tile behind illustrations in Flutter with theme colors, so it works in dark mode.
- Product images and avatars come from the API via cached_network_image, with a placeholder on the image-background color.

## Behaviour rules
- Theme: follow the system theme until the user uses the Dark mode toggle, then save and use their choice.
- Log out asks for confirmation in a dialog first.
- Every submit button (Log in, Place order, Save address) shows a spinner and is disabled while its request runs, so nothing is submitted twice.
- Bottom sheets with forms move above the keyboard and scroll.
- After an order is placed: clear the cart, then navigate to Order status with go (not push), so Back returns to Home.
- Orders are saved locally in drift (id, date, items, total, status). My orders reads from drift.
- Live order status comes from a fake WebSocket service behind an OrderTrackingRepository interface, which emits the next status every few seconds. A real server can replace it later without UI changes.
- The Order status "Live" chip shows "Reconnecting..." in grey while the live connection is down.
- Offline: browsing cached products and adding to cart work; Search and Place order are disabled with a short message.
- When a token refresh fails, log the user out and show Login with "Your session expired. Please log in again."
- Adding to cart shows a snackbar "Added to cart" with a "View cart" action.
- Recent searches show only while the search field is empty; they are saved on the device (max 10).

## Learning mode
- This is my first Flutter app and I'm preparing for Flutter interviews. I write 70-80% of the code myself.
- Don't write feature code unless I explicitly ask. When I ask for help, explain and give hints first.
- When I write code, review it and explain problems; don't rewrite it unless I ask.
- When I ask, you may write boilerplate only: drift setup, code generation config, CI workflow, README.
- After any code you write, explain the key decisions in 3-5 short points.
- Tests use mocktail for mocks and ProviderContainer overrides for Riverpod.

## Progress
- Done: project setup, designs, assets, design system, CI, Login, session + go_router, bottom navigation shell, product domain + data layers
- Next: HomeProductsNotifier with pagination, then Home UI