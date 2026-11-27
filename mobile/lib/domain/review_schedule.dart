class ReviewDecision {
  const ReviewDecision(this.step, this.due);
  final int step;
  final DateTime due;
}

ReviewDecision scheduleReview({
  required String result,
  required int previousStep,
  required DateTime now,
}) {
  if (result == 'again') {
    return ReviewDecision(0, now.add(const Duration(minutes: 10)));
  }
  if (result == 'hint') {
    return ReviewDecision(previousStep.clamp(0, 5), now.add(const Duration(days: 1)));
  }
  const intervals = [1, 3, 7, 14, 30];
  final index = previousStep.clamp(0, intervals.length - 1);
  return ReviewDecision((previousStep + 1).clamp(0, 5), now.add(Duration(days: intervals[index])));
}
