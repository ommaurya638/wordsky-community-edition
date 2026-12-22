enum WorldTheme {
  garden(
    id: 'garden',
    worldNumber: 1,
    name: 'Garden Meadow',
    tagline: 'Everyday English Vocabulary',
    levelRange: 'Levels 1–5',
    primaryColorValue: 0xFF10B981,
    accentColorValue: 0xFF34D399,
    skyTopValue: 0xFF064E3B,
    skyBottomValue: 0xFF022C22,
  );

  const WorldTheme({
    required this.id,
    required this.worldNumber,
    required this.name,
    required this.tagline,
    required this.levelRange,
    required this.primaryColorValue,
    required this.accentColorValue,
    required this.skyTopValue,
    required this.skyBottomValue,
  });

  final String id;
  final int worldNumber;
  final String name;
  final String tagline;
  final String levelRange;
  final int primaryColorValue;
  final int accentColorValue;
  final int skyTopValue;
  final int skyBottomValue;

  static WorldTheme forLevel(int levelNumber) => WorldTheme.garden;
}
