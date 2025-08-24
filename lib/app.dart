import 'package:abacus_v3/ui/screens/units_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'logic/cubit/abacus/abacus_cubit.dart';
import 'logic/cubit/curiculum_progress/curriculum_progress_cubit.dart';

class CurriculumApp extends StatelessWidget {
  const CurriculumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => CurriculumProgressCubit()),
        BlocProvider(create: (_) => AbacusCubit()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.teal,
          brightness: Brightness.light,
        ),
        home: const UnitsScreen(),
      ),
    );
  }
}
