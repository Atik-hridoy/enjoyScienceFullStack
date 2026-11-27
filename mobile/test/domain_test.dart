import 'package:flutter_test/flutter_test.dart';
import 'package:sutro/domain/review_schedule.dart';
import 'package:sutro/domain/pack_policy.dart';

void main() {
  test('recall intervals advance and failure returns after ten minutes', () {
    final now = DateTime.utc(2026, 11, 23);
    var step = 0;
    for (final days in [1, 3, 7, 14, 30, 30]) {
      final next = scheduleReview(result: 'recalled', previousStep: step, now: now);
      expect(next.due.difference(now).inDays, days);
      step = next.step;
    }
    final failed = scheduleReview(result: 'again', previousStep: step, now: now);
    expect(failed.step, 0);
    expect(failed.due.difference(now).inMinutes, 10);
    expect(scheduleReview(result: 'hint', previousStep: 3, now: now).step, 3);
  });
  test('ZIP paths reject traversal, other books, absolute and backslash paths', () {
    expect(safePackPath('Revision_Content/bookpacks/book/source.pdf', 'book'), 'source.pdf');
    for (final name in [
      '/etc/passwd',
      'Revision_Content/bookpacks/book/../../outside',
      'Revision_Content/bookpacks/other/source.pdf',
      r'Revision_Content/bookpacks/book/..\outside',
      'Revision_Content/bookpacks/book/previews/../source.pdf',
    ]) {
      expect(() => safePackPath(name, 'book'), throwsFormatException);
    }
  });
}
