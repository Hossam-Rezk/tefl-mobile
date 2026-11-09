import 'package:flutter_test/flutter_test.dart';
import 'package:tefl/core/core.dart';

void main() {
  final today = DateTime(2026, 11, 9);

  group('dueDateFromWeek', () {
    test('week 20 is 20 weeks away', () {
      expect(dueDateFromWeek(20, today), DateTime(2027, 3, 29));
    });
    test('week 40 is today', () {
      expect(dueDateFromWeek(40, today), DateTime(2026, 11, 9));
    });
  });

  group('shouldAskIfBorn', () {
    final due = DateTime(2026, 10, 26);
    test('false at 13 days past due', () {
      expect(shouldAskIfBorn(due, DateTime(2026, 11, 8)), isFalse);
    });
    test('true at 14 days past due', () {
      expect(shouldAskIfBorn(due, today), isTrue);
    });
  });
}
