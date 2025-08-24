import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'abacus_state.dart';

class AbacusCubit extends Cubit<AbacusState> {
  AbacusCubit({int rods = 6, bool flip = false})
    : super(AbacusState.initial(rods: rods, flip: flip));

  void clear() => emit(AbacusState.initial(rods: state.rods, flip: state.flip));

  void setRods(int newRods) {
    final cur = state.rods;
    if (newRods == cur) return;

    var heaven = List<bool>.from(state.heaven);
    var earth = List<int>.from(state.earth);

    if (newRods > cur) {
      final add = newRods - cur;
      // ADD higher-order rods on the LEFT visually => append to END of arrays
      heaven.addAll(List<bool>.filled(add, false));
      earth.addAll(List<int>.filled(add, 0));
    } else {
      final cut = cur - newRods;
      // REMOVE higher-order rods from the END
      heaven = heaven.sublist(0, heaven.length - cut);
      earth = earth.sublist(0, earth.length - cut);
    }

    emit(state.copyWith(rods: newRods, heaven: heaven, earth: earth));
  }

  void setFlip(bool flip) => emit(state.copyWith(flip: flip));

  void toggleHeaven(int rod) {
    final h = List<bool>.from(state.heaven);
    h[rod] = !h[rod];
    emit(state.copyWith(heaven: h));
  }

  void setEarthCount(int rod, int count) {
    final c = count.clamp(0, 4);
    final e = List<int>.from(state.earth);
    e[rod] = c;
    emit(state.copyWith(earth: e));
  }

  void setFromInt(int value) {
    // Represent value across rods (truncate leading overflow)
    final digits = <int>[];
    int v = value.abs();
    for (int i = 0; i < state.rods; i++) {
      digits.add(v % 10);
      v ~/= 10;
    }
    final h = List<bool>.from(state.heaven);
    final e = List<int>.from(state.earth);
    for (int i = 0; i < state.rods; i++) {
      final d = digits[i];
      h[state.flip ? i : (state.rods - 1 - i)] = d >= 5;
      e[state.flip ? i : (state.rods - 1 - i)] = d >= 5 ? d - 5 : d;
    }
    emit(state.copyWith(heaven: h, earth: e));
  }
}
