import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:wordsky_community_edition/core/constants/wr_theme.dart';
import 'package:wordsky_community_edition/routes/route_paths.dart';
import 'package:wordsky_community_edition/routes/safe_back_scope.dart';

import '../../data/levels/word_rain_levels.dart';
import '../../domain/enums/game_objective_type.dart';
import '../../domain/models/word_rain_level.dart';
import '../../domain/models/word_rain_progress.dart';
import '../controllers/word_rain_progress_controller.dart';
import '../widgets/word_rain_level_map_art.dart';

class WordRainLevelSelectView extends ConsumerStatefulWidget {
  const WordRainLevelSelectView({super.key});

  @override
  ConsumerState<WordRainLevelSelectView> createState() =>
      _WordRainLevelSelectViewState();
}

class _WordRainLevelSelectViewState
    extends ConsumerState<WordRainLevelSelectView>
    with SingleTickerProviderStateMixin {
  final _mapScroll = ScrollController();
  late final AnimationController _motion;
  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 38),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion) {
      _motion.stop(canceled: false);
    } else if (!_motion.isAnimating) {
      _motion.repeat();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    _mapScroll.dispose();
    super.dispose();
  }

  void _showLevelPreview(
    BuildContext context,
    WordRainLevel level,
    WordRainProgress progress,
  ) {
    final stars = progress.getStarsForLevel(level.levelNumber);
    final bestScore = progress.getHighScoreForLevel(level.levelNumber);
    final objective = switch (level.objectiveType) {
      GameObjectiveType.catchWords =>
        'Catch ${level.objectiveValue} matching words',
      GameObjectiveType.reachScore => 'Score ${level.objectiveValue} points',
      GameObjectiveType.surviveTime =>
        'Survive for ${level.timeLimitSeconds} seconds',
      GameObjectiveType.comboStreak => 'Reach a ×${level.objectiveValue} combo',
    };

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) {
        final bottomInset = MediaQuery.of(sheetCtx).padding.bottom;
        return Container(
          decoration: const BoxDecoration(
            color: WRTheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26.0)),
          ),
          padding: EdgeInsets.fromLTRB(22.0, 18.0, 22.0, 22.0 + bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'Level ${level.levelNumber}',
                    style: WRTheme.titleMedium.copyWith(color: WRTheme.green),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      3,
                      (i) => Icon(
                        i < stars
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: i < stars ? WRTheme.gold : WRTheme.lockedInk,
                        size: 22.0,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(level.targetCategory, style: WRTheme.titleLarge),
              const SizedBox(height: 4),
              Text(level.playInstruction, style: WRTheme.body),
              const SizedBox(height: 8),
              Text(objective, style: WRTheme.titleMedium),
              if (bestScore > 0) ...[
                const SizedBox(height: 10),
                Text('Best Score: $bestScore', style: WRTheme.body),
              ],
              const SizedBox(height: 18),
              WRTactileButton(
                height: 52,
                color: WRTheme.orange,
                lipColor: WRTheme.orangeLip,
                onTap: () {
                  Navigator.pop(sheetCtx);
                  context.push(
                    '${RoutePaths.wordRainGame}?level=${level.levelNumber}',
                  );
                },
                child: Text('Play Level ${level.levelNumber}'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(wordRainProgressProvider);
    final motion = _reducedMotion ? kAlwaysDismissedAnimation : _motion;
    final levels = WordRainLevels.allLevels;

    return SafeBackScope(
      fallbackRoute: RoutePaths.home,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: const Color(0xFF1F6FAB),
          body: Stack(
            fit: StackFit.expand,
            children: [
              LevelMapScenery(motion: motion, scroll: _mapScroll),
              SafeArea(
                child: Column(
                  children: [
                    Container(
                      constraints: const BoxConstraints(maxWidth: 570),
                      padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                      child: LevelMapHeader(
                        stars: progress.totalStarsEarned,
                        maximumStars: WordRainLevels.count * 3,
                        onBack: () => SafeBackScope.goBack(
                          context,
                          fallbackRoute: RoutePaths.home,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: ListView.separated(
                            controller: _mapScroll,
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                            itemCount: levels.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final level = levels[index];
                              final unlocked = progress.isLevelUnlocked(
                                level.levelNumber,
                              );
                              final xShift = math.sin(index * 1.1) * 14.0;
                              return Transform.translate(
                                offset: Offset(xShift, 0),
                                child: SizedBox(
                                  height: 68,
                                  child: LevelMapCard(
                                    number: level.levelNumber,
                                    category: level.targetCategory,
                                    unlocked: unlocked,
                                    current:
                                        level.levelNumber ==
                                        progress.highestUnlockedLevel,
                                    stars: progress.getStarsForLevel(
                                      level.levelNumber,
                                    ),
                                    motion: motion,
                                    onTap: () {
                                      if (unlocked) {
                                        _showLevelPreview(
                                          context,
                                          level,
                                          progress,
                                        );
                                        return;
                                      }
                                      final messenger = ScaffoldMessenger.of(
                                        context,
                                      );
                                      messenger.hideCurrentSnackBar();
                                      messenger.showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Complete Level ${level.levelNumber - 1} to unlock.',
                                          ),
                                          backgroundColor: WRTheme.navy,
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
