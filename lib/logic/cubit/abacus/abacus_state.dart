part of 'abacus_cubit.dart';

class AbacusState extends Equatable {
  final int rods;
  final List<bool> heaven; // per-rod (0..1)
  final List<int> earth; // per-rod (0..4)
  final bool flip;

  const AbacusState({
    required this.rods,
    required this.heaven,
    required this.earth,
    required this.flip,
  });

  factory AbacusState.initial({int rods = 6, bool flip = false}) => AbacusState(
    rods: rods,
    heaven: List.filled(rods, false),
    earth: List.filled(rods, 0),
    flip: flip,
  );

  int getDigit(int rod) => (heaven[rod] ? 5 : 0) + earth[rod];

  int get value {
    int v = 0;
    for (int i = 0; i < rods; i++) {
      final d = getDigit(i);
      final pow10 = pow(10, flip ? i : (rods - 1 - i));
      v += d * pow10.toInt();
    }
    return v;
  }

  AbacusState copyWith({
    int? rods,
    List<bool>? heaven,
    List<int>? earth,
    bool? flip,
  }) => AbacusState(
    rods: rods ?? this.rods,
    heaven: heaven ?? this.heaven,
    earth: earth ?? this.earth,
    flip: flip ?? this.flip,
  );

  @override
  List<Object?> get props => [rods, heaven, earth, flip];
}
