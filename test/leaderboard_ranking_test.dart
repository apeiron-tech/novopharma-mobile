import 'package:flutter_test/flutter_test.dart';
import 'package:novopharma/services/leaderboard_service.dart';

Map<String, dynamic> _user(String id, double validated, double pending) => {
  'userId': id,
  'name': id,
  'pointsCumules': validated + pending,
  'totalPointsValidated': validated,
};

void main() {
  group('LeaderboardService.cumulativePoints', () {
    test('adds validated and not yet validated points', () {
      expect(
        LeaderboardService.cumulativePoints({
          'totalPointsValidated': 100,
          'pointsInvalid': 25.5,
        }),
        125.5,
      );
    });

    test('falls back to points when totalPointsValidated is missing', () {
      expect(
        LeaderboardService.cumulativePoints({
          'points': 40,
          'pointsInvalid': 10,
        }),
        50,
      );
    });

    test('is zero for a user without any points', () {
      expect(LeaderboardService.cumulativePoints({}), 0);
    });
  });

  group('LeaderboardService.rank', () {
    test('orders by cumulative points, not by validated points', () {
      final ranked = LeaderboardService.rank([
        _user('validatedOnly', 100, 0),
        _user('mostlyPending', 20, 200),
        _user('nothing', 0, 0),
      ]);

      expect(ranked.map((u) => u['userId']), [
        'mostlyPending',
        'validatedOnly',
        'nothing',
      ]);
      expect(ranked.map((u) => u['rank']), [1, 2, 3]);
    });

    test('breaks ties on validated points, then on name', () {
      final ranked = LeaderboardService.rank([
        _user('b', 50, 50),
        _user('a', 50, 50),
        _user('c', 80, 20),
      ]);

      expect(ranked.map((u) => u['userId']), ['c', 'a', 'b']);
    });
  });
}
