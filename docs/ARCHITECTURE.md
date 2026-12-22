# Architecture — WordSky Community Edition

This repository is a deliberately small, single-game, offline-first Flutter educational example.

## Directory Layout

```text
lib/
  main.dart                          # Preloads SharedPreferences and launches WordRainApp
  app/                               # App shell, theme wiring, environment labels
  core/                              # Colors, typography, theme, Result helper, storage keys, logger
  routes/                            # GoRouter routes (/, /levels, /play, legal docs) + SafeBackScope
  features/
    games/word_rain/
      data/
        levels/word_rain_levels.dart # 5 inline educational starter levels
        repositories/                # Serialized SharedPreferences persistence (levels 1–5)
      domain/
        enums/                       # GameObjectiveType, WorldTheme (garden only)
        models/                      # DifficultyConfig, FallingWordObject, GameParticle, Level, Progress
      presentation/
        audio/                       # Offline SFX & looping background music services
        controllers/                 # WordRainController (game loop) & WordRainProgressNotifier
        painters/                    # ParticleEffectsPainter
        views/                       # Home, Level Select, Active Game, Settings sheet
        widgets/                     # FallingWordCapsule, HUD, dialogs, procedural vector scenery
    settings/presentation/views/     # Offline Markdown legal/support document viewers
```

## State & Gameplay Loop

1. `main()` reads `SharedPreferences` synchronously into `preloadedSharedPreferencesProvider` so the first frame renders saved progress with no splash delay.
2. `WordRainHomeView` shows total stars (`0–15`), sound/music/settings controls, current level progress, `Play`/`Continue`, and `Levels`.
3. `WordRainGameView` drives `WordRainController.update(dt)` via a Flutter `Ticker` with `dt` clamped to `0.05s`.
4. `WordRainRepository` validates and serializes level results (`1–5`, stars `1–3`, bounded integers) to `SharedPreferences`.
5. `AppLifecycleState` changes pause active rounds and suspend SFX/music cleanly.

## Reusable Components for Flutter Developers

- `WordRainController` — decoupled `ChangeNotifier` game loop testable with deterministic `math.Random` seeds.
- `WordRainRepository` — guarded, serialized `SharedPreferences` persistence pattern with corruption recovery.
- `SafeBackScope` — consistent `PopScope` + `GoRouter` back navigation handling.
- `WRTactileButton` — accessible pressed-depth arcade button widget.
- `tool/generate_audio.dart` — zero-dependency procedural WAV synthesizer.
