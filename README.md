# Mintyn Assessment

Flutter UI for the Dashboard and Cards screens from [this Figma](https://www.figma.com/design/ooumekXFabNCGgE0xKtiga/Fintech-App-Dark-UI-Design--Community-?node-id=68-19). Data is mocked with streams so the balance updates and you can see a reconnect flow when the connection drops.

## Demo

[Watch the emulator recording](docs/demo.mp4)

## Run it

```bash
git clone https://github.com/Habedexise1/assement_mintyn.git
cd assement_mintyn
flutter pub get
flutter run
```

Needs Flutter 3.22+ / Dart 3.4+.

```bash
flutter test
```

## What's in the app

- Dashboard — balance, quick actions, transaction list, drawer
- Cards — physical/virtual tabs, carousel, freeze/reveal, settings
- Card transactions — spend chart + history
- My Activity — bonus screen, opened from the drawer

State is handled with `provider`. Mock API lives in `MockApiService` (balance stream, fake disconnect after ~14s, reconnect with backoff). UI bits are under `presentation/`, shared theme/spacing under `core/`.

## Notes

- Tried to stay close to the Figma spacing/colors (Inter via `google_fonts`)
- Entrance animations with `flutter_animate`, card carousel scales as you swipe
- Offline banner shows while reconnecting
- Design screenshots used for reference are in `assets/design/`
