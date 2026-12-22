import 'package:flutter/material.dart';

import 'package:wordsky_community_edition/core/constants/wr_theme.dart';

/// Compact game-themed exit confirmation dialog shown when pressing Android
/// Back on the main WordSky Community Edition homepage.
class WordSkyRushExitDialog extends StatelessWidget {
  const WordSkyRushExitDialog({
    super.key,
    required this.onKeepPlaying,
    required this.onExit,
  });

  final VoidCallback onKeepPlaying;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28.0),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 330),
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
        decoration: WRTheme.cardDecoration(radius: 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFEA8A), Color(0xFFF5A623)],
                ),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.0),
                boxShadow: const [
                  BoxShadow(color: WRTheme.orangeLip, offset: Offset(0, 3)),
                ],
              ),
              child: const Icon(
                Icons.exit_to_app_rounded,
                color: Color(0xFF4A250A),
                size: 28,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Exit Game?',
              textAlign: TextAlign.center,
              style: WRTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            const Text(
              'Are you sure you want to leave?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF476480),
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            WRTactileButton(
              height: 50,
              color: WRTheme.orange,
              lipColor: WRTheme.orangeLip,
              onTap: onKeepPlaying,
              child: const Text('Keep Playing'),
            ),
            const SizedBox(height: 10),
            WRTactileButton(
              height: 46,
              color: const Color(0xFF2873BC),
              lipColor: const Color(0xFF0E3661),
              onTap: onExit,
              child: const Text('Exit'),
            ),
          ],
        ),
      ),
    );
  }
}
