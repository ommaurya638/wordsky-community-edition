enum GameObjectiveType {
  catchWords('Catch Target Words'),
  reachScore('Reach Target Score'),
  surviveTime('Survive Time Limit'),
  comboStreak('Achieve Combo Streak');

  const GameObjectiveType(this.displayLabel);
  final String displayLabel;
}
