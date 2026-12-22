// Keyframes in milliseconds for assets/audio/rafi.mp3. Width and opening
// are in the portrait's drawing coordinates. Rounded vowels hide the teeth.
typedef Lips = ({double width, double gap, double round});

const _rest = (width: 40.0, gap: 0.0, round: 0.0);
const _closed = (width: 29.0, gap: 0.0, round: 0.0);
const _a = (width: 41.0, gap: 25.0, round: .1);
const _e = (width: 36.0, gap: 14.0, round: .12);
const _i = (width: 45.0, gap: 10.0, round: 0.0);
const _o = (width: 24.0, gap: 23.0, round: 1.0);
const _u = (width: 17.0, gap: 15.0, round: 1.0);
const _s = (width: 36.0, gap: 5.0, round: 0.0);
const _f = (width: 28.0, gap: 6.0, round: .18);
const _half = (width: 31.0, gap: 8.0, round: .25);

const _cues = <(int, Lips)>[
  // As-sa-la-mu-a-lai-kum
  (0, _rest), (145, _rest), (213, _a), (296, _s), (343, _s), (393, _a),
  (438, _half), (485, _a), (531, _closed), (556, _closed), (601, _u),
  (664, _a), (712, _half), (748, _a), (815, _i), (883, _half),
  (957, _u), (1005, _u), (1041, _closed), (1130, _closed), (1280, _rest),
  // Saya Rafi
  (2030, _rest), (2102, _s), (2162, _s), (2226, _a), (2290, _i),
  (2367, _e), (2421, _half), (2494, _a), (2557, _f), (2605, _f), (2681, _i),
  (2748, _i), (2860, _rest),
  // Jom kita terokai
  (3750, _rest), (3855, _half), (3941, _o), (3986, _o), (4043, _closed),
  (4102, _closed), (4192, _i), (4252, _half), (4333, _a), (4410, _half),
  (4465, _e), (4503, _half), (4556, _o), (4620, _half), (4686, _a), (4771, _i),
  // sejarah Islam
  (4854, _s), (4945, _e), (5011, _half), (5072, _a), (5116, _half),
  (5170, _a), (5260, _half), (5360, _i), (5446, _s), (5500, _s),
  (5542, _half), (5602, _a), (5680, _closed), (5710, _closed),
  // bersama-sama
  (5760, _e), (5814, _s), (5901, _a), (5943, _closed),
  (6000, _a), (6050, _s), (6090, _s), (6148, _a),
  (6210, _closed), (6240, _closed), (6293, _a), (6360, _e), (6466, _rest),
];

Lips lipsAt(int milliseconds) {
  if (milliseconds <= 0 || milliseconds >= _cues.last.$1) return _rest;
  int lo = 0, hi = _cues.length - 1;
  while (hi - lo > 1) {
    final mid = (hi + lo) ~/ 2;
    if (_cues[mid].$1 <= milliseconds) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  final (start, a) = _cues[lo];
  final (end, b) = _cues[hi];
  final x = (milliseconds - start) / (end - start);
  final t = x * x * (3 - 2 * x);
  double mix(double a, double b) => a + (b - a) * t;
  return (
    width: mix(a.width, b.width),
    gap: mix(a.gap, b.gap),
    round: mix(a.round, b.round),
  );
}

String greetingAt(int ms) {
  if (ms < 1760) return 'Assalamualaikum!';
  if (ms < 3550) return 'Saya Rafi.';
  if (ms < 4830) return 'Jom kita terokai';
  return 'sejarah Islam bersama-sama!';
}
