# Mintyn Assessment

Flutter build of the **Dashboard** and **Cards** screens from [this Figma](https://www.figma.com/design/ooumekXFabNCGgE0xKtiga/Fintech-App-Dark-UI-Design--Community-?node-id=68-19). Everything talks to a local mock API (streams) so you get live balance updates and a short disconnect / reconnect demo without a real backend.

## Demo

[Watch the emulator recording](docs/demo.mp4)

Shows the dashboard, opening Cards (carousel, freeze / reveal), and Card Transactions.

## Setup

### Prerequisites

- Flutter **3.22+** (developed on Flutter 3.44 / Dart 3.12)
- An emulator or device:
  - iOS Simulator (Xcode), or
  - Android emulator / physical device with USB debugging
- For iOS builds: Xcode + CocoaPods (`sudo gem install cocoapods` if needed)

Check your toolchain:

```bash
flutter doctor
```

### Install & run

```bash
git clone https://github.com/Habedexise1/assement_mintyn.git
cd assement_mintyn
flutter pub get
flutter run
```

Pick a device if more than one is connected:

```bash
flutter devices
flutter run -d <device_id>
```

First iOS run may take a bit longer (pods / signing). On a physical iPhone you’ll need a valid signing team in Xcode under `ios/Runner.xcworkspace`.

### Tests & analyze

```bash
flutter test
flutter analyze
```

Unit tests cover models, mock API (live updates + reconnect), and `CardsProvider`. Widget tests cover a few Dashboard pieces (`BalanceCard`, `TransactionTile`, provider init).

## What’s in the app

- **Dashboard** — total balance, quick actions, filterable transactions, side drawer
- **Cards** — physical / virtual tabs, card carousel, freeze & reveal, settings toggles
- **Card Transactions** — card preview, spend chart (`fl_chart`), history
- **My Activity** — extra screen from the same Figma set; open it from the drawer

## Project structure

```text
lib/
├── core/            # colors, spacing, theme, formatters, asset paths
├── data/
│   ├── models/      # PaymentCard, Transaction, UserProfile, …
│   ├── repositories/
│   └── services/    # MockApiService
└── presentation/
    ├── providers/   # Dashboard / Cards / Profile (provider)
    ├── screens/
    └── widgets/
```

Rough flow: `MockApiService` → `FinanceRepository` → providers → screens. Models are plain immutable classes with `copyWith`. Swapping the mock for a real API later should mostly mean changing the service / repository.

## Implementation notes

### Design

- Dark UI tokens live in `AppColors` / `AppSpacing`; typography is Inter via `google_fonts`
- SVG icons and chip / contactless assets are under `assets/images/`
- Screenshots I used while matching layout are in `assets/design/` (not required at runtime)

### State & data

- `provider` + `ChangeNotifier` — providers only call `notifyListeners` when values actually change
- `MockApiService` seeds fixed demo data on `connect()`, then:
  - pushes balance updates every ~4s on a stream
  - drops the connection after ~14s, shows the reconnect banner, then comes back with exponential backoff
- Pull-to-refresh on the dashboard re-runs `initialize()` / `connect()`
- Card settings / freeze / reveal go through the repository; if you’re “offline”, those calls fail cleanly and surface an error instead of crashing

### UI / motion

- Screen entrances use `flutter_animate` (fade + slide)
- Balance text swaps with `AnimatedSwitcher` when the stream ticks
- Card carousel is a `PageView` with a light scale effect on the focused card
- Custom fade/slide routes between Dashboard → Cards → Card Transactions

### Layout

- Portrait locked in `main.dart`
- Mostly flexible rows / `Expanded` + scrolling lists so common phone heights don’t overflow
- Drawer width scales with screen size (clamped)

### Packages used

| Package | Why |
|---------|-----|
| `provider` | state |
| `flutter_animate` | entrances |
| `fl_chart` | spend chart |
| `flutter_svg` | icons / card bits |
| `google_fonts` | Inter |
| `intl` | number / date helpers |

## Troubleshooting

- **`flutter pub get` fails** — run `flutter doctor` and make sure the SDK path is set
- **iOS build / pod errors** — `cd ios && pod install && cd ..` then `flutter clean && flutter pub get && flutter run`
- **Fonts look wrong offline** — first run may download Inter; later runs use the cache
- **Nothing updating on the balance** — wait a few seconds after load; the mock stream starts after `connect()` finishes
