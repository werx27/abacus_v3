import 'dart:math';

import '../models/problem.dart';

class LessonPracticeRegistry {
  static final rnd = Random();
  static int r(int min, int max) => min + rnd.nextInt(max - min + 1);
  static T one<T>(List<T> list) => list[rnd.nextInt(list.length)];

  static int evenDividend(int divisor, {int qMin = 1, int qMax = 999}) =>
      divisor * r(qMin, qMax);

  static List<Problem> generate(String lessonId, {int count = 8}) {
    switch (lessonId) {
      // Foundations

      case 'L001':
        return List.generate(
          count,
          (_) => Problem.set(r(0, 9), note: 'reset & set'),
        );
      case 'L002':
        return List.generate(
          count,
          (_) => Problem.set(r(1, 4), note: 'finger flow'),
        );

      case 'L003':
        return List.generate(
          count,
          (_) => Problem.set(r(0, 4), note: '0–4 one rod'),
        );
      case 'L004':
        return List.generate(
          count,
          (_) => Problem.set(r(5, 9), note: '5–9 with five bead'),
        );
      case 'L005':
        return List.generate(count, (_) => Problem.set(r(1, 9)));
      case 'L007':
        return List.generate(count, (_) => const Problem.set(5));
      case 'L006':
        return List.generate(count, (_) => Problem.set(r(10, 999)));
      case 'L008':
        return List.generate(count, (_) => const Problem.set(10));
      case 'L009':
        return List.generate(
          count,
          (_) => Problem.set(10 * r(1, 9), note: 'tens 10–90'),
        );
      case 'L010':
        return List.generate(count, (_) => Problem.add(r(1, 3), r(1, 2)));
      case 'L011':
        return List.generate(
          count,
          (_) => Problem.add(r(3, 6), r(1, 3), note: 'trade around 5'),
        );
      case 'L012':
        return List.generate(count, (_) => Problem.add(r(6, 9), r(2, 5)));
      case 'L013':
        return List.generate(count, (_) {
          final a = r(3, 5);
          final b = r(1, min(2, a));
          return Problem.sub(a, b);
        });
      case 'L014':
        return List.generate(
          count,
          (_) => Problem.sub(r(10, 19), r(1, 9), note: 'trade around 10'),
        );
      case 'L015':
        return List.generate(count, (_) => Problem.add(r(10, 89), r(10, 89)));
      case 'L016':
        return List.generate(count, (_) {
          final a = r(20, 99);
          final b = r(1, a);
          return Problem.sub(a, b);
        });
      case 'L017':
        return List.generate(
          count,
          (_) => rnd.nextBool()
              ? Problem.add(r(0, 99), r(0, 99))
              : Problem.sub(
                  (() {
                    final a = r(0, 99);
                    return a;
                  })(),
                  r(0, 99),
                ),
        );

      // Multi-Digit
      case 'L019':
        return List.generate(
          count,
          (_) => Problem.add(r(100, 9999), r(100, 9999)),
        );
      case 'L020':
        return List.generate(count, (_) {
          final a = r(100, 9999);
          final b = r(0, a);
          return Problem.sub(a, b);
        });
      case 'L021':
        return List.generate(count, (_) => Problem.set(r(1000, 999999)));
      case 'L022':
        return List.generate(count, (_) {
          final base = one([10, 100]);
          final n = base == 10 ? r(0, 999) : r(0, 9999);
          return Problem.round(n, base);
        });
      case 'L023':
        return List.generate(count, (_) {
          final a = r(10, 150);
          final b = r(10, 150);
          final add = rnd.nextBool();
          final story = add
              ? 'You had $a beads and got $b more.'
              : 'You had $a beads and gave away $b.';
          return Problem.word(add ? a + b : a - b, note: story);
        });

      // Multiplication
      case 'L024':
        return List.generate(
          count,
          (_) => Problem.mul(r(2, 9), r(2, 5), note: 'equal groups'),
        );
      case 'L025':
        return List.generate(count, (_) => Problem.mul(r(100, 9999), r(2, 9)));
      case 'L026':
        return List.generate(count, (_) => Problem.mul(r(10, 99), r(2, 9)));
      case 'L027':
        return List.generate(count, (_) => Problem.mul(r(10, 99), r(10, 99)));
      case 'L028':
        return List.generate(count, (_) => Problem.mul(r(2, 12), r(2, 12)));
      case 'L029':
        return List.generate(count, (_) {
          final rows = r(2, 12);
          final cols = r(2, 12);
          return Problem.word(rows * cols, note: 'Rows $rows × Cols $cols');
        });

      // Division
      case 'L030':
        return List.generate(count, (_) {
          final d = r(2, 9);
          final a = evenDividend(d, qMin: 1, qMax: 9);
          return Problem.div(a, d, note: 'fair shares');
        });
      case 'L031':
        return List.generate(count, (_) {
          final d = r(2, 9);
          final a = evenDividend(d, qMin: 10, qMax: 9999 ~/ d);
          return Problem.div(a, d);
        });
      case 'L032':
        return List.generate(count, (_) {
          final d = r(10, 99);
          final a = evenDividend(d, qMin: 2, qMax: 9999 ~/ d);
          return Problem.div(a, d);
        });
      case 'L033':
        return List.generate(count, (_) {
          final d = r(2, 12);
          final a = evenDividend(d, qMin: 2, qMax: 144 ~/ d);
          return Problem.div(a, d);
        });
      case 'L034':
        return List.generate(count, (_) {
          final total = r(12, 144);
          final groups = one([2, 3, 4, 6, 8, 9, 12]);
          return Problem.word(
            total ~/ groups,
            note: 'Share $total among $groups',
          );
        });

      // Decimals & Money
      case 'L035':
        return List.generate(count, (_) {
          final tenths = r(0, 99);
          return Problem.set(
            tenths,
            note: '${tenths ~/ 10}.${tenths % 10} (tenths)',
          );
        });
      case 'L036':
        return List.generate(count, (_) {
          final cents = r(0, 9999); // €0.00..€99.99
          final euros = cents ~/ 100;
          final c = (cents % 100).toString().padLeft(2, '0');
          return Problem.set(cents, note: '€$euros.$c (set cents)');
        });
      case 'L037':
        return List.generate(count, (_) {
          final a = r(10, 150);
          final b = r(5, 60);
          final sum = a + b;
          return Problem.word(
            sum,
            note: '${a / 10} + ${b / 10} units (tenths)',
          );
        });

      // Mental Abacus
      case 'L038':
        return List.generate(
          count,
          (_) => Problem.set(r(0, 9), note: 'visualize then set'),
        );
      case 'L039':
        return List.generate(
          count,
          (_) => Problem.set(r(10, 99), note: 'tens & ones'),
        );
      case 'L040':
        return List.generate(count, (_) {
          final terms = List<int>.generate(4 + rnd.nextInt(3), (_) => r(-9, 9));
          final total = terms.fold<int>(0, (s, v) => s + v);
          final seq = terms.map((v) => v >= 0 ? '+$v' : '$v').join(' ');
          return Problem.word(total, note: 'Sequence: $seq');
        });
      case 'L041':
        return List.generate(
          count,
          (_) => Problem.mul(r(2, 9), r(2, 9), note: 'mental ×'),
        );
      case 'L042':
        return List.generate(count, (_) {
          final terms = List<int>.generate(6 + rnd.nextInt(5), (_) => r(-9, 9));
          final total = terms.fold<int>(0, (s, v) => s + v);
          final seq = terms.map((v) => v >= 0 ? '+$v' : '$v').join(' ');
          return Problem.word(total, note: 'Flash: $seq');
        });

      // Advanced
      case 'L043':
        return List.generate(count, (_) {
          final a = r(0, 99);
          final b = r(0, a);
          return Problem.sub(a, b, note: 'no negatives');
        });
      case 'L044':
        return List.generate(count, (_) {
          if (rnd.nextBool()) {
            final n = r(2, 31);
            return Problem.word(n * n, note: 'Square: $n²');
          } else {
            final n = r(2, 31);
            final sq = n * n;
            return Problem.word(n, note: '√$sq');
          }
        });
      case 'L045':
        return List.generate(count, (_) {
          const fracs = [
            [1, 2],
            [1, 4],
            [3, 4],
            [1, 5],
            [2, 5],
          ];
          final f = one(fracs);
          final num = f[0], den = f[1];
          final hundredths = ((num * 100) / den).round();
          return Problem.set(
            hundredths,
            note:
                '$num/$den = ${(hundredths / 100).toStringAsFixed(2)} (set cents)',
          );
        });
      case 'L046':
        return List.generate(count, (_) {
          switch (rnd.nextInt(4)) {
            case 0:
              return Problem.add(r(0, 999), r(0, 999));
            case 1:
              final a = r(0, 999);
              return Problem.sub(a, r(0, a));
            case 2:
              return Problem.mul(r(2, 99), r(2, 9));
            default:
              final d = r(2, 9);
              return Problem.div(evenDividend(d, qMin: 1, qMax: 999 ~/ d), d);
          }
        });

      case 'L047':
        return List.generate(
          count,
          (_) => Problem.set(r(0, 3), note: 'copy 1–3 bead pattern'),
        );

      case 'L048':
        return List.generate(
          count,
          (_) => Problem.set(r(0, 3), note: 'see & set 0–3'),
        );

      case 'L049':
        return List.generate(
          count,
          (_) => Problem.set(r(0, 5), note: 'listen & set 0–5'),
        );

      case 'L050':
        return List.generate(count, (_) {
          switch (rnd.nextInt(2)) {
            case 0:
              return Problem.set(0, note: 'reset to zero quickly');
            default:
              return Problem.set(r(0, 5), note: 'switch hands & set');
          }
        });
      default:
        return List.generate(count, (_) => Problem.set(r(0, 999999)));
    }
  }

  static bool supports(String lessonId) {
    return true;
  }
}
