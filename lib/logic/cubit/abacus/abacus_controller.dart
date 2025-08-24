import 'package:abacus_v3/logic/cubit/abacus/abacus_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CubitAbacusController {
  final BuildContext context;
  CubitAbacusController(this.context);

  List<int> readDigitsLsf() {
    final s = context.read<AbacusCubit>().state;
    final rods = s.rods;
    final digits = List<int>.filled(rods, 0);
    for (int i = 0; i < rods; i++) {
      final d = (s.heaven[i] ? 5 : 0) + s.earth[i];
      digits[i] = d.clamp(0, 9);
    }
    // return least-significant-first
    return List<int>.generate(rods, (k) => digits[rods - 1 - k]);
  }

  void clear() {
    final cubit = context.read<AbacusCubit>();
    final rods = cubit.state.rods;
    for (int i = 0; i < rods; i++) {
      cubit.setEarthCount(i, 0);
      if (cubit.state.heaven[i]) cubit.toggleHeaven(i);
    }
  }

  void ensureRods(int rods) {
    try {
      // ignore: avoid_dynamic_calls
      (context.read<AbacusCubit>() as dynamic).setRods?.call(rods);
    } catch (_) {}
  }
}
