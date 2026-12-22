import 'package:flutter/material.dart';

import 'wr_arcade_background.dart';

/// Unified Word Rain sunlit arcade background.
/// Forwards to [WRArcadeBackground] to preserve existing widget API.
class WordRainBackground extends StatelessWidget {
  final double animationValue;

  const WordRainBackground({super.key, this.animationValue = 0.0});

  @override
  Widget build(BuildContext context) {
    return const WRArcadeBackground();
  }
}
