# Fintech Dark UI — Flutter Assessment

Interactive Flutter implementation of the **Dashboard** and **Cards** screens from the [Fintech App Dark UI Design](https://www.figma.com/design/ooumekXFabNCGgE0xKtiga/Fintech-App-Dark-UI-Design--Community-?node-id=68-19) Figma file, backed by a mocked real-time data layer.

## Demo

[Watch emulator recording](docs/demo.mp4)

![App demo](docs/demo.gif)

Capture flow:

1. Dashboard with live balance updates  
2. Drawer → Credit Card / My Activity  
3. Card carousel, Freeze / Reveal, Card Transactions  
4. Simulated disconnect banner with automatic reconnect  

## Features

- **Dashboard** — balance card, quick actions, filterable transaction history, side drawer  
- **Cards** — physical/virtual tabs, carousel, freeze/reveal, card settings toggles  
- **Card Transaction** — bank card preview, spend area chart (`fl_chart`), history  
- **My Activity** — reachable from the drawer (bonus screen from the same design set)  
- **Mock API** — streamed balance updates, simulated disconnect + exponential backoff reconnect  
- **Animations** — staggered fade/slide entrances, balance switcher, carousel scale, chip transitions  
- **State management** — `provider` with thin repository over `MockApiService`  
- **Tests** — unit tests for models/API/Cards + widget tests for Dashboard  

## Architecture

```text
lib/
├── core/           # theme, spacing, formatters
├── data/
│   ├── models/
│   ├── repositories/
│   └── services/   # MockApiService (streams + resilience)
└── presentation/
    ├── providers/  # ChangeNotifiers
    ├── screens/
    └── widgets/
```

- **Models** — immutable value objects with `copyWith`  
- **Service** — mock source of truth + real-time simulation  
- **Repository** — app-facing API (swap for a real backend later)  
- **Providers** — UI state with guarded `notifyListeners`  

## Setup

**Requirements:** Flutter **3.22+** / Dart **3.4+**

```bash
git clone https://github.com/Habedexise1/assement_mintyn.git
cd assement_mintyn
flutter pub get
flutter run
```

```bash
flutter test
flutter analyze
```

## Implementation notes

- Design tokens (`AppColors`, `AppSpacing`, Inter via `google_fonts`) mirror the dark Figma UI.  
- Live balance updates emit on a timer; providers skip rebuilds when values are unchanged.  
- After ~14s the mock API disconnects, shows a **Reconnecting…** banner, then reconnects with exponential backoff.  
- Layouts use flexible rows/`Expanded` and scroll views for common phone sizes.  
- Reference screenshots live under `assets/design/`.  

## Assessment checklist mapping

| Criterion | Approach |
|-----------|----------|
| Accuracy to design | Layout from Dashboard / Cards Figma screenshots |
| Animations | `flutter_animate` + `AnimatedSwitcher` / `PageView` scale |
| Architecture | Layered OOP + Provider |
| Real-time + resilience | Streams + disconnect / backoff reconnect |
| Performance | `ListView` / `PageView.builder`, guarded notifies |
| Testing | Unit + widget tests |
| Git history | Logical commits for features |

## License

Assessment / portfolio use.
