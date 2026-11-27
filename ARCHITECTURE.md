# Architecture

Every feature in this app has the same shape and follows the same rules.
When you add or change code, copy the pattern of a migrated feature (see
[Migration status](#migration-status)) instead of inventing a new one.
`lib/features/favorites/` is the reference implementation.

Run `tool/check_architecture.sh` before pushing. It enforces the dependency
rules below.

## Layers and the dependency rule

```
app/          composition root: bootstrap, DI, router + bottom-nav shell,
              session, root providers. Nothing else imports it.
  │
features/<x>  presentation ──► domain ◄── data
  │                              ▲
shared/       domain types used by several features (address, location, money)
  │
core/         infrastructure only: network, cache, storage, theme, l10n, widgets
```

1. **Domain is plain Dart.** No `package:flutter`, Dio, Hive, GetIt, and no
   imports from `data/` or `presentation/`. Use `package:meta` for
   `@immutable`.
2. **Presentation depends on the domain only.** Never import a `data/` folder
   and never call `getIt` from a widget or bloc. Dependencies arrive through
   constructors.
3. **Core knows nothing about features.** Code that wires features together
   belongs in `lib/app/`. Core keeps only contracts such as
   `core/router/route_paths.dart` and `AppRouterNotifier`.
5. **Nothing depends on `lib/app/`.** Core services that must reach the app
   (e.g. notification taps opening a screen) receive a callback set in
   `bootstrap()`.
4. **Features talk through their barrels, one per layer.** Another feature
   never imports internals. Which barrel depends on who is importing:

   | Importing layer | Barrel | Exports |
   |---|---|---|
   | domain | `<name>_domain.dart` | entities and repository interfaces |
   | data | `<name>_data.dart` (or `_domain`) | the domain barrel plus codecs |
   | presentation, routes, modules | `<name>.dart` | everything public, incl. widgets |

   The full barrel exports widgets, routes and DI, so a domain importing it
   would depend on Flutter through the back door. Add `_domain`/`_data`
   barrels only to features other features' domain or data need (today:
   food, authentication). `lib/shared` imports no feature.

## Feature template

```
features/<name>/
├── <name>.dart              barrel: the feature's public API (exports only)
├── <name>_domain.dart       optional: domain-only barrel for other domains
├── <name>_data.dart         optional: domain + codecs for other data layers
├── <name>_module.dart       registers the feature in GetIt
├── <name>_routes.dart       GoRoutes, a `<name>TabRoute` for shell tabs, and
│                            the argument classes its routes take
├── domain/
│   ├── entities/            immutable business objects (+ behaviour)
│   ├── repositories/        abstract interface classes
│   └── usecases/            only when there is real logic (see below)
├── data/
│   ├── codecs/              JsonCodec<Entity> per aggregate (JSON <-> entity)
│   ├── sources/             remote calls through IApiClient
│   └── repositories/        implement the domain interfaces
└── presentation/
    ├── bloc/                <name>_bloc.dart, _event.dart, _state.dart
    ├── pages/               one routed screen per file
    └── widgets/             widgets used only by this feature
```

## How each kind of class is written

### Entity (domain)

```dart
@immutable
final class Cart extends Equatable {
  const Cart({required this.id, required this.lines});

  final String id;
  final List<CartLine> lines;

  bool get isEmpty => lines.isEmpty;   // business rules live here

  @override
  List<Object?> get props => [id, lines];
}
```

- `final class`, `const` constructor, all fields `final`.
- Non-nullable unless "missing" is a real business state.
- No `Entity` suffix: `Cart`, `Restaurant`, `Order`.

### Repository interface (domain)

```dart
abstract interface class CartRepository {
  Stream<Cart> watchCart();
  Future<Cart> addItem(AddCartItem item);
}
```

- No `I` prefix. Streams for cached reads (`watch…`), futures for actions.
- Errors are thrown as `AppException` (sealed, in `core/errors`).

### Use cases (domain): only when they earn their place

Write a use case when it holds business logic or combines several
repositories (for example `PlaceOrder`, `EnableBiometrics`). A use case that
only forwards to one repository method is not written: the bloc depends on
the repository interface directly. A use case is a `final class` with a
single `call` method.

### Codecs (data)

JSON mapping lives in the data layer as a `JsonCodec<Entity>`, so entities
stay free of JSON and nothing is declared twice:

```dart
abstract final class CartCodecs {
  static const cart = JsonCodec<Cart>(decode: _cart, encode: _cartJson);

  static Cart _cart(Map<String, dynamic> json) => Cart(
    id: json.stringOrNull('id'),
    items: json.list('items', _item),
    itemTotal: json.number('item_total'),
  );
  ...
}
```

- Read fields with the `JsonRead` helpers (`string`, `number`, `integer`,
  `flag`, `date`, `object`, `list`). They never throw on a missing or
  oddly-typed field.
- The same codec is used for API responses and for the cache.
- Request bodies are built in the remote source, not in the domain.
- See `lib/features/cart/data/codecs/cart_codecs.dart`.

### Repository implementation (data)

```dart
final class RemoteCartRepository implements CartRepository {
  const RemoteCartRepository(this._source, this._cache);

  final CartRemoteSource _source;
  final CacheService _cache;

  @override
  Stream<Cart> watchCart() => _cache.watch(
    CacheKeys.cart,
    policy: AppCachePolicies.cart,
    codec: CartCodecs.cart,
    fetch: _source.getCart,
  );

  @override
  Future<Cart> addItem(AddCartItem item) async =>
      _saved((await _source.addItem(item)).getOrThrow());
}
```

- Keys live in `CacheKeys`, policies in `AppCachePolicies`. No TTLs or key
  strings in repositories.
- After a mutation, write the server's response with `put` (write-through)
  instead of evicting.
- `ApiResult.getOrThrow()` instead of `fold(..., onFailure: (e) => throw e)`.

### Bloc (presentation)

```dart
sealed class CartEvent { const CartEvent(); }
final class CartRequested extends CartEvent { const CartRequested(); }
final class CartItemAdded extends CartEvent { ... }

final class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc(this._repository) : super(const CartState()) {
    on<CartRequested>(_onRequested, transformer: restartable());
    on<CartItemAdded>(_onItemAdded, transformer: sequential());
  }
  ...
}
```

- Events are `sealed`/`final` and named in the past tense (what happened).
- Every handler that awaits declares a transformer: `restartable()` for
  loads and searches, `sequential()` for mutations, `droppable()` for
  polling, submit buttons and one-off actions. Synchronous setters that only
  `emit(state.copyWith(…))` keep the default: they cannot race.
- Group related events under a sealed parent and register the parent once
  (`on<CartMutation>(…, transformer: sequential())`), so all of them share
  one queue.
- State is an immutable `Equatable` with `copyWith`. Errors are stored as
  `AppException`, never as `e.toString()`; widgets turn them into text.
- A bloc never reads or adds events to another bloc. Cross-feature reactions
  (for example "on logout, clear the cart") are wired in `lib/app/`.

### Shared domain

`lib/shared/` holds small domain types several features need, so they do
not depend on each other. Example: `shared/location/delivery_location.dart`
defines `DeliveryLocation`; the address feature implements it
(`ActiveAddress`) and food/search read it. Register the implementation in
the providing feature's module (`registerLazySingleton<DeliveryLocation>`).

### Session

Sign-in and sign-out go through `AppRouterNotifier` (`updateAuth` /
`signOut`). `lib/app/session/session_manager.dart` is the only place that
loads or clears per-user state (cache, location, profile, cart, address,
favorites, the pending online payment). When a feature gains per-user
state, add one line there; never clear another feature's state from inside a
feature.

App-wide listeners that show toasts (`GlobalCartListener`,
`PendingPaymentListener`) sit in `MaterialApp.builder`, below the
`Localizations` they read, never above `MaterialApp`.

### Online payment (EPS)

Cash orders go straight to `POST /orders`. Online orders are paid first
(`features/payments`): `CheckoutBloc` starts the payment, the placing-order
screen opens `EpsPaymentPage` (a WebView) at `redirect_url`, and on return
the bloc asks the server (`PaymentsRepository.confirm`, every 3 s for up to
a minute) until the payment settles. Only a `PAID` payment carries an order.
The WebView never decides the outcome; it only closes. The payment id is
kept on the device until it settles, and `PendingPaymentResumer` finishes it
at the next sign-in if the app was closed meanwhile.

### Storage

- Secrets: `TokenStorage` (keystore). Settings: `AppPreferences` (one Hive
  box). Cached API data: `CacheService`.
- Storage classes are instances opened in `lib/app/bootstrap.dart` and
  injected, never static.

Bloc lifetime:

| Scope | Register | Provide |
|---|---|---|
| App-wide (auth, cart, address, favorites, profile) | `registerLazySingleton` | `BlocProvider.value` at the root |
| One screen | `registerFactory` | `BlocProvider(create:)` in the route |

### Widgets (presentation)

- Small `StatelessWidget` classes, not `Widget _buildX()` methods.
- `const` constructors everywhere possible.
- Need a core service such as `AppRouterNotifier` in a widget? It is
  provided at the root: `context.read<AppRouterNotifier>()`, never `getIt`.
- Text: `Text('…', style: context.textTheme.bodyMedium)`; colors:
  `context.colors.x`. No raw `fontSize`/hex colors.
- User-facing strings come from l10n (`context.l10n.x`).
- Long or nested lists use slivers (`CustomScrollView` + `SliverList.builder`),
  not `shrinkWrap: true`. In `SliverScaffold.bodyList`, a widget that builds
  a sliver (e.g. a `BlocBuilder` returning `SliverList`) mixes in
  `BuildsSliver`. Short lists that never scroll are a
  `Column(spacing: …, crossAxisAlignment: CrossAxisAlignment.stretch)`.
  `shrinkWrap` is only for popups sized to their content up to a max height.
- Inputs: `AppTextField` (required by default; `validatorType: null` makes
  it optional) and `AppPasswordField`; per-screen looks go in `FieldStyle`.
- Show failures with `failure.localized(context.l10n)`, never
  `failure.message`.

### Routes

- Pass IDs in the path (`/restaurants/:id`) and load data by ID. `extra` is an
  optional "initial data" hint and must be read null-safely.
- When a route cannot work without its `extra`, add a route-level
  `redirect` back to a safe screen instead of casting.
- Route builders and modules are composition code: they may use `getIt`.
  Pages, widgets and blocs may not.

## Naming

| Thing | Name |
|---|---|
| Repository interface / implementation | `CartRepository` / `RemoteCartRepository` |
| JSON mapping | `CartCodecs.cart` in `data/codecs/cart_codecs.dart` |
| Bloc files | `cart_bloc.dart`, `cart_event.dart`, `cart_state.dart` |
| Routed screen | `CartPage` in `pages/cart_page.dart` |
| Shared UI widget in core | `App…` prefix (`AppButton`, `AppTextField`) |
| Imports | always `package:cheering/...` (enforced by lint) |

## Migration status

All features follow this document; `tool/check_architecture.sh` reports no
violations. Keep it that way: run it before every push.

| Area | Status |
|---|---|
| core: cache, theme tokens, lints | ✅ |
| app: bootstrap, DI, router, shell, session | ✅ |
| favorites (reference implementation), cart, authentication, address, orders | ✅ |
| payments (EPS online payment) | ✅ |
| food, search, tracking, chat, profile | ✅ |
| splash/onboarding, store, community, support, about | ✅ |
| UI: `CustomText` → `Text` + `TextTheme` | ✅ |
| UI strings in l10n (English + Bangla) | ✅ |
| `CustomTextField` → `AppTextField` / `AppPasswordField` | ✅ |
| `Widget _buildX()` methods → widget classes | ✅ |
| Long lists as slivers; short fixed lists as `Column(spacing:)` | ✅ |
| Font sizes from `TextTheme` roles; colors from `context.colors` | ✅ (see below) |

Font sizes outside the Figma scale (9, 10, 13, 15, 18) are kept as
`copyWith(fontSize: N.r)` until design confirms a role for them.

Not localized on purpose: brand names (`CHEERING`, bKash), input examples
(`example@email.com`), and the sample data in the unused
`store_reviews_view.dart`. Server messages for a specific request are shown as
sent; app-side failures use `failure.localized(context.l10n)`.
