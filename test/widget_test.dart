import 'package:flutter_test/flutter_test.dart';
import 'package:timetracker/utils/format.dart';

void main() {
  group('formatClock', () {
    test('formats sub-hour durations as mm:ss', () {
      expect(formatClock(0), '00:00');
      expect(formatClock(65), '01:05');
      expect(formatClock(25 * 60), '25:00');
    });

    test('formats hour-plus durations as h:mm:ss', () {
      expect(formatClock(3661), '1:01:01');
    });
  });

  group('formatMinutes', () {
    test('formats minutes and hours', () {
      expect(formatMinutes(0), '0m');
      expect(formatMinutes(45), '45m');
      expect(formatMinutes(60), '1h');
      expect(formatMinutes(75), '1h 15m');
    });
  });
}
