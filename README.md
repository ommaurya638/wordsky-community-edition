# WordSky Community Edition

A minimal, offline-first, ad-free educational Flutter word game featuring **5 playable Word Rain levels** (`Fruits`, `Animals`, `Vegetables`, `Colors`, and `Kitchen Items`).

> **License Status:** Pending explicit maintainer approval for **Apache License 2.0** (no `LICENSE` file is committed yet). Any license eventually approved applies **strictly** to the files inside this community edition repository — never to the separate private **Word Sky Rush** commercial application, its full level catalogs, artwork, or trademarks.
>
> **Visibility:** Kept **PRIVATE** until explicit maintainer approval.

---

## Included Features

- **5 Playable Word Rain Levels** — Starter everyday English categories with linear difficulty progression (`Starter` → `Easy` → `Warm-Up`).
- **Core Falling-Word Mechanics** — Countdown → playing → pause/resume → win/game-over loop, lane-based spawning, word tapping, combo scoring, 5 lives, 45-second timer, star ratings (`1–3` per level, `15` max stars), and bounded particle effects.
- **Offline Progress & Settings** — Local `SharedPreferences` persistence for unlocked levels, stars, high scores, sound effects, background music, and haptic feedback.
- **Original Cleared Assets** — Procedural vector meadow/sky artwork, geometric launcher icons, `Nunito` font (`SIL OFL 1.1`), `Sky Garden` music (`CC0 1.0`), and 9 locally synthesized WAV sound effects (`tool/generate_audio.dart`).
- **Reusable Flutter Structure** — Clean Riverpod state management, `GoRouter` declarative navigation with `PopScope` safe back handling, custom painters, and automated unit + widget tests.

## Intentionally Excluded

To minimize public disclosure and keep this project focused as a small educational example, the following are physically excluded from source files, assets, and Git history:

- Word Tower game (source code, physics engine, crane mechanics, worlds, levels, audio, tests, and routes).
- Levels beyond Level 5 and commercial expanded vocabulary catalogs.
- Extra arcade modes (`Time Rush`, `Survival`, `Mixed Rush`), trophies, Rush Waves, and power-up collectibles.
- Ads, consent SDKs, Firebase SDKs, analytics, accounts, network permissions, and production signing keys.

---

## Getting Started

Prerequisites: Flutter SDK matching `sdk: ^3.13.2` (Dart 3.13+).

```bash
flutter pub get
flutter analyze lib/ test/ --no-fatal-infos
flutter test
flutter run
```

To regenerate the 9 WAV sound effects from source:

```bash
dart run tool/generate_audio.dart
```

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Third-Party Licenses & Asset Provenance](docs/THIRD_PARTY_LICENSES.md)
- [Privacy Notice](docs/PRIVACY_POLICY.md)
- [Terms of Use](docs/TERMS_OF_USE.md)
- [Support](docs/SUPPORT.md)
- [Security Policy](SECURITY.md)
- [Proposed Apache-2.0 Scope](docs/LICENSE_SCOPE.md)

## Security

Please report security issues privately via [SECURITY.md](SECURITY.md).
