# Third-Party Licenses & Asset Provenance

## Fonts
- **Nunito** (`assets/fonts/Nunito.ttf`): SIL Open Font License 1.1 (`assets/fonts/OFL-Nunito.txt`).

## Music
- **Sky Garden** (`assets/audio/sky_garden.ogg`, `assets/audio/sky_garden.m4a`): CC0 1.0 Universal (`docs/WORD_SKY_RUSH_MUSIC.txt`). Authoring script included at `tool/compose_word_sky_rush_music.py`.

## Sound Effects & Visuals
- 9 Word Rain SFX (`button_click.wav`, `combo.wav`, `correct_tap.wav`, `countdown.wav`, `countdown_go.wav`, `level_fail.wav`, `level_win.wav`, `miss.wav`, `wrong_tap.wav`): synthesized locally by `tool/generate_audio.dart`.
- All UI artwork, sky/meadow scenery, wordmark, level map elements, capsules, and Android launcher icons are **original procedural vector/geometric graphics** created for this open edition. No commercial raster illustrations are included.

## Software packages
Runtime dependencies declared in `pubspec.yaml`: `flutter`, `flutter_riverpod`, `go_router`, `shared_preferences`, `audioplayers`. Exact transitive versions and licenses are recorded in `pubspec.lock`.
