/// The points of a submitted quiz attempt, as far as the server has settled
/// them.
class QuizGrantedPoints {
  /// Null until the attempt is known to be on the server.
  final int? points;

  /// The points asked for, once the server has applied the quiz cap.
  final int? pointsBeforeCap;

  /// Whether the server has applied the quiz cap: [points] is then final.
  final bool isFinal;

  const QuizGrantedPoints({
    this.points,
    this.pointsBeforeCap,
    this.isFinal = false,
  });

  factory QuizGrantedPoints.fromAttempt(
    Map<String, dynamic>? attempt, {
    required bool isOnServer,
  }) {
    final isFinal = attempt?['quizCapAppliedAt'] != null;
    if (attempt == null || !(isOnServer || isFinal)) {
      return const QuizGrantedPoints();
    }
    return QuizGrantedPoints(
      points: (attempt['pointsEarned'] as num?)?.toInt(),
      pointsBeforeCap: isFinal
          ? (attempt['pointsBeforeCap'] as num?)?.toInt()
          : null,
      isFinal: isFinal,
    );
  }

  bool get isCapped =>
      points != null && pointsBeforeCap != null && points! < pointsBeforeCap!;
}
