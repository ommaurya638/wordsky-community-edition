import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Cohesive visual design system for Word Rain.
/// Sunlit sky-blue & warm off-white arcade palette with rich navy typography
/// and tactile 3D game buttons.
abstract class WRTheme {
  WRTheme._();

  // ── Core Palette ───────────────────────────────────────────────────────────
  /// Warm off-white card & tile surface
  static const Color surface = Color(0xFFFFF8E7);
  static const Color surfaceAlt = Color(0xFFF3F8FC);
  static const Color surfaceLip = Color(0xFFD0DFEE);
  static const Color border = Color(0xFFC5D7EA);

  /// Sunlit sky background stops
  static const Color skyTop = Color(0xFFCCEBFD);
  static const Color skyMid = Color(0xFFE4F4FE);
  static const Color skyBottom = Color(0xFFFAF6EE);

  /// Rich navy ink for crisp contrast on light surfaces
  static const Color navy = Color(0xFF142B49);
  static const Color navySoft = Color(0xFF47607C);
  static const Color navyMuted = Color(0xFF8399B0);

  /// Primary action: soft vibrant orange
  static const Color orange = Color(0xFFFFC83D);
  static const Color orangeLip = Color(0xFF9E5D13);

  /// Secondary action: sky blue
  static const Color skyBlue = Color(0xFF2196E8);
  static const Color skyBlueLip = Color(0xFF1257A6);

  /// Success / correct answer
  static const Color green = Color(0xFF22C55E);
  static const Color greenLip = Color(0xFF15803D);

  /// Danger / wrong answer / lives
  static const Color red = Color(0xFFEF4444);
  static const Color redLip = Color(0xFFB91C1C);

  /// Star gold
  static const Color gold = Color(0xFFFFC83D);
  static const Color goldLip = Color(0xFFD97706);

  /// Locked node muted surface
  static const Color lockedBg = Color(0xFFE2E8F0);
  static const Color lockedLip = Color(0xFFCBD5E1);
  static const Color lockedInk = Color(0xFF455D77);

  /// Chapter accent palettes (first palette used by the 5-level community edition)
  static const List<Color> chapterAccents = [
    Color(0xFF10B981), // Ch 1 (1-10): Meadow Green
    Color(0xFF2196F3), // Ch 2 (11-20): Sky Azure
    Color(0xFFF59E0B), // Ch 3 (21-30): Amber Sun
    Color(0xFF06B6D4), // Ch 4 (31-40): Coastal Cyan
    Color(0xFF8B5CF6), // Ch 5 (41-50): Violet
    Color(0xFFEC4899), // Ch 6 (51-60): Berry Pink
    Color(0xFF3B82F6), // Ch 7 (61-70): Rain Cobalt
    Color(0xFF14B8A6), // Ch 8 (71-80): Harbor Teal
    Color(0xFF6366F1), // Ch 9 (81-90): Indigo
    Color(0xFFF43F5E), // Ch 10 (91-100): Finale Coral
  ];

  static Color chapterAccent(int chapterIndex) =>
      chapterAccents[chapterIndex.clamp(0, chapterAccents.length - 1)];

  // ── Typography ─────────────────────────────────────────────────────────────
  static const TextStyle titleLarge = TextStyle(
    color: navy,
    fontSize: 22.0,
    fontWeight: FontWeight.w900,
    letterSpacing: -0.3,
    height: 1.15,
  );

  static const TextStyle titleMedium = TextStyle(
    color: navy,
    fontSize: 17.0,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.2,
  );

  static const TextStyle body = TextStyle(
    color: navySoft,
    fontSize: 13.5,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  static const TextStyle caption = TextStyle(
    color: navyMuted,
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
  );

  static BoxDecoration cardDecoration({
    Color color = surface,
    Color borderColor = border,
    Color lipColor = surfaceLip,
    double radius = 20.0,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: 1.5),
      boxShadow: [
        BoxShadow(color: lipColor, offset: const Offset(0, 4), blurRadius: 0),
      ],
    );
  }
}

class WRHaptics extends InheritedWidget {
  final bool enabled;

  const WRHaptics({super.key, required this.enabled, required super.child});

  static bool enabledOf(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<WRHaptics>()?.enabled ??
          true) &&
      !MediaQuery.disableAnimationsOf(context) &&
      !MediaQuery.accessibleNavigationOf(context);

  @override
  bool updateShouldNotify(WRHaptics oldWidget) => enabled != oldWidget.enabled;
}

/// Physical 3D arcade button with press-down depth, smooth release,
/// optional haptic feedback, and sound callback.
class WRTactileButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final Color lipColor;
  final Color foregroundColor;
  final double height;
  final double radius;
  final double lipDepth;
  final EdgeInsetsGeometry? padding;

  const WRTactileButton({
    super.key,
    required this.child,
    required this.onTap,
    this.color = WRTheme.orange,
    this.lipColor = WRTheme.orangeLip,
    this.foregroundColor = WRTheme.navy,
    this.height = 54.0,
    this.radius = 16.0,
    this.lipDepth = 5.0,
    this.padding,
  });

  @override
  State<WRTactileButton> createState() => _WRTactileButtonState();
}

class _WRTactileButtonState extends State<WRTactileButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final haptics = WRHaptics.enabledOf(context);
    final currentDepth = _pressed ? 1.0 : widget.lipDepth;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled
          ? (_) {
              _setPressed(true);
              if (haptics) HapticFeedback.lightImpact();
            }
          : null,
      onTapUp: enabled
          ? (_) {
              _setPressed(false);
            }
          : null,
      onTap: widget.onTap,
      onTapCancel: enabled ? () => _setPressed(false) : null,
      child: SizedBox(
        height: widget.height + widget.lipDepth,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // Bottom 3D lip
            Container(
              height: widget.height,
              decoration: BoxDecoration(
                color: enabled ? widget.lipColor : WRTheme.lockedLip,
                borderRadius: BorderRadius.circular(widget.radius),
              ),
            ),
            // Top interactive face
            AnimatedPositioned(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 90),
              curve: Curves.easeOut,
              bottom: currentDepth,
              left: 0,
              right: 0,
              height: widget.height,
              child: Container(
                padding:
                    widget.padding ??
                    const EdgeInsets.symmetric(horizontal: 20.0),
                decoration: BoxDecoration(
                  color: enabled ? widget.color : WRTheme.lockedBg,
                  borderRadius: BorderRadius.circular(widget.radius),
                ),
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    color: enabled ? widget.foregroundColor : WRTheme.lockedInk,
                    fontSize: 16.0,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.3,
                  ),
                  child: IconTheme(
                    data: IconThemeData(
                      color: enabled
                          ? widget.foregroundColor
                          : WRTheme.lockedInk,
                    ),
                    child: Center(child: widget.child),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact square/rounded tactile icon button for top bars & HUD.
class WRTactileIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final Color color;
  final Color lipColor;
  final Color iconColor;
  final double size;

  const WRTactileIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.color = WRTheme.surface,
    this.lipColor = WRTheme.surfaceLip,
    this.iconColor = WRTheme.navy,
    this.size = 46.0,
  });

  @override
  State<WRTactileIconButton> createState() => _WRTactileIconButtonState();
}

class _WRTactileIconButtonState extends State<WRTactileIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final depth = _pressed ? 1.0 : 3.0;
    final haptics = WRHaptics.enabledOf(context);
    final button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        setState(() => _pressed = true);
        if (haptics) HapticFeedback.selectionClick();
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
      },
      onTap: widget.onTap,
      onTapCancel: () => setState(() => _pressed = false),
      child: SizedBox(
        width: widget.size,
        height: widget.size + 3.0,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: widget.lipColor,
                borderRadius: BorderRadius.circular(13.0),
              ),
            ),
            AnimatedPositioned(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 90),
              bottom: depth,
              left: 0,
              right: 0,
              height: widget.size,
              child: Container(
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(13.0),
                  border: Border.all(color: WRTheme.border, width: 1.2),
                ),
                child: Icon(
                  widget.icon,
                  color: widget.iconColor,
                  size: widget.size * 0.48,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (widget.tooltip != null) {
      return Tooltip(message: widget.tooltip!, child: button);
    }
    return button;
  }
}

/// Vector WordSky Community Edition badge rendered cleanly without distortion,
/// borders, shadows, or added decorations.
class WordRainWordmark extends StatelessWidget {
  final double size;

  const WordRainWordmark({super.key, this.size = 186.0});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'WordSky Community Edition',
      child: Container(
        width: size,
        height: size * 0.42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1D74DC), Color(0xFF0E3F85)],
          ),
          borderRadius: BorderRadius.circular(size * 0.12),
          border: Border.all(color: const Color(0xFFFFDA5E), width: 3),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'WordSky',
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.24,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
