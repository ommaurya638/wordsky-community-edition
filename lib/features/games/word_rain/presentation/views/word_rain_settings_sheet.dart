import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/constants/wr_theme.dart';
import '../../../../../routes/route_paths.dart';
import '../controllers/word_rain_progress_controller.dart';

class WordRainSettingsSheet extends ConsumerWidget {
  const WordRainSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(wordRainProgressProvider);
    final controller = ref.read(wordRainProgressProvider.notifier);

    return Material(
      color: WRTheme.skyBottom,
      clipBehavior: Clip.antiAlias,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 12, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: const Text('Settings', style: WRTheme.titleLarge),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close settings',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: WRTheme.navy),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: _settingsDivider),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SettingsSection(
                      title: 'Game Preferences',
                      rows: [
                        _SettingsToggle(
                          icon: progress.soundSfxEnabled
                              ? Icons.volume_up_outlined
                              : Icons.volume_off_outlined,
                          title: 'Sound Effects',
                          value: progress.soundSfxEnabled,
                          onChanged: (_) => controller.toggleSfx(),
                        ),
                        _SettingsToggle(
                          icon: progress.musicEnabled
                              ? Icons.music_note_outlined
                              : Icons.music_off_outlined,
                          title: 'Music',
                          value: progress.musicEnabled,
                          onChanged: (_) => controller.toggleMusic(),
                        ),
                        _SettingsToggle(
                          icon: Icons.vibration_rounded,
                          title: 'Haptic Feedback',
                          value: progress.hapticsEnabled,
                          onChanged: (_) => controller.toggleHaptics(),
                        ),
                      ],
                    ),
                    _SettingsSection(
                      title: 'Privacy & Legal',
                      rows: [
                        _SettingsLink(
                          icon: Icons.shield_outlined,
                          title: 'Privacy Notice',
                          onTap: () => _open(context, RoutePaths.privacyPolicy),
                        ),
                        _SettingsLink(
                          icon: Icons.description_outlined,
                          title: 'Terms of Use',
                          onTap: () => _open(context, RoutePaths.termsOfUse),
                        ),
                        _SettingsLink(
                          icon: Icons.code_rounded,
                          title: 'Open Source Licenses',
                          onTap: () =>
                              _open(context, RoutePaths.openSourceLicenses),
                        ),
                      ],
                    ),
                    _SettingsSection(
                      title: 'Support',
                      rows: [
                        _SettingsLink(
                          icon: Icons.help_outline_rounded,
                          title: 'Support',
                          onTap: () => _open(context, RoutePaths.support),
                        ),
                      ],
                    ),
                    _SettingsSection(
                      title: 'Game Data',
                      rows: [
                        _SettingsLink(
                          icon: Icons.restart_alt_rounded,
                          title: 'Reset Game Progress',
                          subtitle:
                              'Clear unlocked levels, stars, and high scores',
                          color: WRTheme.redLip,
                          onTap: () => _confirmReset(context, ref),
                        ),
                      ],
                    ),
                    const Text(
                      'WordSky Community Edition • v1.0.0',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: WRTheme.navySoft,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, String route) {
    final router = GoRouter.of(context);
    Navigator.pop(context);
    router.push(route);
  }

  void _confirmReset(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Container(
          padding: const EdgeInsets.all(22.0),
          decoration: WRTheme.cardDecoration(radius: 22.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Reset Progress?', style: WRTheme.titleLarge),
              const SizedBox(height: 10.0),
              const Text(
                'Reset all 5 levels, stars, and scores back to Level 1? Sound and music settings are kept.',
                textAlign: TextAlign.center,
                style: WRTheme.body,
              ),
              const SizedBox(height: 20.0),
              Row(
                children: [
                  Expanded(
                    child: WRTactileButton(
                      height: 44.0,
                      color: WRTheme.surfaceAlt,
                      lipColor: WRTheme.surfaceLip,
                      foregroundColor: WRTheme.navy,
                      onTap: () => Navigator.pop(dialogCtx),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  Expanded(
                    child: WRTactileButton(
                      height: 44.0,
                      color: WRTheme.red,
                      lipColor: WRTheme.redLip,
                      onTap: () async {
                        final progress = ref.read(
                          wordRainProgressProvider.notifier,
                        );
                        final messenger = ScaffoldMessenger.of(context);
                        Navigator.pop(dialogCtx);
                        Navigator.pop(context);
                        await progress.resetProgress();
                        if (messenger.mounted) {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Progress reset to Level 1'),
                            ),
                          );
                        }
                      },
                      child: const Text('Reset'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _settingsDivider = Color(0xFFE5E2DA);
const _settingsRowPadding = EdgeInsets.symmetric(horizontal: 12);
const _settingsRowTitle = TextStyle(
  color: WRTheme.navy,
  fontSize: 15,
  fontWeight: FontWeight.w700,
);

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.rows});
  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: const TextStyle(
                color: WRTheme.navySoft,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        Material(
          color: const Color(0xFFFFFCF5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: _settingsDivider),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var index = 0; index < rows.length; index++) ...[
                if (index > 0)
                  const Divider(
                    height: 1,
                    indent: 44,
                    endIndent: 12,
                    color: _settingsDivider,
                  ),
                rows[index],
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class _SettingsLink extends StatelessWidget {
  const _SettingsLink({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.color = WRTheme.navy,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: _settingsRowPadding,
    minTileHeight: 50,
    minLeadingWidth: 20,
    horizontalTitleGap: 12,
    leading: Icon(icon, color: color, size: 20),
    title: Text(title, style: _settingsRowTitle.copyWith(color: color)),
    subtitle: subtitle == null ? null : Text(subtitle!, style: WRTheme.body),
    trailing: const Icon(
      Icons.chevron_right_rounded,
      color: WRTheme.navySoft,
      size: 18,
    ),
    onTap: onTap,
  );
}

class _SettingsToggle extends StatelessWidget {
  const _SettingsToggle({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: _settingsRowPadding,
    secondary: Icon(icon, color: WRTheme.navySoft, size: 20),
    title: Text(title, style: _settingsRowTitle),
    activeTrackColor: WRTheme.skyBlueLip,
    inactiveTrackColor: WRTheme.lockedInk,
    value: value,
    onChanged: onChanged,
  );
}
