import 'package:shared_preferences/shared_preferences.dart';

import 'book/umayyah.dart';
import 'city_challenges.dart';

const stops = damascusStops;
const passingScore = 3;

/// A stamp records completed tasks, independently of the current stop.
class JourneyProgress {
  JourneyProgress({int done = 0, this.store, this.city = 0}) {
    _done = done >= 0 && done <= sites.length ? done : 0;
  }
  final int city;
  static const keys = {
    0: 'umayyah.route.v2',
    1: 'baghdad.route.v1',
    2: 'cordoba.route.v1',
    3: 'fatimid.route.v1',
    4: 'seljuk.route.v1',
    5: 'ayyubid.route.v1',
    6: 'mamluk.route.v1',
    7: 'istanbul.route.v1',
  };
  List<({String site, String activity})> get sites =>
      city == 0 ? stops : cityStops[city]!;
  CityChallenge? challenge;
  final SharedPreferencesAsync? store;
  final tasks = BookProgress();
  late int _done;
  bool _arrived = false;
  int get done => _done;
  bool get arrived => _arrived;
  bool get unlocked => done == sites.length;
  int get next => done + 1;
  int get position => arrived ? next : done;

  // A v1 stamp was awarded at CP 4. Preserve it when the quiz moves to
  // CP 5, without treating a new player's CP 4 as a completed quiz.
  static int migrateDamascus(int? previous) => switch (previous) {
    4 => damascusStops.length,
    1 || 2 || 3 => previous!,
    _ => 0,
  };

  static Future<JourneyProgress> load(int city) async {
    try {
      final store = SharedPreferencesAsync();
      final saved = await store.getInt(keys[city]!);
      final previous = city == 0 && saved == null
          ? migrateDamascus(await store.getInt('umayyah.route.v1'))
          : 0;
      return JourneyProgress(done: saved ?? previous, store: store, city: city);
    } catch (_) {
      // Storage may be unavailable in private browsing.
      return JourneyProgress(city: city);
    }
  }

  bool arrive(int cp) {
    if (unlocked || cp != next || arrived) return false;
    _arrived = true;
    if (city != 0 || cp == 4) {
      challenge = CityChallenge(city, cp);
    } else if (cp == 2) {
      tasks.page = 0;
    }
    return true;
  }

  bool complete(int cp) {
    if (!arrived || cp != next) return false;
    final solved = city != 0 || cp == 4
        ? challenge?.cp == cp && challenge!.solved
        : switch (cp) {
            1 => tasks.tiles[1] == 1,
            2 => tasks.capitalCorrect,
            3 => tasks.found.length == 3,
            5 =>
              tasks.question == questions.length && tasks.score >= passingScore,
            _ => false,
          };
    if (!solved) return false;
    _done++;
    _arrived = false;
    return true;
  }

  Future<bool> save() async {
    try {
      await store?.setInt(keys[city]!, done);
      return store != null;
    } catch (_) {
      return false;
    }
  }
}
