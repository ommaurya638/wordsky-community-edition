import '../enums/game_objective_type.dart';
import '../enums/world_theme.dart';

class WordRainLevel {
  final int levelNumber;
  final String title;
  final String targetCategory;
  final String targetDescription;
  final WorldTheme theme;
  final List<String> correctWords;
  final List<String> distractorWords;
  final double baseSpeed; // pixels per second
  final int spawnIntervalMs;
  final int maxSimultaneousWords;
  final GameObjectiveType objectiveType;
  final int objectiveValue;
  final int timeLimitSeconds;
  final int initialLives;
  final String difficultyLabel;

  const WordRainLevel({
    required this.levelNumber,
    required this.title,
    required this.targetCategory,
    required this.targetDescription,
    required this.theme,
    required this.correctWords,
    required this.distractorWords,
    this.baseSpeed = 165.0,
    this.spawnIntervalMs = 420,
    this.maxSimultaneousWords = 6,
    this.objectiveType = GameObjectiveType.catchWords,
    this.objectiveValue = 10,
    this.timeLimitSeconds = 40,
    this.initialLives = 3,
    this.difficultyLabel = 'Easy',
  });

  /// Ratio of correct to distractor items in the pool (e.g. 0.5 = 50% correct)
  double get correctRatio => 0.50;

  String get playInstruction {
    if (levelNumber <= 10) return 'Catch the ${targetCategory.toLowerCase()}!';
    final desc = targetDescription.trim();
    if (desc.startsWith('Catch ') ||
        desc.startsWith('Finish ') ||
        desc.startsWith('Choose ') ||
        desc.startsWith('Tap ')) {
      return desc;
    }
    final examSep = desc.indexOf(': ');
    if (examSep != -1) {
      final after = desc.substring(examSep + 2).trim();
      if (after.startsWith('Tap ') || after.startsWith('Catch ')) {
        return after;
      }
    }
    return 'Catch the words that fit.';
  }
}
