import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'route_paths.dart';
import '../features/games/word_rain/data/levels/word_rain_levels.dart';
import '../features/games/word_rain/presentation/controllers/word_rain_progress_controller.dart';
import '../features/games/word_rain/presentation/views/word_rain_game_view.dart';
import '../features/games/word_rain/presentation/views/word_rain_home_view.dart';
import '../features/games/word_rain/presentation/views/word_rain_level_select_view.dart';
import '../features/settings/presentation/views/legal_document_view.dart';
import '../features/settings/presentation/views/privacy_policy_view.dart';
import '../features/settings/presentation/views/terms_of_use_view.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = createAppRouter(
    canPlayLevel: (level) =>
        ref.read(wordRainProgressProvider).isLevelUnlocked(level),
  );
  ref.onDispose(router.dispose);
  return router;
});

CustomTransitionPage<void> _page(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 180),
    reverseTransitionDuration: const Duration(milliseconds: 160),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.03, 0.0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

GoRouter createAppRouter({
  String? initialLocation,
  bool Function(int)? canPlayLevel,
}) {
  return GoRouter(
    initialLocation: initialLocation ?? RoutePaths.home,
    errorPageBuilder: (_, state) =>
        _page(state, const WordRainLevelSelectView()),
    routes: [
      GoRoute(
        path: RoutePaths.home,
        pageBuilder: (context, state) => _page(state, const WordRainHomeView()),
      ),
      GoRoute(
        path: RoutePaths.wordRainLevels,
        pageBuilder: (context, state) =>
            _page(state, const WordRainLevelSelectView()),
      ),
      GoRoute(
        path: RoutePaths.wordRainGame,
        redirect: (context, state) {
          final level = _requestedLevel(state.uri);
          if (level == null || !(canPlayLevel?.call(level) ?? level == 1)) {
            return RoutePaths.wordRainLevels;
          }
          return null;
        },
        pageBuilder: (context, state) {
          final levelNumber = _requestedLevel(state.uri);
          if (levelNumber == null) {
            return _page(state, const WordRainLevelSelectView());
          }
          return _page(
            state,
            WordRainGameView(
              key: ValueKey(levelNumber),
              levelNumber: levelNumber,
            ),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.privacyPolicy,
        pageBuilder: (context, state) =>
            _page(state, const PrivacyPolicyView()),
      ),
      GoRoute(
        path: RoutePaths.termsOfUse,
        pageBuilder: (context, state) => _page(state, const TermsOfUseView()),
      ),
      GoRoute(
        path: RoutePaths.openSourceLicenses,
        pageBuilder: (_, state) => _page(
          state,
          const LegalDocumentView(
            title: 'Open Source Licenses',
            document: 'THIRD_PARTY_LICENSES',
            showNotices: true,
          ),
        ),
      ),
      GoRoute(
        path: RoutePaths.support,
        pageBuilder: (_, state) => _page(
          state,
          const LegalDocumentView(
            title: 'Support and Contact',
            document: 'SUPPORT',
          ),
        ),
      ),
    ],
  );
}

int? _requestedLevel(Uri uri) {
  try {
    final values = uri.queryParametersAll['level'];
    if (values == null) return 1;
    if (values.length != 1 ||
        values.single.length > 2 ||
        !_levelDigits.hasMatch(values.single)) {
      return null;
    }
    final level = int.parse(values.single);
    return level <= WordRainLevels.count ? level : null;
  } on FormatException {
    return null;
  }
}

final _levelDigits = RegExp(r'^[1-5]$');
