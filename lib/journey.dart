import 'package:shared_preferences/shared_preferences.dart';

import 'book/umayyah.dart';
import 'istanbul.dart';

const stops = [
  (site: 'Jambatan', activity: 'Susun mozek'),
  (site: 'Gerai buku', activity: 'Baca dan teka ibu kota'),
  (site: 'Bengkel mozek', activity: 'Cari tiga corak'),
  (site: 'Masjid Agung', activity: 'Kuiz akhir'),
];
const passingScore = 3;

/// The route owns its own activities. Free practice cannot open the next city.
class JourneyProgress {
  JourneyProgress({int done = 0, this.store, this.istanbul = false})
    : _done = done >= 0 && done <= (istanbul ? istanbulStops : stops).length
          ? done
          : 0;

  final bool istanbul;
  static String _key(bool istanbul) =>
      istanbul ? 'istanbul.route.v1' : 'umayyah.route.v1';
  List<({String site, String activity})> get sites =>
      istanbul ? istanbulStops : stops;
  IstanbulChallenge? challenge;
  final SharedPreferencesAsync? store;
  final tasks = BookProgress();
  int _done;
  bool _arrived = false;
  int get done => _done;
  bool get arrived => _arrived;
  bool get unlocked => done == sites.length;
  int get next => done + 1;
  int get position => arrived ? next : done;

  static Future<JourneyProgress> load({bool istanbul = false}) async {
    try {
      final store = SharedPreferencesAsync();
      return JourneyProgress(
        done: await store.getInt(_key(istanbul)) ?? 0,
        store: store,
        istanbul: istanbul,
      );
    } catch (_) {
      // Storage may be unavailable in private browsing.
      return JourneyProgress(istanbul: istanbul);
    }
  }

  bool arrive(int cp) {
    if (unlocked || cp != next || arrived) return false;
    _arrived = true;
    if (istanbul) {
      challenge = IstanbulChallenge(cp);
    } else if (cp == 2) {
      tasks.page = 0;
    }
    return true;
  }

  bool complete(int cp) {
    if (!arrived || cp != next) return false;
    final solved = istanbul
        ? challenge?.cp == cp && challenge!.solved
        : switch (cp) {
            1 => tasks.tiles[1] == 1,
            2 => tasks.capitalCorrect,
            3 => tasks.found.length == 3,
            4 =>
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
      await store?.setInt(_key(istanbul), done);
      return store != null;
    } catch (_) {
      return false;
    }
  }
}
