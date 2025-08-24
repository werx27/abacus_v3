import 'package:abacus_v3/data/enums.dart';

class Problem {
  final ProblemType type;
  final int
  a; // primary number (or dividend; or value to round; or final answer for word)
  final int? b; // secondary (addend/subtrahend/multiplier/divisor/round base)
  final String? note; // extra info (e.g., "tenths", story text)

  const Problem.set(this.a, {this.note})
    : type = ProblemType.setNumber,
      b = null;
  const Problem.add(this.a, this.b, {this.note}) : type = ProblemType.addition;
  const Problem.sub(this.a, this.b, {this.note})
    : type = ProblemType.subtraction;
  const Problem.mul(this.a, this.b, {this.note})
    : type = ProblemType.multiplication;
  const Problem.div(this.a, this.b, {this.note}) : type = ProblemType.division;
  const Problem.round(this.a, this.b, {this.note})
    : type = ProblemType.rounding;
  const Problem.word(this.a, {required this.note})
    : type = ProblemType.word,
      b = null;

  String prompt() {
    switch (type) {
      case ProblemType.setNumber:
        return '$a';
      case ProblemType.addition:
        return '$a + $b';
      case ProblemType.subtraction:
        return '$a − $b';
      case ProblemType.multiplication:
        return '$a × $b';
      case ProblemType.division:
        return '$a ÷ $b';
      case ProblemType.rounding:
        final base = b ?? 10;
        return 'Round $a to nearest $base';
      case ProblemType.word:
        return note ?? '';
    }
  }

  int answer() {
    switch (type) {
      case ProblemType.setNumber:
        return a;
      case ProblemType.addition:
        return a + (b ?? 0);
      case ProblemType.subtraction:
        return a - (b ?? 0);
      case ProblemType.multiplication:
        return a * (b ?? 1);
      case ProblemType.division:
        final d = b ?? 1;
        return d == 0 ? 0 : (a ~/ d); // integer quotient expected
      case ProblemType.rounding:
        final base = (b ?? 10).abs();
        if (base == 0) return a;
        final half = base ~/ 2;
        return ((a + half) ~/ base) * base;
      case ProblemType.word:
        return a; // already the numeric answer
    }
  }
}
