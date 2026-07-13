# Fintech Dark UI — Flutter Assessment

Interactive Flutter implementation of the **Dashboard** and **Cards** screens from the [Fintech App Dark UI Design](https://www.figma.com/design/ooumekXFabNCGgE0xKtiga/Fintech-App-Dark-UI-Design--Community-?node-id=68-19) Figma file, backed by a mocked real-time data layer.

## Demo

Record a short emulator/simulator clip after `flutter run`, then drop it here:

```text
docs/demo.gif   # or demo.mp4
```

Suggested capture flow (≈20–30s):

1. Open Dashboard — balance animates on live updates  
2. Open drawer → **Credit Card**  
3. Swipe the card carousel, toggle **Freeze** / **Reveal**  
4. Open **Card Transactions** (chart + history)  
5. Pull-to-refresh and wait for the reconnect banner (simulated disconnect)

## Features

- **Dashboard** — balance card, quick actions, filterable transaction history, side drawer  
- **Cards** — physical/virtual tabs, carousel, freeze/reveal, card settings toggles  
- **Card Transaction** — bank card preview, spend area chart (`fl_chart`), history  
- **My Activity** — reachable from the drawer (bonus screen from the same design set)  
- **Mock API** — streamed balance/transactions, simulated disconnect + exponential backoff reconnect  
- **Animations** — staggered fade/slide entrances, balance switcher, carousel scale, chip transitions  
- **State management** — `provider` with thin repository over `MockApiService`  
- **Tests** — unit tests for models/API formatting + widget tests for Dashboard

## Architecture

```text
lib/
├── core/           # theme, spacing, formatters
├── data/
│   ├── models/
│   ├── repositories/
│   └── services/   # MockApiService (streams + resilience)
└── presentation/
    ├── providers/  # ChangeNotifiers (granular notify)
    ├── screens/
    └── widgets/    # reusable UI building blocks
```

OOP boundaries:

- **Models** — immutable value objects with `copyWith`  
- **Service** — data/source of truth + real-time simulation  
- **Repository** — app-facing API (swap for a real backend later)  
- **Providers** — UI state; avoid rebuilding unrelated subtrees where practical  

## Setup

**Requirements:** Flutter **3.22+** / Dart **3.4+** (developed on Flutter 3.44 / Dart 3.12).

```bash
git clone <your-repo-url>
cd testt
flutter pub get
flutter run
```

Run tests:

```bash
flutter test
```

Analyze:

```bash
flutter analyze
```

## Implementation notes

- Design tokens (`AppColors`, `AppSpacing`, Inter via `google_fonts`) mirror the dark Figma UI (near-black surfaces, `#1A73E8` accents, blue credits / red debits).  
- Live updates use broadcast streams; providers skip `notifyListeners` when values are unchanged.  
- Offline simulation surfaces a **Reconnecting…** banner; mutating card settings while offline reports an error without crashing.  
- Layouts use flexible rows/`Expanded` and scroll views so phones of different heights remain usable.  
- Reference screenshots used during implementation live under `assets/design/` (not required at runtime).

## Assessment checklist mapping

| Criterion | Approach |
|-----------|----------|
| Accuracy to design | Pixel-close layout from provided Dashboard / Cards screenshots |
| Animations | `flutter_animate` + `AnimatedSwitcher` / `PageView` scale |
| Architecture | Layered OOP + Provider |
| Real-time + resilience | Streams + reconnect backoff |
| Performance | `ListView` / `PageView.builder`, const widgets where possible |
| Testing | Unit + widget tests |
| Git history | Commit in logical slices when publishing |

## License

Assessment / portfolio use.
