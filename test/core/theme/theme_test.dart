import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordsky_community_edition/core/constants/app_colors.dart';
import 'package:wordsky_community_edition/core/theme/app_theme.dart';

void main() {
  group('AppTheme Tests', () {
    test('Dark theme has dark brightness and correct background color', () {
      final darkTheme = AppTheme.darkTheme;
      expect(darkTheme.brightness, equals(Brightness.dark));
      expect(
        darkTheme.scaffoldBackgroundColor,
        equals(AppColors.darkBackground),
      );
      expect(darkTheme.colorScheme.primary, equals(AppColors.primaryAccent));
    });

    test('Light theme has light brightness and correct background color', () {
      final lightTheme = AppTheme.lightTheme;
      expect(lightTheme.brightness, equals(Brightness.light));
      expect(
        lightTheme.scaffoldBackgroundColor,
        equals(AppColors.lightBackground),
      );
      expect(lightTheme.colorScheme.primary, equals(AppColors.primaryAccent));
    });

    test(
      'ThemeData.lerp does not throw TextStyle interpolation assertion error',
      () {
        expect(
          () => ThemeData.lerp(AppTheme.lightTheme, AppTheme.darkTheme, 0.5),
          returnsNormally,
        );
        expect(
          () => ThemeData.lerp(AppTheme.darkTheme, AppTheme.lightTheme, 0.5),
          returnsNormally,
        );
      },
    );
  });
}
