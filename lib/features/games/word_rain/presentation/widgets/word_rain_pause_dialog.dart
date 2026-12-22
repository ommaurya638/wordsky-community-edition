import 'package:flutter/material.dart';

import 'package:wordsky_community_edition/core/constants/wr_theme.dart';

/// Compact arcade pause menu matching the sunlit Word Rain identity.
class WordRainPauseDialog extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onExit;
  final bool sfxEnabled;
  final bool musicEnabled;
  final VoidCallback onToggleSfx;
  final VoidCallback onToggleMusic;
  final bool challenger;

  const WordRainPauseDialog({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onExit,
    required this.sfxEnabled,
    required this.musicEnabled,
    required this.onToggleSfx,
    required this.onToggleMusic,
    this.challenger = false,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28.0),
      child: Container(
        padding: const EdgeInsets.all(22.0),
        decoration: WRTheme.cardDecoration(radius: 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Paused', style: WRTheme.titleLarge),
            const SizedBox(height: 16.0),

            // Sound & Music quick toggles
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14.0,
                vertical: 10.0,
              ),
              decoration: BoxDecoration(
                color: WRTheme.surfaceAlt,
                borderRadius: BorderRadius.circular(14.0),
                border: Border.all(color: WRTheme.border),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceEvenly,
                runSpacing: 4,
                children: [
                  _PauseSoundToggle(
                    icon: sfxEnabled
                        ? Icons.volume_up_rounded
                        : Icons.volume_off_rounded,
                    label: 'Sound',
                    active: sfxEnabled,
                    onTap: onToggleSfx,
                  ),
                  _PauseSoundToggle(
                    icon: musicEnabled
                        ? Icons.music_note_rounded
                        : Icons.music_off_rounded,
                    label: 'Music',
                    active: musicEnabled,
                    onTap: onToggleMusic,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18.0),

            WRTactileButton(
              height: 50.0,
              color: WRTheme.orange,
              lipColor: WRTheme.orangeLip,
              onTap: onResume,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.play_arrow_rounded, size: 24.0),
                  SizedBox(width: 6.0),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Resume'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10.0),
            WRTactileButton(
              height: 48.0,
              color: WRTheme.skyBlue,
              lipColor: WRTheme.skyBlueLip,
              onTap: onRestart,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.refresh_rounded, size: 20.0),
                  const SizedBox(width: 6.0),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        challenger ? 'Restart Round' : 'Restart Level',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8.0),
            TextButton(
              onPressed: onExit,
              child: Text(
                challenger ? 'Return to Game Modes' : 'Return to Levels',
                style: TextStyle(
                  color: WRTheme.navySoft,
                  fontSize: 14.0,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PauseSoundToggle extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _PauseSoundToggle({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: active,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 20.0,
                  color: active ? WRTheme.skyBlue : WRTheme.navyMuted,
                ),
                const SizedBox(width: 6.0),
                Text(
                  label,
                  style: TextStyle(
                    color: active ? WRTheme.navy : WRTheme.navyMuted,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
